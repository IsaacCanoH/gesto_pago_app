import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/browser_client.dart';

Future<({int status, String body, int? retryAfter})> sendRequest(
  Uri uri,
  String method,
  Map<String, String> headers,
  String? body,
  Duration timeout,
) async {
  final client = BrowserClient()..withCredentials = true;
  try {
    return await (() async {
      final request = http.Request(method, uri)..followRedirects = false;
      request.headers.addAll(headers);
      if (body != null) request.body = body;
      final response = await client.send(request);
      return (
        status: response.statusCode,
        retryAfter: int.tryParse(response.headers['retry-after'] ?? ''),
        body: utf8.decode(await response.stream.toBytes()),
      );
    })().timeout(timeout);
  } finally {
    client.close();
  }
}
