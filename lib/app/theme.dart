import 'package:flutter/material.dart';

const brand = Color(0xFF8764C1);
const ink = Color(0xFF3F2A67);
const action = Color(0xFF624092);
const canvas = Color(0xFFF9F8FC);
const muted = Color(0xFF665B74);
const line = Color(0xFFE1D9EB);
const danger = Color(0xFFB42318);
const dangerSurface = Color(0xFFFFF4F2);
const success = Color(0xFF246A47);

ThemeData gestoPagoTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: brand).copyWith(
    primary: action,
    onPrimary: Colors.white,
    surface: Colors.white,
    error: danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: const BorderSide(color: Color(0xFFD4D0DB)),
  );
  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFF4F3F6),
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w500,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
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
      labelStyle: const TextStyle(color: muted, fontSize: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: const BorderSide(color: line),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory)
          .copyWith(
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return muted.withValues(alpha: .6);
              }
              return states.contains(WidgetState.pressed) ||
                      states.contains(WidgetState.focused) ||
                      states.contains(WidgetState.hovered)
                  ? const Color(0xFF7955AC)
                  : action;
            }),
            textStyle: const WidgetStatePropertyAll(
              TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: line),
      selectedColor: const Color(0xFFEDE4F7),
      labelStyle: const TextStyle(
        color: ink,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: const Color(0xFFEDE4F7),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: states.contains(WidgetState.selected) ? action : muted,
        ),
      ),
    ),
  );
}
