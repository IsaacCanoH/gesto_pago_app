import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/registration/data/registration_catalog_repository.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_catalogs_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/controllers/registration_form_controller.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_catalog_select.dart';

import 'support/registration_catalog_fixtures.dart';
import 'support/registration_fixtures.dart';

class _ControlledClient extends RegistrationCatalogFixtureClient {
  Future<Map<String, dynamic>>? Function(String)? handler;

  @override
  Future<Map<String, dynamic>> getPublic(String path) {
    final response = handler?.call(path);
    if (response != null) {
      requests.add(path);
      return response;
    }
    return super.getPublic(path);
  }
}

void main() {
  test('reutiliza consultas en curso y guarda catálogos cargados por identificador', () async {
    final client = _ControlledClient();
    final pending = Completer<Map<String, dynamic>>();
    client.handler = (_) => pending.future;
    final repository = RegistrationCatalogRepository(client);
    final first = repository.load(RegistrationField.occupation);
    final second = repository.load(RegistrationField.occupation);
    pending.complete({
      'codigo': 0,
      'datos': client.responses['catalogos/ocupaciones'],
    });
    expect(await first, same(await second));
    expect(
      await repository.load(RegistrationField.occupation),
      same(await first),
    );
    expect(client.requests, ['catalogos/ocupaciones']);
  });

  test(
    'no conserva una respuesta fallida y permite volver a consultar',
    () async {
      final client = _ControlledClient();
      client.handler = (_) => Future.error(const ApiException('Sin conexión'));
      final repository = RegistrationCatalogRepository(client);
      await expectLater(
        repository.load(RegistrationField.country),
        throwsA(isA<ApiException>()),
      );
      client.handler = null;
      expect(await repository.load(RegistrationField.country), hasLength(2));
      expect(client.requests, hasLength(2));
    },
  );

  test(
    'rechaza opciones duplicadas y estados de un país distinto al solicitado',
    () async {
      final client = _ControlledClient();
      final repository = RegistrationCatalogRepository(client);
      client.handler = (_) async => {
        'codigo': 0,
        'datos': [
          {'id': 'repetido', 'nombre': 'Primero'},
          {'id': 'repetido', 'nombre': 'Segundo'},
        ],
      };
      await expectLater(
        repository.load(RegistrationField.occupation),
        throwsA(isA<ApiException>()),
      );
      client.handler = (_) async => {
        'codigo': 0,
        'datos': [
          {'id': 'MX-09', 'nombre': 'Ciudad de México', 'idPais': 'US'},
        ],
      };
      await expectLater(
        repository.load(RegistrationField.state, parentId: 'MX'),
        throwsA(isA<ApiException>()),
      );
    },
  );

  test('mantiene etiquetas cortas y permite buscar en la denominación completa sin acentos', () {
    final option = RegistrationCatalogOption.fromJson(
      RegistrationCatalogFixtureClient()
          .responses['catalogos/ocupaciones']!
          .last,
    );
    expect(option.name.length, lessThanOrEqualTo(100));
    expect(option.matches('  INSTRUMENTOS INDUSTRIALES  '), isTrue);
    expect(option.matches('refrigeracion'), isTrue);
    expect(option.matches('ocupación inventada'), isFalse);
  });

  test('selecciona defaults del catálogo y limpia estado y municipio al cambiar país', () async {
    final form = RegistrationFormController();
    final catalogs = RegistrationCatalogsController(
      RegistrationCatalogRepository(RegistrationCatalogFixtureClient()),
      onSelected: form.selectCatalog,
    );
    addTearDown(form.dispose);
    addTearDown(catalogs.dispose);
    await catalogs.initialize();
    expect(form.text(RegistrationField.country), 'México');
    expect(form.text(RegistrationField.nationality), 'Mexicana');
    expect(catalogs.enabled(RegistrationField.municipality), isFalse);
    await catalogs.select(
      RegistrationField.state,
      catalogs.options(RegistrationField.state).first,
    );
    await catalogs.select(
      RegistrationField.municipality,
      catalogs.options(RegistrationField.municipality).first,
    );
    expect(form.text(RegistrationField.municipality), 'Cuauhtémoc');
    await catalogs.select(
      RegistrationField.country,
      catalogs.options(RegistrationField.country).last,
    );
    expect(form.text(RegistrationField.state), isEmpty);
    expect(form.text(RegistrationField.municipality), isEmpty);
    expect(catalogs.options(RegistrationField.state).single.id, 'CSC-CA');
    await catalogs.select(
      RegistrationField.state,
      catalogs.options(RegistrationField.state).single,
    );
    expect(catalogs.options(RegistrationField.municipality), isEmpty);
    expect(form.validate([RegistrationField.municipality]), isFalse);
  });

  test('descarta respuestas y errores tardíos de un estado anterior', () async {
    final client = _ControlledClient();
    final previous = Completer<Map<String, dynamic>>();
    client.handler = (path) =>
        path.endsWith('MX-09/municipios') ? previous.future : null;
    final form = RegistrationFormController();
    final catalogs = RegistrationCatalogsController(
      RegistrationCatalogRepository(client),
      onSelected: form.selectCatalog,
    );
    addTearDown(form.dispose);
    addTearDown(catalogs.dispose);
    await catalogs.initialize();
    final oldRequest = catalogs.select(
      RegistrationField.state,
      catalogs.options(RegistrationField.state).first,
    );
    await catalogs.select(
      RegistrationField.state,
      catalogs.options(RegistrationField.state).last,
    );
    previous.completeError(
      const ApiException('Error de una selección anterior'),
    );
    await oldRequest;
    expect(catalogs.error(RegistrationField.municipality), isNull);
    expect(
      catalogs.options(RegistrationField.municipality).single.parentId,
      'MX-11',
    );
    expect(catalogs.loading(RegistrationField.municipality), isFalse);
  });

  test('acepta únicamente una opción seleccionada y elimina la validez si se altera su texto', () {
    final form = RegistrationFormController();
    addTearDown(form.dispose);
    form[RegistrationField.occupation].text = 'Ocupación escrita a mano';
    expect(form.validate([RegistrationField.occupation]), isFalse);
    form.selectCatalog(
      RegistrationField.occupation,
      RegistrationCatalogOption(id: '2641', name: 'Técnico eléctrico'),
    );
    expect(form.validate([RegistrationField.occupation]), isTrue);
    form[RegistrationField.occupation].text = 'Otra cosa';
    expect(form.validate([RegistrationField.occupation]), isFalse);
  });

  test('no asigna opciones inventadas y no modifica un formulario después de cerrar la pantalla', () async {
    final client = _ControlledClient();
    final form = RegistrationFormController();
    final catalogs = RegistrationCatalogsController(
      RegistrationCatalogRepository(client),
      onSelected: form.selectCatalog,
    );
    await catalogs.initialize();
    await catalogs.select(
      RegistrationField.occupation,
      RegistrationCatalogOption(id: 'inexistente', name: 'Inventada'),
    );
    expect(form.text(RegistrationField.occupation), isEmpty);
    final pending = Completer<Map<String, dynamic>>();
    client.handler = (_) => pending.future;
    final request = catalogs.select(
      RegistrationField.country,
      catalogs.options(RegistrationField.country).last,
    );
    catalogs.dispose();
    form.dispose();
    pending.complete({
      'codigo': 0,
      'datos': client.responses['catalogos/paises/US/estados'],
    });
    await request;
  });

  for (final width in [320.0, 1440.0]) {
    testWidgets(
      'busca y selecciona una ocupación de la lista en ancho $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final form = RegistrationFormController();
        final catalogs = RegistrationCatalogsController(
          RegistrationCatalogRepository(RegistrationCatalogFixtureClient()),
          onSelected: form.selectCatalog,
        );
        addTearDown(form.dispose);
        addTearDown(catalogs.dispose);
        await catalogs.initialize();
        seedRegistrationForm(form);
        form.selectCatalog(RegistrationField.occupation, null);
        await tester.pumpWidget(
          MaterialApp(
            theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 500,
                  child: ListenableBuilder(
                    listenable: catalogs,
                    builder: (_, _) => RegistrationCatalogSelect(
                      form: form,
                      catalogs: catalogs,
                      field: RegistrationField.occupation,
                      label: 'Ocupación',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.widget<TextField>(find.byType(TextField)).readOnly,
          isTrue,
        );
        await tester.tap(find.byTooltip('Seleccionar Ocupación'));
        await tester.pumpAndSettle();
        final optionsPanel = find.descendant(
          of: find.byType(RegistrationCatalogOptions),
          matching: find.byType(CustomScrollView),
        );
        final fullHeight = tester.getSize(optionsPanel).height;
        expect(fullHeight, lessThanOrEqualTo(320));
        final search = find.byWidgetPredicate(
          (widget) => widget is TextField && !widget.readOnly,
        );
        expect(tester.widget<TextField>(search).focusNode!.hasFocus, isFalse);
        await tester.enterText(search, 'instrumentos industriales');
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Supervisor de mantenimiento mecánico, vehículos, instrumentación y refrigeración',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            RegistrationCatalogFixtureClient()
                    .responses['catalogos/ocupaciones']!
                    .last['descripcion']!
                as String,
          ),
          findsNothing,
        );
        expect(find.byType(Dialog), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.enterText(search, 'ocupación inventada');
        await tester.pumpAndSettle();
        expect(find.text('Sin coincidencias'), findsOneWidget);
        expect(form.text(RegistrationField.occupation), isEmpty);
        await tester.enterText(search, 'TECNICO ELECTRICO');
        await tester.pumpAndSettle();
        final singleHeight = tester.getSize(optionsPanel).height;
        expect(singleHeight, lessThan(fullHeight));
        expect(singleHeight, lessThan(150));
        await tester.enterText(search, '');
        await tester.pumpAndSettle();
        expect(tester.getSize(optionsPanel).height, closeTo(fullHeight, 1));
        await tester.enterText(search, 'TECNICO ELECTRICO');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Técnico eléctrico'));
        await tester.pumpAndSettle();
        expect(form.text(RegistrationField.occupation), 'Técnico eléctrico');
        expect(form.validate([RegistrationField.occupation]), isTrue);
        expect(form.request.toJson()['ocupacion'], 'Técnico eléctrico');
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('conserva el selector accesible con teclado y texto grande', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final searchController = TextEditingController();
    final searchFocus = FocusNode();
    addTearDown(searchController.dispose);
    addTearDown(searchFocus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: gestoPagoTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            viewInsets: const EdgeInsets.only(bottom: 240),
            textScaler: TextScaler.linear(1.6),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SizedBox(
            height: 180,
            child: RegistrationCatalogOptions(
              label: 'Ocupación',
              width: 320,
              maxHeight: 180,
              options: [
                RegistrationCatalogOption(
                  id: '2641',
                  name: 'Técnico eléctrico',
                ),
              ],
              search: searchController,
              focusNode: searchFocus,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    final search = find.byType(TextField);
    await tester.enterText(search, 'eléctrico');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Técnico eléctrico'));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('muestra un error recuperable cuando falla un catálogo', (
    tester,
  ) async {
    final client = _ControlledClient();
    client.handler = (_) => Future.error(
      const ApiException('No pudimos conectar. Intenta de nuevo.'),
    );
    final form = RegistrationFormController();
    final catalogs = RegistrationCatalogsController(
      RegistrationCatalogRepository(client),
      onSelected: form.selectCatalog,
    );
    addTearDown(form.dispose);
    addTearDown(catalogs.dispose);
    await catalogs.load(RegistrationField.occupation);
    await tester.pumpWidget(
      MaterialApp(
        theme: gestoPagoTheme(),
        home: Scaffold(
          body: ListenableBuilder(
            listenable: catalogs,
            builder: (_, _) => RegistrationCatalogSelect(
              form: form,
              catalogs: catalogs,
              field: RegistrationField.occupation,
              label: 'Ocupación',
            ),
          ),
        ),
      ),
    );
    expect(find.text('No pudimos conectar. Intenta de nuevo.'), findsOneWidget);
    client.handler = null;
    await tester.tap(find.byTooltip('Reintentar Ocupación'));
    await tester.pumpAndSettle();
    expect(find.text('No pudimos conectar. Intenta de nuevo.'), findsNothing);
    expect(find.byTooltip('Seleccionar Ocupación'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
