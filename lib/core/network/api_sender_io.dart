import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<({int status, String body, int? retryAfter})> sendRequest(
  Uri uri,
  String method,
  Map<String, String> headers,
  String? body,
  Duration timeout,
) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    return await (() async {
      final request = await client.openUrl(method, uri);
      request.followRedirects = false;

      headers.forEach(request.headers.set);
      if (body != null) request.add(utf8.encode(body));
      final response = await request.close();
      return (
        status: response.statusCode,
        retryAfter: int.tryParse(response.headers.value('retry-after') ?? ''),
        body: await response.transform(utf8.decoder).join(),
      );
    })().timeout(timeout);
  } on IOException catch (error) {
    throw http.ClientException(error.toString(), uri);
  } finally {
    client.close(force: true);
  }
}
