import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../app/desktop/desktop_theme.dart';
import '../../../../../core/ui/desktop/desktop_widgets.dart';

class AuthDesktopLayout extends StatelessWidget {
  const AuthDesktopLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: desktopCanvas,
    resizeToAvoidBottomInset: false,
    body: LayoutBuilder(
      builder: (context, constraints) {
        final card = ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 550),
          child: DesktopPanel(padding: const EdgeInsets.all(40), child: child),
        );
        if (constraints.maxWidth < 1000) {
          return DesktopBackdrop(
            child: SafeArea(
              minimum: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      const DesktopBrandMark(),
                      const SizedBox(height: 32),
                      card,
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: constraints.maxWidth * .42,
              child: ClipRect(
                child: ColoredBox(
                  color: desktopPlum,
                  child: Stack(
                    children: [
                      Positioned(
                        top: -155,
                        right: -130,
                        child: _circle(380, brand),
                      ),
                      Positioned(
                        bottom: -170,
                        left: -160,
                        child: _circle(380, const Color(0xFFA58AD5)),
                      ),
                      SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(56),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const DesktopBrandMark(light: true),
                                SizedBox(
                                  height: math.max(
                                    60,
                                    constraints.maxHeight * .21,
                                  ),
                                ),
                                const Text(
                                  'Recargas y pagos\nde servicios',
                                  style: TextStyle(
                                    fontSize: 44,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                const Text(
                                  'Accede a tu cuenta de Gesto Pago.',
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: DesktopBackdrop(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Center(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(44),
                      child: card,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
