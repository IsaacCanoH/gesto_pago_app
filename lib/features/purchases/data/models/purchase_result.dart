enum PurchaseStatus {
  successful('Pago exitoso'),
  rejected('Pago rechazado'),
  pending('Pago pendiente');

  const PurchaseStatus(this.label);

  final String label;
}

class PurchaseResult {
  const PurchaseResult({
    required this.upc,
    required this.status,
    this.createdAt,
    this.resolvedAt,
    this.authorization,
    this.accountLastFour,
    this.requiresManualReview = false,
    this.providerMessage,
    this.communicationDetail,
    this.providerCode,
    this.providerTransactionId,
    this.providerHttpStatus,
    this.productLegend,
  });

  factory PurchaseResult.fromJson(Map<String, dynamic> json) {
    final upc = json['upc'];
    final status = switch (json['estatus']) {
      'EXITOSO' => PurchaseStatus.successful,
      'FALLIDO' => PurchaseStatus.rejected,
      'PENDIENTE' => PurchaseStatus.pending,
      _ => throw const FormatException(),
    };
    if (upc is! String || upc.trim().isEmpty) throw const FormatException();
    final authorization = json['numeroAutorizacion'];
    final accountLastFour = json['ultimosDigitos'];
    return PurchaseResult(
      upc: upc,
      status: status,
      createdAt: _readDate(json['fechaCreacion']),
      resolvedAt: _readDate(json['fechaResolucion']),
      authorization: authorization is String && authorization.trim().isNotEmpty
          ? authorization
          : null,
      accountLastFour:
          accountLastFour is String && _accountSuffix.hasMatch(accountLastFour)
          ? accountLastFour
          : null,
      requiresManualReview: json['requiereRevisionManual'] == true,
      productLegend: _readText(json['leyendaProducto']),
      providerMessage: _readText(json['mensajeProveedor']),
      communicationDetail: _readText(json['detalleComunicacion']),
      providerCode: _readText(json['codigoProveedor']),
      providerTransactionId: _readText(json['idTransaccionProveedor']),
      providerHttpStatus: switch (json['codigoHttpProveedor']) {
        final int code when code >= 100 && code <= 599 => code,
        _ => null,
      },
    );
  }

  static final _accountSuffix = RegExp(r'^[0-9]{4}$');

  static String? _readText(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static DateTime? _readDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  final String upc;
  final PurchaseStatus status;
  final DateTime? createdAt;
  final DateTime? resolvedAt;
  final String? authorization;
  final String? accountLastFour;
  final bool requiresManualReview;
  final String? productLegend;
  final String? providerMessage;
  final String? communicationDetail;
  final String? providerCode;
  final String? providerTransactionId;
  final int? providerHttpStatus;

  bool get hasIssue => status == PurchaseStatus.rejected;
}
