import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/desktop/desktop_scope.dart';
import 'package:gesto_pago_app/app/desktop/desktop_shell.dart';
import 'package:gesto_pago_app/app/desktop/desktop_theme.dart';
import 'package:gesto_pago_app/core/ui/desktop/desktop_table.dart';
import 'package:gesto_pago_app/core/ui/service_image.dart';
import 'package:gesto_pago_app/features/accounts/data/models/managed_account.dart';
import 'package:gesto_pago_app/features/accounts/presentation/pages/desktop/accounts_desktop_view.dart';

void main() {
  testWidgets(
    'las cuentas de escritorio se seleccionan sin ofrecer desactivación',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: desktopTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: AccountsDesktopView(
                accounts: const [
                  ManagedAccount(
                    id: 1,
                    lastFour: '0724',
                    balance: 2450,
                    status: 'ACTIVA',
                  ),
                  ManagedAccount(
                    id: 2,
                    lastFour: '0186',
                    balance: 0,
                    status: 'INACTIVA',
                  ),
                ],
                status: const SizedBox.shrink(),
                onRefresh: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Desactivar'), findsNothing);
      await tester.tap(find.text('Cuenta •••• 0186'));
      await tester.pumpAndSettle();
      expect(
        find.text('Esta cuenta no está disponible para realizar pagos.'),
        findsOneWidget,
      );
      expect(find.textContaining('Desactivar'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('la imagen ausente conserva un cuadro con iniciales legibles', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: desktopTheme(),
        home: const Scaffold(
          body: Center(child: ServiceImage(name: 'Telcel')),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ServiceImage)), const Size(48, 48));
    expect(find.text('TE'), findsOneWidget);
    expect(ServiceImage.initials('CFE'), 'CFE');
    expect(ServiceImage.initials('Totalplay'), 'TO');
    expect(tester.takeException(), isNull);
  });
  testWidgets('el cambio de servicio renueva la imagen de la misma fila', (
    tester,
  ) async {
    Widget row(String name, int serviceId) => MaterialApp(
      home: Scaffold(
        body: ServiceImage(name: name, serviceId: serviceId),
      ),
    );

    await tester.pumpWidget(row('ABIB', 1));
    await tester.pumpAndSettle();
    final previousImage = tester.state(find.byType(Image));

    await tester.pumpWidget(row('Telcel', 133));
    await tester.pumpAndSettle();
    final currentImage = tester.state(find.byType(Image));

    expect(previousImage.mounted, isFalse);
    expect(currentImage, isNot(same(previousImage)));
    expect(
      (tester.widget<Image>(find.byType(Image)).image as NetworkImage).url,
      'https://gestopago.portalventas.net/sistema/images/gestopago/servicios/133.png',
    );
    expect(find.text('TE'), findsOneWidget);
    expect(find.text('ABIB'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'la cabecera muestra el nombre a la derecha y conserva la navegación',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final tab = ValueNotifier(0);
      addTearDown(tab.dispose);
      int? selected;
      var signedOut = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: desktopTheme(),
          home: DesktopScope(
            tab: tab,
            onSelect: (value) => selected = value,
            onLogout: () => signedOut = true,
            closing: false,
            customerName: 'Mariana López Cruz',
            child: const DesktopShell(
              title: 'Catálogo',
              child: Text('Servicios'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopRight(find.text('Mariana López Cruz')).dx,
        greaterThan(1200),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(selected, 1);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(signedOut, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('el enlace resalta sus letras con el puntero y el teclado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: desktopTheme(),
        home: Scaffold(
          body: Center(
            child: DesktopTableLink(label: 'Ver detalle', onPressed: () {}),
          ),
        ),
      ),
    );
    TextStyle renderedStyle() =>
        (tester.renderObject<RenderParagraph>(find.text('Ver detalle')).text
                as TextSpan)
            .style!;
    final normal = renderedStyle();
    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: Offset.zero);
    await pointer.moveTo(tester.getCenter(find.text('Ver detalle')));
    await tester.pumpAndSettle();
    expect(renderedStyle().fontWeight, normal.fontWeight);
    expect(renderedStyle().color, isNot(normal.color));
    expect(renderedStyle().shadows, anyOf(isNull, isEmpty));
    expect(
      renderedStyle().color!.computeLuminance(),
      greaterThan(normal.color!.computeLuminance()),
    );
    await pointer.removePointer();
    await tester.pumpAndSettle();
    expect(renderedStyle().fontWeight, normal.fontWeight);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(renderedStyle().fontWeight, normal.fontWeight);
    expect(tester.takeException(), isNull);
  });
}
