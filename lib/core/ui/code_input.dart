import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.controller,
    required this.label,
    this.secret = false,
    this.focusNode,
    this.hasError = false,
    this.enabled = true,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
  });
  final TextEditingController controller;
  final String label;
  final bool secret;
  final FocusNode? focusNode;
  final bool hasError;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _focus = FocusNode();

  FocusNode get _effectiveFocus => widget.focusNode ?? _focus;

  void _focusInput() {
    _effectiveFocus.requestFocus();
    widget.controller.selection = TextSelection.collapsed(
      offset: widget.controller.text.length,
    );
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? _focusInput : null,
        child: SizedBox(
          height: 58,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                child: ValueListenableBuilder(
                  valueListenable: widget.controller,
                  builder: (context, value, child) => Row(
                    children: List.generate(
                      6,
                      (index) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: index == 5 ? 0 : 6),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                kIsWeb ? 4 : 6,
                              ),
                              border: Border.all(
                                color: widget.hasError
                                    ? danger
                                    : index == value.text.length
                                    ? action
                                    : line,
                              ),
                            ),
                            child: Center(
                              child: index >= value.text.length
                                  ? null
                                  : widget.secret
                                  ? const Icon(
                                      Icons.circle,
                                      size: 9,
                                      color: ink,
                                    )
                                  : Text(
                                      value.text[index],
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: 1,
                height: 58,
                child: ClipRect(
                  child: Opacity(
                    opacity: 0,
                    alwaysIncludeSemantics: true,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _effectiveFocus,
                      enabled: widget.enabled,
                      obscureText: widget.secret,
                      autofillHints: widget.autofillHints,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                      keyboardType: TextInputType.number,
                      autocorrect: false,
                      enableSuggestions: false,
                      showCursor: false,
                      inputFormatters:
                          widget.inputFormatters ??
                          [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                      decoration: const InputDecoration(
                        filled: false,
                        fillColor: Colors.transparent,
                        isCollapsed: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
