import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/registration/data/registration_availability_repository.dart';
import 'package:gesto_pago_app/features/registration/data/registration_repository.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/pages/register_page.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

import 'support/registration_catalog_fixtures.dart';
import 'support/registration_fixtures.dart';

class _Client extends RegistrationCatalogFixtureClient {
  final checks = <Map<String, Object>>[];
  final tokens = <String?>[];
  Future<bool> Function(Map<String, Object>)? handler;
  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    if (path != 'clientes/registro/disponibilidad') {
      return super.post(path, body, token: token, timeout: timeout);
    }
    tokens.add(token);
    checks.add(Map.of(body));
    return {
      'codigo': 0,
      'datos': {
        'disponible': await (handler?.call(body) ?? Future.value(true)),
      },
    };
  }
}

RegistrationFormController _form(_Client client) => RegistrationFormController(
  availability: RegistrationAvailabilityRepository(client),
);

void main() {
  for (final (field, value, message) in [
    (
      RegistrationField.email,
      'cliente@gmail.com',
      'Este correo ya está registrado.',
    ),
    (
      RegistrationField.curp,
      'LOHM981115MDFPRR01',
      'Esta CURP ya está registrada.',
    ),
    (RegistrationField.rfc, 'LOHM981115AB1', 'Este RFC ya está registrado.'),
  ]) {
    testWidgets(
      'consulta al perder foco y muestra el duplicado de ${field.name}',
      (tester) async {
        final client = _Client();
        final pending = Completer<bool>();
        client.handler = (_) => pending.future;
        final form = _form(client);
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: Scaffold(
              body: ListenableBuilder(
                listenable: form,
                builder: (_, _) => RegistrationTextField(
                  form: form,
                  field: field,
                  label: field.label,
                ),
              ),
            ),
          ),
        );
        await tester.enterText(find.byType(TextField), value);
        await tester.pump();
        expect(client.checks, isEmpty);
        form.focusNode(field).unfocus();
        await tester.pump();
        expect(client.checks, hasLength(1));
        expect(client.checks.single['campo'], field.apiName);
        expect(client.tokens.single, isNull);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        pending.complete(false);
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(form.validate([field]), isFalse);
        expect(await form.verifyAvailability([field]), isFalse);
        expect(client.checks, hasLength(1));
        await tester.pumpWidget(const SizedBox.shrink());
        form.dispose();
      },
    );
  }

  test('no consulta formatos inválidos y normaliza los valores', () async {
    final client = _Client();
    final form = _form(client);
    addTearDown(form.dispose);
    form[RegistrationField.email].text = 'incompleto';
    expect(await form.verifyAvailability([RegistrationField.email]), isFalse);
    expect(client.checks, isEmpty);
    form[RegistrationField.email].text = ' Cliente@GMAIL.com ';
    expect(await form.verifyAvailability([RegistrationField.email]), isTrue);
    expect(client.checks.single['valor'], 'cliente@gmail.com');
  });

  test(
    'reutiliza peticiones en curso y descarta respuestas de un dato anterior',
    () async {
      final client = _Client();
      final form = _form(client);
      addTearDown(form.dispose);
      final first = Completer<bool>();
      final second = Completer<bool>();
      client.handler = (body) =>
          body['valor'] == 'anterior@gmail.com' ? first.future : second.future;
      form[RegistrationField.email].text = 'anterior@gmail.com';
      final old = form.verifyAvailability([RegistrationField.email]);
      form[RegistrationField.email].text = 'nuevo@gmail.com';
      final current = form.verifyAvailability([RegistrationField.email]);
      final duplicate = form.verifyAvailability([RegistrationField.email]);
      expect(client.checks, hasLength(2));
      first.complete(false);
      expect(await old, isFalse);
      expect(form.error(RegistrationField.email), isNull);
      second.complete(true);
      expect(await current, isTrue);
      expect(await duplicate, isTrue);
      expect(form.error(RegistrationField.email), isNull);
      expect(await form.verifyAvailability([RegistrationField.email]), isTrue);
      expect(client.checks, hasLength(2));
    },
  );

  test('un fallo de conexión bloquea el avance y permite reintentar el mismo valor', () async {
    final client = _Client();
    final form = _form(client);
    addTearDown(form.dispose);
    client.handler = (_) => Future.error(const ApiException('Sin conexión'));
    form[RegistrationField.email].text = 'cliente@gmail.com';
    expect(await form.verifyAvailability([RegistrationField.email]), isFalse);
    expect(
      form.error(RegistrationField.email),
      'No pudimos verificar este dato. Intenta de nuevo.',
    );
    client.handler = (_) async => true;
    expect(await form.verifyAvailability([RegistrationField.email]), isTrue);
    expect(form.error(RegistrationField.email), isNull);
    expect(client.checks, hasLength(2));
  });

  test('ignora la respuesta después de cerrar el formulario', () async {
    final client = _Client();
    final form = _form(client);
    final pending = Completer<bool>();
    client.handler = (_) => pending.future;
    form[RegistrationField.email].text = 'cliente@gmail.com';
    final check = form.verifyAvailability([RegistrationField.email]);
    form.dispose();
    pending.complete(false);
    expect(await check, isFalse);
  });

  testWidgets(
    'Continuar conserva el paso ante duplicados y permite corregirlos',
    (tester) async {
      final client = _Client();
      client.handler = (body) async => body['valor'] != 'LOHM981115MDFPRR01';
      await tester.pumpWidget(
        MaterialApp(
          theme: gestoPagoTheme(),
          home: RegisterPage(repository: RegistrationRepository(client)),
        ),
      );
      final form = tester
          .widget<RegistrationTextField>(
            find.byType(RegistrationTextField).first,
          )
          .form;
      seedRegistrationForm(form);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Paso 2 de 7'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Paso 2 de 7'), findsOneWidget);
      expect(find.text('Esta CURP ya está registrada.'), findsOneWidget);
      expect(client.checks, hasLength(2));
      final curp = find.descendant(
        of: find.byKey(form.key(RegistrationField.curp)),
        matching: find.byType(TextField),
      );
      await tester.enterText(curp, 'LOHM981116MDFPRR01');
      await tester.pumpAndSettle();
      expect(find.text('Esta CURP ya está registrada.'), findsNothing);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Paso 3 de 7'), findsOneWidget);
      expect(client.checks, hasLength(3));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
