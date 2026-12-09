import 'package:flutter_test/flutter_test.dart';
import 'package:mrj/core/env.dart';

void main() {
  test('server addresses typed on the phone are cleaned up', () {
    expect(Env.normalizeServer('abc-def.trycloudflare.com'), 'https://abc-def.trycloudflare.com');
    expect(Env.normalizeServer('  https://abc.trycloudflare.com/  '), 'https://abc.trycloudflare.com');
    expect(Env.normalizeServer('https://api.example.com/api/v1/'), 'https://api.example.com');
    expect(Env.normalizeServer('http://10.0.2.2:8080'), 'http://10.0.2.2:8080');
  });

  test('anything that is not an http(s) server address is refused', () {
    expect(Env.normalizeServer(''), isNull);
    expect(Env.normalizeServer('ftp://files.example.com'), isNull);
    expect(Env.normalizeServer('https://'), isNull);
    expect(Env.normalizeServer('https://x.com/?a=1'), isNull);
  });
}
