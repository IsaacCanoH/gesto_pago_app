import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/accounts/data/accounts_repository.dart';
import 'package:gesto_pago_app/features/accounts/presentation/pages/accounts_page.dart';

void main() {
  Widget app(_AccountsClient client, {VoidCallback? onExpired}) => MaterialApp(
    theme: gestoPagoTheme(),
    home: Scaffold(
      body: AccountsPage(
        repository: AccountsRepository(client),
        token: 'jwt-prueba',
        onSessionExpired: onExpired ?? () {},
      ),
    ),
  );

  testWidgets(
    'consulta saldo y estado de las cuentas sin permitir su desactivación',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = _AccountsClient();
      await tester.pumpWidget(app(client));
      await tester.pumpAndSettle();
      expect(find.text('Cuenta •••• 0724'), findsOneWidget);
      expect(find.text('Cuenta •••• 1023'), findsOneWidget);
      expect(find.text('Cuenta •••• 9000'), findsOneWidget);
      expect(find.text('Activa'), findsNWidgets(2));
      expect(find.text('Inactiva'), findsOneWidget);
      expect(find.text(r'$150.00 MXN'), findsOneWidget);
      expect(find.textContaining('Desactivar'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.ensureVisible(find.byTooltip('Actualizar cuentas'));
      await tester.tap(find.byTooltip('Actualizar cuentas'));
      await tester.pumpAndSettle();
      expect(client.loads, 2);
      expect(client.posts, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('una sesión vencida mantiene el regreso al inicio de sesión', (
    tester,
  ) async {
    final client = _AccountsClient()
      ..failure = const ApiException('Sesión vencida', statusCode: 401);
    var returned = false;
    await tester.pumpWidget(app(client, onExpired: () => returned = true));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Volver a iniciar sesión'));
    await tester.tap(find.text('Volver a iniciar sesión'));
    expect(returned, isTrue);
    expect(client.posts, 0);
  });
}

class _AccountsClient extends ApiClient {
  _AccountsClient() : super(null);
  int loads = 0;
  int posts = 0;
  ApiException? failure;

  @override
  Future<Map<String, dynamic>> get(String path, {required String token}) async {
    expect(path, 'cuentas/propias/gestion');
    loads++;
    if (failure case final error?) throw error;
    return {
      'codigo': 0,
      'datos': [
        {
          'idCuenta': 7,
          'ultimosDigitos': '0724',
          'saldo': 0,
          'estatus': 'ACTIVA',
        },
        {
          'idCuenta': 8,
          'ultimosDigitos': '1023',
          'saldo': 150,
          'estatus': 'ACTIVA',
        },
        {
          'idCuenta': 9,
          'ultimosDigitos': '9000',
          'saldo': 0,
          'estatus': 'INACTIVA',
        },
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    posts++;
    throw StateError(
      'La consulta de cuentas no realiza operaciones de escritura',
    );
  }
}
