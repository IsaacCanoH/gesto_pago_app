import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/app/theme.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/core/ui/app_backdrop.dart';
import 'package:gesto_pago_app/core/ui/app_widgets.dart';
import 'package:gesto_pago_app/core/ui/code_input.dart';
import 'package:gesto_pago_app/features/auth/data/auth_repository.dart';
import 'package:gesto_pago_app/features/auth/presentation/pages/login_page.dart';
import 'package:gesto_pago_app/features/auth/presentation/widgets/auth_page_layout.dart';
import 'package:gesto_pago_app/features/registration/data/registration_repository.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_catalog_option.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_catalog_select.dart';
import 'package:gesto_pago_app/features/registration/presentation/widgets/registration_layout.dart';

void main() {
  testWidgets(
    'el PIN permite tocar cualquier casilla, pegar seis dígitos y borrar',
    (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: gestoPagoTheme(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: CodeInput(
                  controller: controller,
                  focusNode: focus,
                  label: 'PIN de compras',
                  secret: true,
                ),
              ),
            ),
          ),
        ),
      );
      final code = find.byType(CodeInput);
      await tester.tapAt(tester.getTopRight(code) + const Offset(-20, 28));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      await tester.enterText(find.byType(TextField), '0123456');
      await tester.pump();
      expect(controller.text, '012345');
      expect(find.byIcon(Icons.circle), findsNWidgets(6));
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && widget.data == '012345',
        ),
        findsNothing,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );
      await tester.enterText(find.byType(TextField), '01234');
      await tester.pump();
      expect(find.byIcon(Icons.circle), findsNWidgets(5));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'desplazar las opciones oculta el teclado y conserva la búsqueda',
    (tester) async {
      final search = TextEditingController();
      final focus = FocusNode();
      addTearDown(search.dispose);
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: gestoPagoTheme(),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: RegistrationCatalogOptions(
                label: 'Municipio o alcaldía',
                options: List.generate(
                  30,
                  (index) => RegistrationCatalogOption(
                    id: '$index',
                    name: 'Municipio $index',
                  ),
                ),
                search: search,
                focusNode: focus,
                onSelected: (_) {},
                width: 320,
                maxHeight: 240,
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Municipio');
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isFalse);
      expect(search.text, 'Municipio');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final registration in [true, false]) {
    testWidgets(
      'el fondo completo permanece estable al abrir el teclado: $registration',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpWidget(
          MaterialApp(
            theme: gestoPagoTheme(),
            home: registration
                ? RegistrationLayout(
                    footer: FilledButton(
                      onPressed: () {},
                      child: const Text('Continuar'),
                    ),
                    child: const TextField(
                      decoration: InputDecoration(
                        labelText: 'Buscar municipio',
                      ),
                    ),
                  )
                : const AuthPageLayout(
                    title: 'Bienvenido',
                    subtitle: 'Inicia sesión para continuar',
                    showBrandName: true,
                    alignWithSignIn: true,
                    child: FieldError(
                      'El correo o la contraseña son incorrectos.',
                    ),
                  ),
          ),
        );
        await tester.pumpAndSettle();
        final scaffold = find.byType(Scaffold);
        Rect backgroundRect() => tester.getRect(
          find.byWidget(tester.widget<Scaffold>(scaffold).body!),
        );
        final original = backgroundRect();
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expect(backgroundRect(), original);
        expect(original.size, const Size(360, 800));
        if (registration) {
          expect(
            tester.getSize(find.byType(AppBackdrop)),
            const Size(360, 800),
          );
          expect(
            tester.getBottomLeft(find.text('Continuar')).dy,
            lessThanOrEqualTo(520),
          );
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final width in [320.0, 1200.0]) {
    testWidgets(
      'el aviso de sesión se presenta una sola vez y se adapta al texto: $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const message =
            'Tu sesión se cerró porque continuaste en otro dispositivo.';
        Widget app() => MaterialApp(
          theme: gestoPagoTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.6)),
            child: child!,
          ),
          home: LoginPage(
            repository: AuthRepository(const ApiClient(null)),
            registrationRepository: RegistrationRepository(
              const ApiClient(null),
            ),
            sessionMessage: message,
            initialEmail: 'cliente@gmail.com',
            onSignedIn: (_) {},
          ),
        );
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.byType(FieldError), findsNothing);
        expect(find.text('Sesión cerrada'), findsOneWidget);
        expect(
          tester
              .getSize(
                find.descendant(
                  of: find.byType(AlertDialog),
                  matching: find.byWidgetPredicate(
                    (widget) =>
                        widget is Material && widget.type == MaterialType.card,
                  ),
                ),
              )
              .width,
          lessThanOrEqualTo(width - 48),
        );
        await tester.tap(find.text('Entendido'));
        await tester.pumpAndSettle();
        await tester.pumpWidget(app());
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(message), findsNothing);
        expect(
          tester
              .widget<TextFormField>(find.byType(TextFormField).first)
              .controller!
              .text,
          'cliente@gmail.com',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
