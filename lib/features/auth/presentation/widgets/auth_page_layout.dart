import 'package:flutter/foundation.dart';

import 'desktop/auth_desktop_layout.dart';
import '../../../../core/ui/desktop/desktop_widgets.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/ui/app_widgets.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBrandName = false,
    this.alignWithSignIn = false,
    this.appBar,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBrandName;
  final bool alignWithSignIn;
  final PreferredSizeWidget? appBar;

  static const _signInLayoutHeight = 488.0;
  static const _primaryPurple = Color(0xFF8764C1);

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return AuthDesktopLayout(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (appBar != null)
              Align(alignment: Alignment.centerLeft, child: BackButton()),
            DesktopHeading(title, subtitle: subtitle),
            const SizedBox(height: 32),
            child,
          ],
        ),
      );
    }
    final content = SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showBrandName) const BrandMark() else const _BrandMark(),
            const SizedBox(height: 40),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF3F2A67),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: const Color(0xFF756B82)),
            ),
            const SizedBox(height: 32),
            child,
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: appBar,
      extendBodyBehindAppBar: appBar != null,
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _DecorativeBackground(),
          Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: alignWithSignIn
                ? LayoutBuilder(
                    builder: (context, constraints) => SafeArea(
                      minimum: EdgeInsets.only(
                        top: math.max(
                          0.0,
                          (constraints.maxHeight - _signInLayoutHeight) / 2,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: content,
                      ),
                    ),
                  )
                : SafeArea(child: Center(child: content)),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: DesktopIcon(
      Icons.account_balance_wallet_outlined,
      size: 54,
      color: Color(0xFF3F2A67),
    ),
  );
}

class _DecorativeBackground extends StatelessWidget {
  const _DecorativeBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          _circle(
            top: -150,
            right: -90,
            size: 310,
            color: AuthPageLayout._primaryPurple,
          ),
          _circle(
            top: -82,
            right: 105,
            size: 145,
            color: const Color(0xFFA58AD5),
          ),
          _circle(
            bottom: -85,
            left: -75,
            size: 205,
            color: const Color(0xFF7A55B7),
          ),
          _circle(
            bottom: 82,
            left: 76,
            size: 42,
            color: const Color(0xFFC7B7E0),
          ),
        ],
      ),
    );
  }

  Widget _circle({
    double? top,
    double? right,
    double? bottom,
    double? left,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
