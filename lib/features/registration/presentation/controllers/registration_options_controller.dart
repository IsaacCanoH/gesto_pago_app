import 'package:flutter/foundation.dart';

import '../../domain/models/registration_catalog_option.dart';
import '../../domain/models/registration_field.dart';

abstract interface class RegistrationOptionsController implements Listenable {
  List<RegistrationCatalogOption> options(RegistrationField field);
  bool loading(RegistrationField field);
  String? error(RegistrationField field);
  bool enabled(RegistrationField field);
  Future<void> select(
    RegistrationField field,
    RegistrationCatalogOption option,
  );
  Future<void> load(RegistrationField field);
}
