import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/services/channel/channel_client.dart';

void main() {
  const String token =
      'eyJhbGciOiJSUzI1NiIsImtpZCI6ImsxIn0.'
      'eyJzdWIiOiJwLTEiLCJyb2xlIjoiY291cmllciJ9.'
      'c2lnbmF0dXJlLW9mLXRoZS10b2tlbg';
  const DriverSession session = DriverSession(
    courierPrincipalId: CourierPrincipalId(
      '77777777-7777-4777-8777-777777777777',
    ),
    token: token,
    refreshToken: 'refresh',
  );
  final RegExp bearerHeader = new RegExp(r'^Bearer [^\s]+$');

  final List<WebSocket> accepted = <WebSocket>[];
  HttpServer? server;
  ChannelClient? client;

  tearDown(() async {
    await client?.dispose();

    for (final WebSocket socket in accepted) {
      await socket.close();
    }

    accepted.clear();
    await server?.close(force: true);
    server = null;
    client = null;
  });

  Future<HttpServer> serve(
    Future<void> Function(HttpRequest request) handle,
  ) async {
    final HttpServer bound = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );

    bound.listen((HttpRequest request) => unawaited(handle(request)));
    server = bound;

    return bound;
  }

  Future<void> answer(HttpRequest request, int status) async {
    request.response
      ..statusCode = status
      ..contentLength = 0;
    await request.response.close();
  }

  String wsBase(HttpServer bound) => 'ws://127.0.0.1:${bound.port}';

  for (final int status in <int>[
    HttpStatus.forbidden,
    HttpStatus.unauthorized,
  ]) {
    test(
      'a $status at the upgrade is a refusal, not a reason to retry',
      () async {
        int upgrades = 0;
        final HttpServer bound = await serve((HttpRequest request) {
          upgrades++;

          return answer(request, status);
        });
        final ChannelClient sut = client = new ChannelClient();
        final Future<void> refused = sut.refused.first;

        await sut.connect(session, wsBase: wsBase(bound));
        await refused.timeout(const Duration(seconds: 5));

        expect(sut.status, ConnectionStatus.disconnected);
        expect(upgrades, 1);
      },
    );
  }

  test('a 503 at the upgrade is an outage: retried, never a refusal', () async {
    final HttpServer bound = await serve(
      (HttpRequest request) => answer(request, HttpStatus.serviceUnavailable),
    );
    final ChannelClient sut = client = new ChannelClient();
    bool refused = false;
    sut.refused.listen((_) => refused = true);

    await sut.connect(session, wsBase: wsBase(bound));

    expect(sut.status, ConnectionStatus.reconnecting);
    expect(refused, isFalse);
  });

  test('an address nothing listens on is retried, never a refusal', () async {
    final HttpServer bound = await serve(
      (HttpRequest request) => answer(request, HttpStatus.ok),
    );
    final int port = bound.port;
    await bound.close(force: true);
    server = null;
    final ChannelClient sut = client = new ChannelClient();
    bool refused = false;
    sut.refused.listen((_) => refused = true);

    await sut.connect(session, wsBase: 'ws://127.0.0.1:$port');

    expect(sut.status, ConnectionStatus.reconnecting);
    expect(refused, isFalse);
  });

  test(
    'the socket connects to /ws/v1/events with the bearer token in Authorization header, never in the URL',
    () async {
      Uri? requested;
      String? authHeader;
      final HttpServer bound = await serve((HttpRequest request) async {
        requested = request.uri;
        authHeader = request.headers.value(HttpHeaders.authorizationHeader);

        final WebSocket socket = await WebSocketTransformer.upgrade(request);

        accepted.add(socket);
        socket.add(
          jsonEncode(<String, dynamic>{
            'event': 'matching.job.snapshot',
            'eventId': '019a0000-0000-7000-8000-000000000001',
            'schemaVersion': 1,
            'orderId': null,
            'sequence': null,
            'occurredAt': '2026-11-16T00:00:00Z',
            'data': <String, dynamic>{
              'dutyStatus': 'offline',
              'activeOrder': null,
            },
          }),
        );
      });
      final ChannelClient sut = client = new ChannelClient();

      await sut.connect(session, wsBase: wsBase(bound));

      expect(sut.status, ConnectionStatus.connected);
      expect(sut.joinStatus, 'offline');
      expect(requested!.path, '/ws/v1/events');
      expect(requested!.queryParameters, isEmpty);
      expect(authHeader, matches(bearerHeader));
      expect(authHeader, 'Bearer $token');
    },
  );
}
