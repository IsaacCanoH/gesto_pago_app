import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/registration/data/registration_email_repository.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_email_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_email_dialog.dart';

class EmailRepository extends RegistrationEmailRepository {
  EmailRepository() : super(const ApiClient(null));
  int sends = 0;
  int confirms = 0;
  String? sentTo;
  String? sentCode;
  Completer<RegistrationEmailChallenge>? pendingSend;
  Completer<DateTime>? pendingConfirm;
  bool rejectCode = false;
  @override
  Future<RegistrationEmailChallenge> request(String email) async {
    sends++;
    sentTo = email;
    if (pendingSend case final pending?) return pending.future;
    return RegistrationEmailChallenge(
      'correo-verificado',
      DateTime.now().add(const Duration(minutes: 5)),
      DateTime.now().add(const Duration(seconds: 60)),
    );
  }

  @override
  Future<DateTime> confirm(String id, String code) async {
    confirms++;
    sentCode = code;
    if (pendingConfirm case final pending?) return pending.future;
    if (rejectCode) throw const ApiException('Código incorrecto o vencido.');
    return DateTime.now().add(const Duration(minutes: 30));
  }
}

void main() {
  late EmailRepository repository;
  late TextEditingController email;
  late RegistrationEmailController controller;
  String? proof;
  setUp(() {
    proof = null;
    repository = EmailRepository();
    email = TextEditingController(text: 'Persona@gmail.com');
    controller = RegistrationEmailController(
      repository,
      email,
      onVerified: (value) => proof = value,
    );
  });
  tearDown(() {
    controller.dispose();
    email.dispose();
  });

  test(
    'normaliza el correo, evita envíos simultáneos y respeta el reenvío',
    () async {
      repository.pendingSend = Completer();
      final send = controller.send();
      expect(controller.busy, isTrue);
      expect(await controller.send(), isFalse);
      expect(repository.sends, 1);
      repository.pendingSend!.complete(
        RegistrationEmailChallenge(
          'reto',
          DateTime.now().add(const Duration(minutes: 5)),
          DateTime.now().add(const Duration(seconds: 60)),
        ),
      );
      expect(await send, isTrue);
      expect(repository.sentTo, 'persona@gmail.com');
      expect(controller.resendSeconds, inInclusiveRange(59, 60));
      expect(await controller.send(), isFalse);
      expect(repository.sends, 1);
    },
  );

  test(
    'verifica una sola vez y borra la prueba al cambiar de correo',
    () async {
      await controller.send();
      repository.pendingConfirm = Completer();
      final confirm = controller.confirm('012345');
      expect(await controller.confirm('012345'), isFalse);
      expect(repository.confirms, 1);
      repository.pendingConfirm!.complete(
        DateTime.now().add(const Duration(minutes: 30)),
      );
      expect(await confirm, isTrue);
      expect(proof, 'correo-verificado');
      expect(controller.verified, isTrue);
      email.text = 'otra@gmail.com';
      expect(controller.verified, isFalse);
      expect(proof, isNull);
      expect(controller.challenge, isNull);
    },
  );

  test('descarta una confirmación tardía si el correo cambió', () async {
    await controller.send();
    repository.pendingConfirm = Completer();
    final confirm = controller.confirm('123456');
    email.text = 'otra@gmail.com';
    repository.pendingConfirm!.complete(
      DateTime.now().add(const Duration(minutes: 30)),
    );
    expect(await confirm, isFalse);
    expect(controller.verified, isFalse);
    expect(proof, isNull);
  });

  test(
    'no envía códigos incompletos y permite corregir un código rechazado',
    () async {
      await controller.send();
      expect(await controller.confirm('12345'), isFalse);
      expect(await controller.confirm('12345a'), isFalse);
      expect(repository.confirms, 0);
      repository.rejectCode = true;
      expect(await controller.confirm('000000'), isFalse);
      expect(controller.error, 'Código incorrecto o vencido.');
      expect(controller.busy, isFalse);
      repository.rejectCode = false;
      expect(await controller.confirm('012345'), isTrue);
      expect(controller.error, isNull);
      expect(repository.sentCode, '012345');
    },
  );

  for (final size in [
    const Size(320, 640),
    const Size(393, 852),
    const Size(1280, 800),
  ]) {
    testWidgets(
      'el diálogo se adapta a $size y no duplica la confirmación automática',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await controller.send();
        repository.pendingConfirm = Completer();
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) =>
                        RegistrationEmailDialog(controller: controller),
                  ),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.enterText(find.byType(TextField), '012345');
        await tester.pump();
        await tester.tap(find.text('Verificando…'));
        expect(repository.confirms, 1);
        repository.pendingConfirm!.complete(
          DateTime.now().add(const Duration(minutes: 30)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(controller.verified, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
