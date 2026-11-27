import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/app.dart';

import 'package:gesto_pago_app/core/network/api_client.dart';

import 'package:gesto_pago_app/features/accounts/data/accounts_repository.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/data/customer_profile_repository.dart';
import 'package:gesto_pago_app/features/catalog/data/catalog_repository.dart';
import 'package:gesto_pago_app/features/catalog/data/models/product.dart';
import 'package:gesto_pago_app/features/history/data/history_repository.dart';
import 'package:gesto_pago_app/features/purchases/data/purchases_repository.dart';
import 'package:gesto_pago_app/features/registration/data/registration_repository.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_fields.dart';

import 'support/registration_fixtures.dart';

class WebFixtureClient extends ApiClient {
  WebFixtureClient({this.enroll = false}) : super(null);
  bool enroll;
  final requests = <String>[];
  var settled = false;
  var wrongPin = true;
  Map<String, dynamic> result(String upc, String status) => {
    'codigo': 0,
    'upc': upc,
    'estatus': status,
    'fechaCreacion': '2026-11-23T14:32:00',
    'fechaResolucion': '2026-11-23T14:35:00',
    'numeroAutorizacion': '018347',
    'ultimosDigitos': '0724',
  };
  @override
  Future<Map<String, dynamic>> get(String path, {required String token}) async {
    requests.add(path);
    if (path == 'gestopago/productos') {
      return {
        'codigo': 0,
        'datos': [
          for (var i = 0; i < 12; i++)
            {
              'idProducto': i + 1,
              'idServicio': i == 0 ? 133 : i + 1,
              'idCatTipoServicio': 1,
              'servicio': i == 0
                  ? 'Telcel'
                  : 'Servicio ${i.toString().padLeft(2, '0')}',
              'producto': i == 0 ? 'Recarga Telcel 100' : 'Pago servicio $i',
              'tipoFront': i == 0 ? 1 : 2,
              'precio': i == 0 ? 100 : null,
              'leyenda': 'Verifica tu referencia antes de continuar.',
            },
        ],
      };
    }
    if (path == 'cuentas/propias') {
      return {
        'codigo': 0,
        'datos': [
          {'idCuenta': 9, 'ultimosDigitos': '0724'},
        ],
      };
    }
    if (path == 'cuentas/propias/gestion') {
      return {
        'codigo': 0,
        'datos': [
          {
            'idCuenta': 9,
            'ultimosDigitos': '0724',
            'saldo': 2450,
            'estatus': 'ACTIVA',
          },
          {
            'idCuenta': 10,
            'ultimosDigitos': '0186',
            'saldo': 0,
            'estatus': 'INACTIVA',
          },
        ],
      };
    }
    throw StateError('GET inesperado $path');
  }

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    requests.add(path);
    if (path == 'auth/totp/login') {
      return {
        'codigo': 0,
        'datos': {
          'idVerificacion': 'reto-web',
          'expiraEn': DateTime.now()
              .add(const Duration(minutes: 5))
              .toIso8601String(),
          'metodo': 'TOTP',
          'requiereVinculacion': enroll,
          if (enroll) 'claveConfiguracion': 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
          if (enroll) 'uriConfiguracion': 'otpauth://totp/Gesto%20Pago%3Acliente%40example.com?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Gesto%20Pago&algorithm=SHA1&digits=6&period=30',
        },
      };
    }
    if (path == 'auth/2fa/verificar') {
      if (body['codigo'] == '000000') {
        throw const ApiException('Código inválido', statusCode: 401);
      }
      enroll = false;
      return {
        'codigo': 0,
        'datos': {
          'token': 'jwt-prueba',
          'expiraEn': DateTime.now()
              .add(const Duration(hours: 1))
              .toIso8601String(),
        },
      };
    }
    if (path == 'auth/logout') return {'codigo': 0};
    if (path == 'clientes') {
      return {
        'codigo': 0,
        'datos': {
          'clienteId': 42,
          'numeroCuenta': '00000000000000000724',
          'saldoInicial': 0,
        },
      };
    }
    if (path == 'pagos') {
      if (wrongPin) {
        wrongPin = false;
        throw const ApiException(
          'PIN inválido',
          statusCode: 403,
          serverMessage: 'PIN de autorización inválido',
        );
      }
      return result('UPC-WEB-1', 'PENDIENTE');
    }
    if (path == 'pagos/consultar') {
      settled = true;
      return result(body['upc'] as String, 'EXITOSO');
    }
    if (path == 'clientes/buscar') {
      return {
        'codigo': 0,
        'datos': {
          'resultados': {
            'content': [
              {
                'nombre': 'Mariana',
                'apellidoPaterno': 'López',
                'apellidoMaterno': 'Cruz',
                'correo': 'cliente@example.com',
              },
            ],
            'page': {'totalElements': 1},
          },
        },
      };
    }
    if (path == 'pagos/historial') {
      return {
        'codigo': 0,
        'datos': {
          'content': [
            for (final status in ['EXITOSO', 'PENDIENTE', 'FALLIDO'])
              {
                ...result('UPC-$status', status),
                'producto': 'Recarga Telcel 100',
                'monto': 100,
                'tipoFront': 1,
              },
          ],
          'page': {'number': body['pagina'], 'totalPages': 1},
        },
      };
    }
    throw StateError('POST inesperado $path');
  }
}

