import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;

import '../../../../app/theme.dart';
import '../../../../core/ui/desktop/desktop_icons.dart';
import '../../domain/models/registration_catalog_option.dart';
import '../controllers/registration_catalogs_controller.dart';
import '../controllers/registration_form_controller.dart';
import 'registration_fields.dart';

class RegistrationCatalogSelect extends StatefulWidget {
  const RegistrationCatalogSelect({
    super.key,
    required this.form,
    required this.catalogs,
    required this.field,
    required this.label,
    this.inlineLabel = false,
  });

  final RegistrationFormController form;
  final RegistrationCatalogsController catalogs;
  final RegistrationField field;
  final String label;
  final bool inlineLabel;

  @override
  State<RegistrationCatalogSelect> createState() =>
      _RegistrationCatalogSelectState();
}

class _RegistrationCatalogSelectState extends State<RegistrationCatalogSelect> {
  final _menu = MenuController();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  void _toggle() {
    if (_menu.isOpen) {
      _menu.close();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      _search.clear();
      _menu.open();
    }
  }

  void _select(RegistrationCatalogOption option) {
    _searchFocus.unfocus();
    _menu.close();
    unawaited(widget.catalogs.select(widget.field, option));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogs = widget.catalogs;
    final field = widget.field;
    final loading = catalogs.loading(field);
    final error = catalogs.error(field);
    final enabled = catalogs.enabled(field);
    final options = catalogs.options(field);
    final canOpen = enabled && !loading && error == null && options.isNotEmpty;
    final hint = !enabled
        ? field == RegistrationField.state
              ? 'Selecciona primero el país'
              : 'Selecciona primero el estado'
        : loading
        ? 'Cargando opciones…'
        : 'Selecciona';
    return RegistrationFieldWidth(
      field: field,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final media = MediaQuery.of(context);
          final height = math.min(
            320.0,
            math.max(
              100.0,
              (media.size.height -
                      media.viewInsets.bottom -
                      media.padding.vertical) *
                  .48,
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MenuAnchor(
                controller: _menu,
                onClose: _searchFocus.unfocus,
                childFocusNode: widget.form.focusNode(field),
                consumeOutsideTap: true,
                crossAxisUnconstrained: false,
                useRootOverlay: true,
                alignmentOffset: const Offset(0, 4),
                style: MenuStyle(
                  backgroundColor: const WidgetStatePropertyAll(Colors.white),
                  surfaceTintColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                  side: const WidgetStatePropertyAll(BorderSide(color: line)),
                  elevation: const WidgetStatePropertyAll(0),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: const BorderSide(color: line),
                    ),
                  ),
                ),
                menuChildren: [
                  RegistrationCatalogOptions(
                    label: widget.label,
                    options: options,
                    search: _search,
                    focusNode: _searchFocus,
                    onSelected: _select,
                    width: constraints.maxWidth,
                    maxHeight: height,
                  ),
                ],
                builder: (context, controller, child) => Shortcuts(
                  shortcuts: const {
                    SingleActivator(LogicalKeyboardKey.arrowDown):
                        ActivateIntent(),
                  },
                  child: Actions(
                    actions: {
                      ActivateIntent: CallbackAction<ActivateIntent>(
                        onInvoke: (_) {
                          if (canOpen) _toggle();
                          return null;
                        },
                      ),
                    },
                    child: RegistrationTextField(
                      form: widget.form,
                      field: field,
                      label: widget.label,
                      hint: hint,
                      inlineLabel: widget.inlineLabel,
                      readOnly: true,
                      enabled: enabled,
                      maxLines: 3,
                      errorMessage: error,
                      onTap: canOpen ? _toggle : null,
                      suffix: loading
                          ? const Center(
                              widthFactor: 1,
                              heightFactor: 1,
                              child: SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 32,
                                height: 32,
                              ),
                              tooltip: error != null
                                  ? 'Reintentar ${widget.label}'
                                  : 'Seleccionar ${widget.label}',
                              onPressed: error != null
                                  ? () => catalogs.load(field)
                                  : canOpen
                                  ? _toggle
                                  : null,
                              icon: DesktopIcon(
                                error != null
                                    ? Icons.refresh_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: canOpen || error != null
                                    ? action
                                    : muted,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              if (enabled && !loading && error == null && options.isEmpty)
                RegistrationHelp(switch (field) {
                  RegistrationField.state =>
                    'No hay estados disponibles para este país.',
                  RegistrationField.municipality =>
                    'No hay municipios disponibles para este estado.',
                  _ => 'No hay opciones disponibles en este catálogo.',
                }),
            ],
          );
        },
      ),
    );
  }
}

class RegistrationCatalogOptions extends StatelessWidget {
  const RegistrationCatalogOptions({
    super.key,
    required this.label,
    required this.options,
    required this.search,
    required this.focusNode,
    required this.onSelected,
    required this.width,
    required this.maxHeight,
  });

  final String label;
  final List<RegistrationCatalogOption> options;
  final TextEditingController search;
  final FocusNode focusNode;
  final ValueChanged<RegistrationCatalogOption> onSelected;
  final double width;
  final double maxHeight;

  static const _optionStyle = TextStyle(fontSize: 16, color: ink, height: 1.35);

  double _height(
    BuildContext context,
    List<RegistrationCatalogOption> matches,
  ) {
    var height = 64.0;
    if (matches.isEmpty) return math.min(maxHeight, height + 54);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final style =
        Theme.of(context).textTheme.labelLarge?.merge(_optionStyle) ??
        _optionStyle;
    try {
      for (final option in matches) {
        painter.text = TextSpan(text: option.name, style: style);
        painter.layout(maxWidth: math.max(1, width - 32));
        height += math.max(48, painter.height + 24);
        if (height >= maxHeight) return maxHeight;
      }
      return height;
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: search,
    builder: (context, value, child) {
      final matches = options
          .where((option) => option.matches(value.text))
          .toList();
      return SizedBox(
        width: width,
        height: _height(context, matches),
        child: NotificationListener<UserScrollNotification>(
          onNotification: (notification) {
            if (notification.direction != ScrollDirection.idle) {
              focusNode.unfocus();
            }
            return false;
          },
          child: CustomScrollView(
            primary: false,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 64,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextField(
                      controller: search,
                      focusNode: focusNode,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {
                        if (matches.length == 1) onSelected(matches.single);
                      },
                      decoration: InputDecoration(
                        labelText: 'Buscar ${label.toLowerCase()}',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        prefixIcon: const DesktopIcon(
                          Icons.search_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (matches.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Sin coincidencias',
                      style: TextStyle(color: muted),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final option = matches[index];
                    return MenuItemButton(
                      onPressed: () => onSelected(option),
                      style: MenuItemButton.styleFrom(
                        visualDensity: VisualDensity.standard,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        minimumSize: const Size(0, 48),
                      ),
                      child: SizedBox(
                        width: math.max(0, width - 32),
                        child: Text(option.name, style: _optionStyle),
                      ),
                    );
                  }, childCount: matches.length),
                ),
            ],
          ),
        ),
      );
    },
  );
}
