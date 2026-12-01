import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/ui/desktop/desktop_icons.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../controllers/registration_form_controller.dart';

class RegistrationTextField extends StatelessWidget {
  const RegistrationTextField({
    super.key,
    required this.form,
    required this.field,
    required this.label,
    this.hint,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
    this.icon,
    this.suffix,
    this.prefixText,
    this.suffixText,
    this.readOnly = false,
    this.onTap,
    this.autofillHints,
    this.inlineLabel = false,
    this.obscureText = false,
    this.inputFormatters,
    this.enabled = true,
    this.maxLines = 1,
    this.errorMessage,
    this.successMessage,
  });

  final RegistrationFormController form;
  final RegistrationField field;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;
  final IconData? icon;
  final Widget? suffix;
  final String? prefixText;
  final String? suffixText;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final String? errorMessage;
  final String? successMessage;
  final VoidCallback? onTap;
  final Iterable<String>? autofillHints;
  final bool inlineLabel;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final error = errorMessage ?? form.error(field);
    final validated = error == null && successMessage != null;
    final validBorder =
        (Theme.of(context).inputDecorationTheme.enabledBorder ??
                OutlineInputBorder(borderRadius: BorderRadius.circular(6)))
            .copyWith(borderSide: const BorderSide(color: success));
    final trailing = form.checking(field)
        ? Semantics(
            label: 'Verificando disponibilidad',
            child: const Center(
              widthFactor: 1,
              heightFactor: 1,
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        : suffix;
    final input = TextField(
      controller: form[field],
      focusNode: form.focusNode(field),
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.next,
      textAlignVertical: TextAlignVertical.center,
      readOnly: readOnly,
      enabled: enabled,
      minLines: 1,
      maxLines: maxLines,
      obscureText: obscureText,
      onTap: onTap,
      autofillHints: autofillHints,
      inputFormatters: [...?inputFormatters, form.inputFormatter(field)],
      autocorrect: !field.secret && capitalization == TextCapitalization.words,
      enableSuggestions: !field.secret,
      style: const TextStyle(fontSize: 16, color: ink),
      decoration: InputDecoration(
        labelText: inlineLabel ? null : label,
        hintText: hint,
        error: !inlineLabel && error != null ? FieldError(error) : null,
        helper: !inlineLabel && validated
            ? FieldSuccess(successMessage!)
            : null,
        labelStyle: validated ? const TextStyle(color: success) : null,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: icon == null
            ? null
            : DesktopIcon(icon, color: validated ? success : action, size: 22),
        suffixIcon: inlineLabel ? null : trailing,
        prefixText: prefixText,
        suffixText: suffixText,
        filled: !inlineLabel,
        isDense: inlineLabel,
        border: inlineLabel ? InputBorder.none : null,
        enabledBorder: inlineLabel
            ? InputBorder.none
            : validated
            ? validBorder
            : null,
        focusedBorder: inlineLabel
            ? InputBorder.none
            : validated
            ? validBorder.copyWith(
                borderSide: const BorderSide(color: success, width: 1.5),
              )
            : null,
        disabledBorder: inlineLabel ? InputBorder.none : null,
        errorBorder: inlineLabel ? InputBorder.none : null,
        focusedErrorBorder: inlineLabel ? InputBorder.none : null,
        contentPadding: inlineLabel
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
        hintStyle: const TextStyle(color: muted, fontWeight: FontWeight.w400),
      ),
    );
    return RegistrationFieldWidth(
      field: field,
      child: KeyedSubtree(
        key: form.key(field),
        child: inlineLabel
            ? _InlineField(
                label: label,
                error: error,
                child: trailing == null
                    ? input
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: input),
                          const SizedBox(width: 8),
                          SizedBox.square(dimension: 32, child: trailing),
                        ],
                      ),
              )
            : input,
      ),
    );
  }
}

class RegistrationSelect extends StatelessWidget {
  const RegistrationSelect({
    super.key,
    required this.form,
    required this.field,
    required this.label,
    required this.options,
    this.inlineLabel = false,
  });

  final RegistrationFormController form;
  final RegistrationField field;
  final String label;
  final List<String> options;
  final bool inlineLabel;

