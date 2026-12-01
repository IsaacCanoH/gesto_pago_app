import 'package:gesto_pago_app/app/app.dart';

import 'registration_catalog_fixtures.dart';

import 'package:gesto_pago_app/core/network/api_client.dart';

import 'package:gesto_pago_app/features/accounts/data/accounts_repository.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/data/customer_profile_repository.dart';
import 'package:gesto_pago_app/features/catalog/data/catalog_repository.dart';
import 'package:gesto_pago_app/features/history/data/history_repository.dart';
import 'package:gesto_pago_app/features/purchases/data/purchases_repository.dart';
import 'package:gesto_pago_app/features/registration/data/registration_repository.dart';

class AppFixtureClient extends RegistrationCatalogFixtureClient {
  AppFixtureClient({this.enroll = false}) : super();
  bool enroll;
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
    if (path == 'auth/sesion') {
      return {
        'codigo': 0,
        'datos': {'activa': true},
      };
    }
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
              'tipoReferencia': i == 0 ? 'a' : 'b',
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
    if (path == 'clientes/registro/disponibilidad') {
      return {
        'codigo': 0,
        'datos': {'disponible': true},
      };
    }
    if (path == 'clientes/registro/correo/solicitar') {
      return {
        'codigo': 0,
        'datos': {
          'idVerificacion': '11111111-2222-4333-8444-555555555555',
          'expiraEn': DateTime.now()
              .add(const Duration(minutes: 5))
              .toIso8601String(),
          'reenviarEn': DateTime.now()
              .add(const Duration(seconds: 60))
              .toIso8601String(),
        },
      };
    }
    if (path == 'clientes/registro/correo/confirmar') {
      return {
        'codigo': 0,
        'datos': {
          'verificadoHasta': DateTime.now()
              .add(const Duration(minutes: 30))
              .toIso8601String(),
        },
      };
    }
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

GestoPagoApp fixtureApp(AppFixtureClient client) => GestoPagoApp(
  authRepository: AuthRepository(client, useAuthenticator: true),
  customerProfileRepository: CustomerProfileRepository(client),
  catalogRepository: CatalogRepository(client),
  accountsRepository: AccountsRepository(client),
  historyRepository: HistoryRepository(client),
  purchasesRepository: PurchasesRepository(client),
  registrationRepository: RegistrationRepository(client),
);
