import 'package:flutter/material.dart';

import '../theme.dart';

const desktopCanvas = Color(0xFFF4F3F6);
const desktopPlum = Color(0xFF352245);
const desktopLinkHover = Color(0xFF8050B5);

ThemeData desktopTheme() {
  final base = gestoPagoTheme();
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(4),
    borderSide: const BorderSide(color: Color(0xFFD4D0DB)),
  );
  final text = base.textTheme.apply(
    fontFamily: 'Arial',
    bodyColor: const Color(0xFF302638),
    displayColor: const Color(0xFF302638),
  );
  return base.copyWith(
    scaffoldBackgroundColor: desktopCanvas,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: text,
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: action, width: 1.5),
      ),
      errorBorder: border.copyWith(borderSide: const BorderSide(color: danger)),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: danger, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      errorMaxLines: 4,
      labelStyle: const TextStyle(fontSize: 15, color: muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: const TextStyle(
          fontFamily: 'Arial',
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: const TextStyle(
          fontFamily: 'Arial',
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style:
          TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            splashFactory: NoSplash.splashFactory,
          ).copyWith(
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return muted.withValues(alpha: .6);
              }
              if (states.contains(WidgetState.pressed)) return desktopPlum;
              if (states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)) {
                return desktopLinkHover;
              }
              return action;
            }),
            textStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontFamily: 'Arial',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                decoration: states.contains(WidgetState.focused)
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationThickness: 1.5,
              ),
            ),
            animationDuration: const Duration(milliseconds: 120),
          ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: action,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );
}
