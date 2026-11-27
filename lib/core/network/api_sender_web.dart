import 'dart:convert';

import 'package:http/http.dart' as http;

Future<({int status, String body})> sendRequest(
  Uri uri,
  String method,
  Map<String, String> headers,
  String? body,
  Duration timeout,
) async {
  final client = http.Client();
  try {
    return await (() async {
      final request = http.Request(method, uri)..followRedirects = false;
      request.headers.addAll(headers);
      if (body != null) request.body = body;
      final response = await client.send(request);
      return (
        status: response.statusCode,
        body: utf8.decode(await response.stream.toBytes()),
      );
    })().timeout(timeout);
  } finally {
    client.close();
  }
}
