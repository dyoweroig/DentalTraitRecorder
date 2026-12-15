import 'dart:io';

import 'package:dental_trait_recorder/cloud/system_proxy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final server = Uri.parse('https://abc.supabase.co/rest/v1/');
  String rule(String? proxy, [String? bypass, Uri? uri]) => proxyRule(uri ?? server, proxy: proxy, bypass: bypass);

  test('no proxy set: straight to the internet', () {
    expect(rule(null), 'DIRECT');
    expect(rule(''), 'DIRECT');
  });

  test('one proxy for everything, with a direct try if it is gone', () {
    expect(rule('127.0.0.1:50853'), 'PROXY 127.0.0.1:50853; DIRECT');
    expect(rule('http://proxy.uni.edu:8080'), 'PROXY proxy.uni.edu:8080; DIRECT');
  });

  test('one proxy per protocol', () {
    const list = 'http=a.uni.edu:80;https=b.uni.edu:443;socks=c.uni.edu:1080';
    expect(rule(list), 'PROXY b.uni.edu:443; DIRECT');
    expect(rule(list, null, Uri.parse('http://x.org')), 'PROXY a.uni.edu:80; DIRECT');
    // wss is https underneath (instant updates use it).
    expect(rule(list, null, Uri.parse('wss://abc.supabase.co')), 'PROXY b.uni.edu:443; DIRECT');
    expect(rule('socks=c.uni.edu:1080'), 'DIRECT');
  });

  test('addresses on the bypass list go direct', () {
    const bypass = 'localhost;127.*;*.uni.edu;<local>';
    expect(rule('p:1', bypass, Uri.parse('http://127.0.0.1:54321')), 'DIRECT');
    expect(rule('p:1', bypass, Uri.parse('https://db.uni.edu')), 'DIRECT');
    expect(rule('p:1', bypass, Uri.parse('http://labserver')), 'DIRECT');
    expect(rule('p:1', bypass), 'PROXY p:1; DIRECT');
  });

  test('a request really goes through the proxy', () async {
    final seen = <String>[];
    final proxy = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    proxy.listen((r) {
      seen.add(r.uri.toString());
      r.response
        ..write('via proxy')
        ..close();
    });
    final client = HttpOverrides.runWithHttpOverrides(
        HttpClient.new, SystemProxyOverrides(environment: {}, read: () => (proxy: '127.0.0.1:${proxy.port}', bypass: null)));
    final answer = await (await client.getUrl(Uri.parse('http://example.invalid/hello'))).close();
    expect(await answer.transform(const SystemEncoding().decoder).join(), 'via proxy');
    expect(seen, ['http://example.invalid/hello']);
    client.close();
    await proxy.close();
  });

  test('reads this computer\'s setting without failing', () {
    expect(readWindowsProxy, returnsNormally);
  }, skip: !Platform.isWindows);
}
