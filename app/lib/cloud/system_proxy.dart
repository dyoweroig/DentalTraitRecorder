import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef WindowsProxy = ({String? proxy, String? bypass});

/// Makes every connection follow the proxy set in Windows, as browsers do. Dart only looks at environment
/// variables, so behind a university proxy or a VPN the app would otherwise go out on its own and fail.
/// The setting is read again for each connection: turning a VPN on or off needs no restart.
/// Automatic configuration scripts (PAC) are not supported; those connections go direct.
class SystemProxyOverrides extends HttpOverrides {
  SystemProxyOverrides({this.read = readWindowsProxy, this.environment});

  final WindowsProxy Function() read;

  /// Environment variables to look at first (default: the process's own).
  final Map<String, String>? environment;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)..findProxy = (uri) {
        final fromEnvironment = HttpClient.findProxyFromEnvironment(uri, environment: environment);
        if (fromEnvironment != 'DIRECT') return fromEnvironment;
        final p = read();
        return proxyRule(uri, proxy: p.proxy, bypass: p.bypass);
      };
}

/// The rule for [uri] as [HttpClient.findProxy] wants it. [proxy] and [bypass] use the Windows format:
/// `host:port` or `http=host:port;https=host:port`, and `localhost;127.*;<local>`.
String proxyRule(Uri uri, {String? proxy, String? bypass}) {
  final list = (proxy ?? '').split(RegExp(r'[;\s]+')).where((p) => p.isNotEmpty);
  if (list.isEmpty) return 'DIRECT';

  final host = uri.host.toLowerCase();
  for (final rule in (bypass ?? '').toLowerCase().split(RegExp(r'[;\s]+')).where((b) => b.isNotEmpty)) {
    if (rule == '<local>') {
      if (!host.contains('.')) return 'DIRECT';
    } else if (RegExp('^${rule.split('*').map(RegExp.escape).join('.*')}\$').hasMatch(host)) {
      return 'DIRECT';
    }
  }

  final scheme = switch (uri.scheme) { 'wss' => 'https', 'ws' => 'http', final s => s };
  String? address;
  for (final entry in list) {
    final i = entry.indexOf('=');
    if (i < 0) {
      address ??= entry;
    } else if (entry.substring(0, i).toLowerCase() == scheme) {
      address = entry.substring(i + 1);
    }
  }
  if (address == null) return 'DIRECT';
  address = address.replaceFirst(RegExp(r'^\w+://'), '').replaceAll('/', '');
  return 'PROXY $address; DIRECT';
}

final class _IeProxyConfig extends Struct {
  @Int32()
  external int autoDetect;
  external Pointer<Utf16> autoConfigUrl;
  external Pointer<Utf16> proxy;
  external Pointer<Utf16> bypass;
}

typedef _GetConfigC = Int32 Function(Pointer<_IeProxyConfig>);
typedef _GetConfig = int Function(Pointer<_IeProxyConfig>);
typedef _GlobalFreeC = Pointer<Void> Function(Pointer<Void>);
typedef _GlobalFree = Pointer<Void> Function(Pointer<Void>);

final _getConfig = DynamicLibrary.open('winhttp.dll')
    .lookupFunction<_GetConfigC, _GetConfig>('WinHttpGetIEProxyConfigForCurrentUser');
final _globalFree = DynamicLibrary.open('kernel32.dll').lookupFunction<_GlobalFreeC, _GlobalFree>('GlobalFree');

/// The proxy chosen in Windows Settings (null when off).
WindowsProxy readWindowsProxy() {
  final c = calloc<_IeProxyConfig>();
  String? take(Pointer<Utf16> p) {
    if (p == nullptr) return null;
    final s = p.toDartString();
    _globalFree(p.cast());
    return s;
  }

  try {
    if (_getConfig(c) == 0) return (proxy: null, bypass: null);
    take(c.ref.autoConfigUrl);
    return (proxy: take(c.ref.proxy), bypass: take(c.ref.bypass));
  } finally {
    calloc.free(c);
  }
}
