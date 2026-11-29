import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/mobile_flow.dart';

void main() {
  testWidgets(
    'movil conserva autenticacion, imagenes, pagos, historial y cuentas de consulta',
    runMobileFlow,
    skip: kIsWeb,
  );
}