  @override
  Widget build(BuildContext context) {
    final error = form.error(field);
    final input = ValueListenableBuilder(
      valueListenable: form[field],
      builder: (context, value, child) => DropdownButtonFormField<String>(
        key: ValueKey(value.text),
        initialValue: options.contains(value.text) ? value.text : null,
        focusNode: form.focusNode(field),
        isExpanded: true,
        hint: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text('Selecciona', style: TextStyle(color: muted)),
        ),
        icon: const DesktopIcon(
          Icons.keyboard_arrow_down_rounded,
          color: action,
        ),
        decoration: InputDecoration(
          labelText: inlineLabel ? null : label,
          error: !inlineLabel && error != null ? FieldError(error) : null,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          filled: !inlineLabel,
          isDense: inlineLabel,
          border: inlineLabel ? InputBorder.none : null,
          enabledBorder: inlineLabel ? InputBorder.none : null,
          focusedBorder: inlineLabel ? InputBorder.none : null,
          disabledBorder: inlineLabel ? InputBorder.none : null,
          errorBorder: inlineLabel ? InputBorder.none : null,
          focusedErrorBorder: inlineLabel ? InputBorder.none : null,
          contentPadding: inlineLabel
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 19),
        ),
        items: options
            .map(
              (option) => DropdownMenuItem(value: option, child: Text(option)),
            )
            .toList(),
        onChanged: (selection) {
          if (selection != null) form[field].text = selection;
        },
      ),
    );
    return RegistrationFieldWidth(
      field: field,
      child: KeyedSubtree(
        key: form.key(field),
        child: inlineLabel
            ? _InlineField(label: label, error: error, child: input)
            : input,
      ),
    );
  }
}

class _InlineField extends StatefulWidget {
  const _InlineField({required this.label, required this.child, this.error});

  final String label;
  final Widget child;
  final String? error;

  @override
  State<_InlineField> createState() => _InlineFieldState();
}

class _InlineFieldState extends State<_InlineField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    child: Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: InputDecorator(
        isFocused: _focused,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.fromLTRB(14, 9, 14, 11),
          error: widget.error == null ? null : FieldError(widget.error!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 13,
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 5),
            widget.child,
          ],
        ),
      ),
    ),
  );
}

class RegistrationFieldPair extends StatelessWidget {
  const RegistrationFieldPair({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
    this.maxWidth = double.infinity,
  });

  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth * MediaQuery.textScalerOf(context).scale(16) / 16,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 330 ||
              MediaQuery.textScalerOf(context).scale(16) > 20) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [first, const SizedBox(height: 20), second],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: firstFlex, child: first),
              const SizedBox(width: 12),
              Expanded(flex: secondFlex, child: second),
            ],
          );
        },
      ),
    ),
  );
}

class RegistrationFieldList extends StatelessWidget {
  const RegistrationFieldList({
    super.key,
    required this.children,
    this.desktopGroups,
  });
  final List<Widget> children;
  final List<List<int>>? desktopGroups;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final groups = desktopGroups;
      if (kIsWeb &&
          constraints.maxWidth >= 650 &&
          MediaQuery.textScalerOf(context).scale(16) <= 22 &&
          groups != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < groups.length; i++) ...[
              if (i > 0) const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < groups[i].length; j++) ...[
                    if (j > 0) const SizedBox(width: 28),
                    Expanded(child: children[groups[i][j]]),
                  ],
                ],
              ),
            ],
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const SizedBox(height: 22),
            children[index],
          ],
        ],
      );
    },
  );
}

class RegistrationHelp extends StatelessWidget {
  const RegistrationHelp(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      text,
      style: const TextStyle(color: muted, fontSize: 14, height: 1.4),
    ),
  );
}

class RegistrationFieldWidth extends StatelessWidget {
  const RegistrationFieldWidth({
    super.key,
    required this.field,
    required this.child,
  });

  final RegistrationField field;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = switch (field) {
      RegistrationField.exteriorNumber => 160.0,
      RegistrationField.interiorNumber => 220.0,
      _ => double.infinity,
    };
    if (!width.isFinite) return child;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: width * MediaQuery.textScalerOf(context).scale(16) / 16,
        ),
        child: child,
      ),
    );
  }
}
