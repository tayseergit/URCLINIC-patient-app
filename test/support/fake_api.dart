import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One canned answer of [FakeApi].
class FakeReply {
  const FakeReply(this.body, {this.status = 200});

  final Object? body;
  final int status;
}

/// A Dio adapter that answers from a table keyed `METHOD /path` and records
/// every request. An unknown route answers 404.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.routes);

  final Map<String, FakeReply> routes;
  final calls = <RequestOptions>[];

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.test/v1'))
        ..httpClientAdapter = this;

  /// Requests sent to `METHOD /path`.
  Iterable<RequestOptions> to(String key) =>
      calls.where((c) => '${c.method} ${c.path}' == key);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final reply = routes['${options.method} ${options.path}'];
    if (reply == null) return ResponseBody.fromString('{}', 404);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
