import 'package:flutter/services.dart';

import '../../../../core/ui/desktop/desktop_icons.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'desktop/product_detail_desktop_view.dart';

import '../../../../app/theme.dart';
import '../../../../core/ui/app_widgets.dart';
import '../../../../core/ui/service_image.dart';
import '../../../purchases/data/purchases_repository.dart';
import '../../../purchases/presentation/pages/purchase_page.dart';
import '../../data/models/product.dart';
import '../view_models/product_detail_view_model.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({
    super.key,
    required this.product,
    required this.submitPurchase,
    required this.loadAccounts,
    required this.consultPurchase,
  });
  final Product product;
  final SubmitPurchase submitPurchase;
  final LoadChargeAccounts loadAccounts;
  final ConsultPurchase consultPurchase;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final form = GlobalKey<FormState>();
  final reference = TextEditingController();
  final amount = TextEditingController();
  late final model = ProductDetailViewModel(widget.product);
  ProductOffer? denomination;
  bool reviewing = false;

  @override
  void dispose() {
    reference.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> review() async {
    if (reviewing || !form.currentState!.validate()) return;
    final draft = model.draft(
      denomination: denomination,
      reference: reference.text,
      amount: amount.text,
    );
    if (draft == null) return;

    FocusScope.of(context).unfocus();
    setState(() => reviewing = true);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PurchasePage(
          draft: draft,
          submitPurchase: widget.submitPurchase,
          loadAccounts: widget.loadAccounts,
          consultPurchase: widget.consultPurchase,
        ),
      ),
    );
    if (mounted) setState(() => reviewing = false);
  }

  Widget _buildForm(Product product, String? legend) => Form(
    key: form,
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (product.fixed) ...[
          DropdownButtonFormField<ProductOffer>(
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Importe de recarga'),
            items: [
              for (final offer in product.offers)
                DropdownMenuItem(
                  value: offer,
                  child: Text(
                    '${offer.name} · \$${offer.price!.toStringAsFixed(2)} MXN',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) => setState(() {
              if (denomination?.requiresPhone != value?.requiresPhone) {
                reference.clear();
              }
              denomination = value;
            }),
            validator: model.validateOffer,
            errorBuilder: (context, error) => FieldError(error),
          ),
          const SizedBox(height: 16),
        ],
        if (legend != null) ...[
          Surface(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DesktopIcon(
                    Icons.info_outline,
                    size: 20,
                    color: action,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(legend, style: const TextStyle(color: muted)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        TextFormField(
          controller: reference,
          textInputAction: product.fixed
              ? TextInputAction.done
              : TextInputAction.next,
          autocorrect: false,
          keyboardType: model.requiresPhone(denomination)
              ? TextInputType.phone
              : TextInputType.text,
          inputFormatters: model.requiresPhone(denomination)
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ]
              : [LengthLimitingTextInputFormatter(100)],
          decoration: InputDecoration(
            labelText: model.requiresPhone(denomination)
                ? 'Teléfono móvil'
                : 'Referencia',
          ),
          errorBuilder: (context, error) => FieldError(error),
          validator: (value) =>
              model.validateReference(value, selected: denomination),
          onFieldSubmitted: product.fixed ? (_) => review() : null,
        ),
        if (!product.fixed) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: amount,
            textInputAction: TextInputAction.done,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Importe a pagar',
              prefixText: '\$ ',
              suffixText: 'MXN',
            ),
            validator: model.validateAmount,
            errorBuilder: (context, error) => FieldError(error),
            onFieldSubmitted: (_) => review(),
          ),
        ],
        const SizedBox(height: 28),
        FilledButton(
          onPressed: reviewing ? null : review,
          child: const Text('Revisar compra'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final legend = model.legendFor(denomination);
    if (kIsWeb) {
      return ProductDetailDesktopView(
        product: product,
        form: _buildForm(product, legend),
        reference: reference,
        amount: amount,
        offer: denomination,
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del producto')),
      body: PageBody(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ServiceImage(
              name: product.service,
              serviceId: product.serviceId,
              size: 64,
            ),
          ),
          const SizedBox(height: 14),
          PageHeading(product.service, subtitle: product.description),
          const SizedBox(height: 26),
          _buildForm(product, legend),
        ],
      ),
    );
  }
}
