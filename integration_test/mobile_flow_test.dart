import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/mobile_flow.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('recorrido completo en Android con datos ficticios', (
    tester,
  ) async {
    var surfaceReady = false;
    try {
      await runMobileFlow(
        tester,
        capture: (name) async {
          if (!surfaceReady) {
            await binding.convertFlutterSurfaceToImage();
            surfaceReady = true;
          }
          await tester.pumpAndSettle();
          await binding.takeScreenshot(name);
        },
      );
    } catch (_) {
      await binding.takeScreenshot('mobile-test-failure');
      rethrow;
    }
  });
}
