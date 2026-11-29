import 'package:flutter/material.dart';

import '../../../../../core/ui/desktop/desktop_widgets.dart';
import '../../models/registration_step.dart';

class RegistrationDesktopLayout extends StatelessWidget {
  const RegistrationDesktopLayout({
    super.key,
    required this.step,
    required this.child,
    required this.footer,
    required this.onBack,
    required this.onSignIn,
    required this.busy,
    required this.scroll,
  });
  final RegistrationStep step;
  final Widget child;
  final Widget footer;
  final VoidCallback onBack;
  final VoidCallback onSignIn;
  final bool busy;
  final ScrollController scroll;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1000;
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: DesktopBackdrop(
          topInset: 72,
          child: SafeArea(
            minimum: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  Container(
                    width: 280,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(right: BorderSide(color: line)),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 30, 20, 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const DesktopBrandMark(),
                            const SizedBox(height: 72),
                            for (final item in RegistrationStep.values)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: item == step
                                      ? const Color(0xFFF0EBF5)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Semantics(
                                  selected: item == step,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: item.index <= step.index
                                              ? action
                                              : Colors.white,
                                          border: Border.all(
                                            color: item.index <= step.index
                                                ? action
                                                : line,
                                          ),
                                        ),
                                        child: Center(
                                          child: item.index < step.index
                                              ? const DesktopIcon(
                                                  Icons.check,
                                                  size: 16,
                                                  color: Colors.white,
                                                )
                                              : Text(
                                                  '${item.index + 1}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: item == step
                                                        ? Colors.white
                                                        : muted,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          item == RegistrationStep.review
                                              ? 'Revisión'
                                              : item.title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: item == step ? ink : muted,
                                            fontWeight: item == step
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 72,
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 40 : 20,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(bottom: BorderSide(color: line)),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Crear cuenta',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: busy ? null : onSignIn,
                              child: Text(
                                wide
                                    ? '¿Ya tienes una cuenta? Inicia sesión'
                                    : 'Inicia sesión',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scroll,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: EdgeInsets.all(wide ? 40 : 20),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1100),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Paso ${step.index + 1} de 7',
                                    style: const TextStyle(color: muted),
                                  ),
                                  const SizedBox(height: 14),
                                  DesktopHeading(
                                    step.title,
                                    subtitle: step.subtitle,
                                  ),
                                  const SizedBox(height: 28),
                                  DesktopPanel(child: child),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          wide ? 40 : 20,
                          12,
                          wide ? 40 : 20,
                          24,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1100),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: busy ? null : onBack,
                                    child: Text(
                                      step.index == 0
                                          ? 'Volver al inicio'
                                          : 'Volver',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(child: footer),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
