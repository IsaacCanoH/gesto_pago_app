import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/features/history/data/models/transaction.dart';
import 'package:gesto_pago_app/features/history/presentation/pages/transaction_detail_page.dart';
import 'package:gesto_pago_app/features/purchases/data/models/purchase_draft.dart';
import 'package:gesto_pago_app/features/purchases/data/models/purchase_result.dart';
import 'package:gesto_pago_app/features/purchases/presentation/pages/purchase_result_page.dart';
import 'package:gesto_pago_app/features/purchases/presentation/widgets/payment_issue.dart';

const _draft = PurchaseDraft(
  serviceId: 20,
  productId: 201,
  type: 2,
  serviceName: 'Servicio de prueba',
  productName: 'Pago de prueba',
  reference: '000123',
  amountInCents: 10000,
);

void main() {
  test('lee únicamente los campos de motivo y conserva el texto exacto', () {
    final result = PurchaseResult.fromJson({
      'upc': 'P12345678901234',
      'estatus': 'FALLIDO',
      'mensajeProveedor': '  Acceso denegado.  ',
      'detalleComunicacion': 'Error HTTP 403.',
      'codigoProveedor': '02',
      'idTransaccionProveedor': '-1',
      'codigoHttpProveedor': 403,
    });
    expect(result.providerMessage, '  Acceso denegado.  ');
    expect(result.communicationDetail, 'Error HTTP 403.');
    expect(result.providerCode, '02');
    expect(result.providerTransactionId, '-1');
    expect(result.providerHttpStatus, 403);
    expect(result.hasIssue, isTrue);
    for (final status in PurchaseStatus.values) {
      expect(
        PurchaseResult(
          upc: 'P1',
          status: status,
          providerMessage: 'Mensaje del proveedor',
          communicationDetail: 'Error de comunicación',
          providerHttpStatus: 403,
        ).hasIssue,
        status == PurchaseStatus.rejected,
      );
    }
    for (final invalid in [
      null,
      '',
      '   ',
      42,
      {'message': 'no mostrar'},
    ]) {
      final old = PurchaseResult.fromJson({
        'upc': 'P12345678901234',
        'estatus': 'PENDIENTE',
        'mensajeProveedor': invalid,
        'detalleComunicacion': invalid,
        'codigoProveedor': invalid,
        'idTransaccionProveedor': invalid,
        'codigoHttpProveedor': invalid,
      });
      expect(old.providerTransactionId, isNull);
      expect(old.providerMessage, isNull);
      expect(old.communicationDetail, isNull);
      expect(old.providerHttpStatus, isNull);
      expect(old.hasIssue, isFalse);
    }
  });

  for (final width in [320.0, 1200.0]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('mensaje largo y códigos legibles: $width / $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final message =
            'El proveedor rechazó la solicitud por una restricción de acceso. ' *
            14;
        final result = PurchaseResult(
          upc: 'P12345678901234',
          status: PurchaseStatus.rejected,
          providerMessage: message,
          providerCode: '02',
          providerTransactionId: '-1',
          providerHttpStatus: 403,
          communicationDetail: 'Gestopago respondió con un error HTTP 403.',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: width > 700 ? desktopTheme() : gestoPagoTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: PaymentIssue(result: result),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Motivo del fallo'), findsOneWidget);
        expect(find.text('Mensaje de Gestopago'), findsOneWidget);
        expect(find.text('Información de la aplicación'), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        final labelRect = tester.getRect(find.text('Mensaje de Gestopago'));
        final headingRect = tester.getRect(find.text('Motivo del fallo'));
        expect(labelRect.top, greaterThan(headingRect.bottom));
        final messageRect = tester.getRect(find.text(message));
        expect(find.text('ID de transacción'), findsOneWidget);
        expect(find.text('-1'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('ID de transacción')).dy,
          greaterThan(messageRect.bottom),
        );
        expect(messageRect.left, greaterThan(labelRect.right));
        expect(messageRect.top, closeTo(labelRect.top, 2));
        await tester.ensureVisible(find.text('Respuesta HTTP'));
        expect(find.text('403'), findsOneWidget);
        expect(find.text('Código de Gestopago: 02'), findsNothing);
        expect(find.text('02'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  testWidgets(
    'solo un pago fallido muestra el apartado, incluso si otros estados traen mensajes',
    (tester) async {
      Future<void> show(PurchaseResult result) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PaymentIssue(result: result)),
        ),
      );
      await show(
        const PurchaseResult(upc: 'P1', status: PurchaseStatus.rejected),
      );
      expect(
        find.text('No hay un motivo registrado para este pago.'),
        findsOneWidget,
      );
      await show(
        const PurchaseResult(
          upc: 'P1',
          status: PurchaseStatus.successful,
          providerMessage: 'Error antiguo',
          providerTransactionId: '-1',
          communicationDetail: 'Error de conexión',
        ),
      );
      expect(find.text('Motivo del fallo'), findsNothing);
      expect(find.text('Error antiguo'), findsNothing);
      expect(find.text('ID de transacción'), findsNothing);
      expect(find.text('-1'), findsNothing);
      await show(
        const PurchaseResult(
          upc: 'P1',
          status: PurchaseStatus.pending,
          providerMessage: 'Mensaje del pago pendiente',
          providerCode: '82',
          providerTransactionId: '-1',
          providerHttpStatus: 403,
          communicationDetail:
              'Se agotó el tiempo de espera al comunicarse con Gestopago.',
        ),
      );
      expect(find.text('Motivo del fallo'), findsNothing);
      expect(find.text('Respuesta de Gestopago'), findsNothing);
      expect(find.text('Información de la aplicación'), findsNothing);
      expect(find.text('Mensaje de Gestopago'), findsNothing);
      expect(find.text('Mensaje del pago pendiente'), findsNothing);
      expect(find.text('Respuesta HTTP: 403'), findsNothing);
      expect(find.text('ID de transacción'), findsNothing);
      expect(find.text('-1'), findsNothing);
      expect(find.byType(Divider), findsNothing);
    },
  );

  testWidgets(
    'detalle del historial obtiene y muestra el rechazo con cuenta enmascarada',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: gestoPagoTheme(),
          home: TransactionDetailPage(
            transaction: PurchaseTransaction(
              product: 'Servicio de prueba',
              amount: 100,
              createdAt: DateTime(2026, 11, 28),
              upc: 'P12345678901234',
              status: PurchaseStatus.rejected,
            ),
            consultPurchase: (upc) async {
              expect(upc, 'P12345678901234');
              return const PurchaseResult(
                upc: 'P12345678901234',
                status: PurchaseStatus.rejected,
                accountLastFour: '0724',
                providerCode: '02',
                providerTransactionId: '-1',
                providerMessage: 'Solicitud rechazada por el proveedor.',
                productLegend: 'Conserva este comprobante.',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Motivo del fallo'), findsOneWidget);
      expect(
        find.text('Solicitud rechazada por el proveedor.'),
        findsOneWidget,
      );
      expect(find.text('•••• 0724'), findsOneWidget);
      expect(find.text('ID de transacción'), findsOneWidget);
      expect(find.text('-1'), findsOneWidget);
      expect(find.text('Leyenda del producto'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Conserva este comprobante.')).dy,
        greaterThan(tester.getBottomLeft(find.text('-1')).dy),
      );
      final legend = find.text('Conserva este comprobante.');
      await tester.ensureVisible(legend);
      expect(
        tester.getTopLeft(legend).dy,
        greaterThan(
          tester
              .getBottomLeft(find.text('Solicitud rechazada por el proveedor.'))
              .dy,
        ),
      );
      final legendStyle = tester.widget<Text>(legend).style!;
      expect(legendStyle.fontSize, 12);
      expect(legendStyle.fontStyle, FontStyle.italic);
      expect(tester.takeException(), isNull);
    },
  );

  for (final finalStatus in [
    PurchaseStatus.successful,
    PurchaseStatus.rejected,
  ]) {
    testWidgets(
      'el resultado oculta el motivo pendiente y respeta el estado $finalStatus',
      (tester) async {
        var consultations = 0;
        final pending = Completer<PurchaseResult>();
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: PurchaseResultPage(
              draft: _draft,
              accountLabel: 'Cuenta •••• 0724',
              result: const PurchaseResult(
                upc: 'P12345678901234',
                status: PurchaseStatus.pending,
                providerMessage: 'Mensaje del pago pendiente',
                providerHttpStatus: 403,
                communicationDetail:
                    'Gestopago respondió con un error HTTP 403.',
              ),
              consultPurchase: (upc) {
                consultations++;
                expect(upc, 'P12345678901234');
                return pending.future;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mensaje del pago pendiente'), findsNothing);
        expect(find.text('Motivo del fallo'), findsNothing);
        expect(find.text('Información de la aplicación'), findsNothing);
        expect(find.text('Pago pendiente'), findsOneWidget);
        final button = find.text('Consultar estado');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.tap(button);
        await tester.pump();
        pending.complete(
          PurchaseResult(
            upc: 'P12345678901234',
            status: finalStatus,
            authorization: finalStatus == PurchaseStatus.successful
                ? 'A2026'
                : null,
            providerMessage: 'Respuesta final del proveedor',
            providerTransactionId: '-1',
          ),
        );
        await tester.pumpAndSettle();
        expect(consultations, 1);
        expect(find.text(finalStatus.label), findsOneWidget);
        final expected = finalStatus == PurchaseStatus.rejected
            ? findsOneWidget
            : findsNothing;
        expect(find.text('Motivo del fallo'), expected);
        expect(find.text('Respuesta final del proveedor'), expected);
        expect(find.text('ID de transacción'), expected);
        expect(find.text('-1'), expected);
        expect(find.text('Consultar estado'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
