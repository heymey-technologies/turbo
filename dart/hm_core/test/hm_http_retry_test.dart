import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

HmHttpClient _client(MockClient inner) => HmHttpClient(
  inner: inner,
  tokens: MemoryTokenStore(),
  baseUrl: 'http://api.test',
);

void main() {
  setUp(() => HmHttpClient.retryDelay = Duration.zero);
  tearDown(() => HmHttpClient.retryDelay = const Duration(milliseconds: 600));

  test('a read retries once, quietly, after a dropped connection', () async {
    var calls = 0;
    final c = _client(
      MockClient((r) async {
        calls++;
        if (calls == 1) throw http.ClientException('dropped');
        return http.Response('{}', 200);
      }),
    );
    expect((await c.get(Uri.parse('http://api.test/v1/x'))).statusCode, 200);
    expect(calls, 2);
  });

  test('a read retries once after a 503 and gives up after that', () async {
    var calls = 0;
    final c = _client(
      MockClient((r) async => http.Response('{}', (++calls * 0) + 503)),
    );
    expect((await c.get(Uri.parse('http://api.test/v1/x'))).statusCode, 503);
    expect(calls, 2);
  });

  test('a write is never retried by the client', () async {
    var calls = 0;
    final c = _client(
      MockClient((r) async => http.Response('{}', (++calls * 0) + 503)),
    );
    await c.post(Uri.parse('http://api.test/v1/x'), body: '{}');
    expect(calls, 1);
  });
}