GestoPagoApp fixtureApp(WebFixtureClient client) => GestoPagoApp(
  authRepository: AuthRepository(client, useAuthenticator: true),
  customerProfileRepository: CustomerProfileRepository(client),
  catalogRepository: CatalogRepository(client),
  accountsRepository: AccountsRepository(client),
  historyRepository: HistoryRepository(client),
  purchasesRepository: PurchasesRepository(client),
  registrationRepository: RegistrationRepository(client),
);

Future<void> click(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    'cliente@example.com',
  );
  await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
  await click(tester, find.text('Iniciar sesión'));
  await tester.enterText(find.byType(TextField).last, '123456');
  await click(tester, find.text('Verificar código'));
}

void main() {
  testWidgets(
    'web vincula con QR o clave, valida y no vuelve a mostrar el secreto',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = WebFixtureClient(enroll: true);
      await tester.pumpWidget(fixtureApp(client));
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'cliente@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'ClaveSegura1!');
      await click(tester, find.text('Iniciar sesión'));
      expect(find.text('Configura tu autenticador'), findsOneWidget);
      expect(find.text('Escanear código QR'), findsOneWidget);
      expect(find.text('Introducir clave de configuración'), findsOneWidget);
      expect(find.textContaining('Reenviar código'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '000000');
      await click(tester, find.text('Vincular y continuar'));
      expect(
        find.textContaining('código actual de Google Authenticator'),
        findsOneWidget,
      );
      expect(find.text('Recargas y pagos de servicios'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '123456');
      await click(tester, find.text('Vincular y continuar'));
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      await click(tester, find.text('Cerrar sesión'));
      await login(tester);
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      expect(find.text('Copiar clave'), findsNothing);
      expect(
        client.requests.where((path) => path == 'auth/totp/login'),
        hasLength(2),
      );
      expect(
        client.requests.where((path) => path == 'auth/2fa/reenviar'),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
    skip: !kIsWeb,
  );

  testWidgets(
    'web completa acceso, compra, consulta, historial, cuentas sin cancelación y logout',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1568, 1003));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = WebFixtureClient();
      await tester.pumpWidget(fixtureApp(client));
      await click(tester, find.text('Iniciar sesión'));
      expect(client.requests, isEmpty);
      expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
      await login(tester);
      expect(find.text('Recargas y pagos de servicios'), findsOneWidget);
      expect(find.text('Mariana López Cruz'), findsOneWidget);
      expect(find.text('cliente@example.com'), findsNothing);
      expect(find.text('Página 1 de 2'), findsOneWidget);
      await click(tester, find.text('Siguiente'));
      expect(find.text('Página 2 de 2'), findsOneWidget);
      await click(tester, find.text('Anterior'));
      await click(tester, find.text('Recargas'));
      await click(tester, find.text('Ver detalle').first);
      await click(tester, find.text('Revisar compra'));
      expect(find.text('Selecciona un importe.'), findsOneWidget);
      final dropdown = find.byType(DropdownButtonFormField<ProductOffer>).first;
      await click(tester, dropdown);
      await click(tester, find.textContaining('Recarga Telcel 100 ·').last);
      await tester.enterText(find.byType(TextFormField).last, '5512345678');
      await click(tester, find.text('Revisar compra'));
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('Ingresa los seis dígitos del PIN.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123456');
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('El PIN es incorrecto.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '123456');
      await click(tester, find.text('Confirmar pago'));
      expect(find.text('Pago pendiente'), findsOneWidget);
      await click(tester, find.text('Consultar estado'));
      expect(find.text('Pago exitoso'), findsOneWidget);
      await click(tester, find.text('Volver al catálogo'));
      await click(tester, find.text('Historial').last);
      expect(find.text('Pago fallido'), findsOneWidget);
      expect(find.text('Pago pendiente'), findsOneWidget);
      await click(tester, find.text('Ver detalle').first);
      expect(find.text('•••• 0724'), findsOneWidget);
      await click(tester, find.text('Volver al historial'));
      await click(tester, find.text('Mis cuentas').last);
      expect(find.text('Cuenta •••• 0724'), findsWidgets);
      expect(find.textContaining('Desactivar'), findsNothing);
      await click(tester, find.text('Cuenta •••• 0186'));
      expect(
        find.text('Esta cuenta no está disponible para realizar pagos.'),
        findsOneWidget,
      );
      await click(tester, find.text('Cerrar sesión'));
      expect(find.text('Bienvenido'), findsOneWidget);
      expect(
        client.requests.where((path) => path == 'cuentas/desactivar'),
        isEmpty,
      );
      expect(client.requests.where((path) => path == 'pagos'), hasLength(2));
      expect(tester.takeException(), isNull);
    },
    skip: !kIsWeb,
  );

  testWidgets('web conserva los siete pasos y valida antes de registrar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = WebFixtureClient();
    await tester.pumpWidget(fixtureApp(client));
    await click(tester, find.text('Regístrate'));
    await click(tester, find.text('Continuar'));
    expect(client.requests, isEmpty);
    final form = tester
        .widget<RegistrationTextField>(find.byType(RegistrationTextField).first)
        .form;
    for (final entry in validRegistration().entries) {
      form[entry.key].text = entry.value;
    }
    for (var i = 0; i < 6; i++) {
      await click(tester, find.text('Continuar'));
    }
    expect(find.text('Revisa tus datos'), findsOneWidget);
    await click(tester, find.text('Crear mi cuenta'));
    expect(find.text('Registro completado'), findsOneWidget);
    expect(find.text('•••• 0724'), findsOneWidget);
    expect(client.requests.where((path) => path == 'clientes'), hasLength(1));
    await click(tester, find.text('Iniciar sesión'));
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, skip: !kIsWeb);
}
