import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gesto_pago_app/core/network/api_client.dart';
import 'package:gesto_pago_app/features/registration/data/registration_catalog_repository.dart';
import 'package:gesto_pago_app/features/registration/domain/models/registration_field.dart';

import 'support/registration_catalog_fixtures.dart';

void main() {
  test('consulta los cinco endpoints públicos sin token y respeta el prefijo de la API', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final responses = RegistrationCatalogFixtureClient().responses;
    final paths = <String>[];
    server.listen((request) async {
      expect(request.method, 'GET');
      expect(request.headers.value(HttpHeaders.authorizationHeader), isNull);
      expect(request.uri.path, startsWith('/api/catalogos/'));
      final path = request.uri.path.substring('/api/'.length);
      paths.add(path);
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({'codigo': 0, 'datos': responses[path]}),
      );
      await request.response.close();
    });
    final repository = RegistrationCatalogRepository(
      ApiClient(Uri.parse('http://127.0.0.1:${server.port}/api/')),
    );
    await repository.load(RegistrationField.country);
    await repository.load(RegistrationField.nationality);
    await repository.load(RegistrationField.occupation);
    await repository.load(RegistrationField.state, parentId: 'MX');
    await repository.load(RegistrationField.municipality, parentId: 'MX-09');
    await repository.load(RegistrationField.occupation);
    expect(paths, hasLength(5));
  });
}
