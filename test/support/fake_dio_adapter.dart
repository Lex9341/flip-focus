import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class FakeResponse {
  const FakeResponse(this.statusCode, [this.data]);
  final int statusCode;
  final Object? data;
}

typedef FakeHandler = FakeResponse Function(RequestOptions options);

/// A minimal [HttpClientAdapter] so repository tests can exercise real Dio
/// request/response/interceptor plumbing without touching the network.
class FakeDioAdapter implements HttpClientAdapter {
  FakeDioAdapter(this.handler);

  final FakeHandler handler;
  final List<RequestOptions> requests = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = handler(options);
    final bytes = utf8.encode(jsonEncode(response.data));
    return ResponseBody.fromBytes(
      bytes,
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}
