import 'package:dental_trait_recorder/cloud/cloud_connection.dart';
import 'package:dental_trait_recorder/state/cloud_providers.dart';
import 'package:dental_trait_recorder/ui/connect_screen.dart';
import 'package:dental_trait_recorder/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeStarter implements CloudStarter {
  final started = <CloudConnection>[];

  @override
  Future<SupabaseClient> start(CloudConnection c) async {
    started.add(c);
    return SupabaseClient(c.url, c.anonKey, authOptions: const AuthClientOptions(autoRefreshToken: false));
  }

  @override
  Future<void> stop() async {}
}

void main() {
  const conn = CloudConnection(url: 'https://abc.supabase.co', anonKey: 'sb_publishable_xyz');
  late FakeStarter starter;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({'tips_on': false});
    starter = FakeStarter();
  });

  Future<void> pump(WidgetTester tester) async {
    container = ProviderContainer(overrides: [
      cloudStarterProvider.overrideWithValue(starter),
      serverCheckProvider.overrideWithValue((_) async => const ServerCheck(ServerState.ready, 1)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const ConnectScreen()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('a valid code connects and is remembered', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('connection-code')), encodeConnectionCode(conn));
    await tester.tap(find.byKey(const Key('connect')));
    await tester.pumpAndSettle();
    expect(starter.started.single.url, conn.url);
    expect(container.read(runtimeCloudProvider)?.connection.host, 'abc.supabase.co');
    expect((await CloudConnectionStore().load())?.anonKey, conn.anonKey);
    expect(find.text('Connected to abc.supabase.co'), findsOneWidget);
    expect(find.text('Copy connection code'), findsOneWidget);
  });

  testWidgets('a Bone Data Manager code is refused', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('connection-code')),
        encodeConnectionCode(conn).replaceFirst('DTR1.', 'BDM1.'));
    await tester.tap(find.byKey(const Key('connect')));
    await tester.pumpAndSettle();
    expect(find.text('This is not a Dental Trait Recorder connection code'), findsOneWidget);
    expect(starter.started, isEmpty);
  });

  testWidgets('a secret key is never accepted', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('server-url')), 'https://abc.supabase.co');
    await tester.enterText(find.byKey(const Key('server-key')), 'sb_secret_123');
    await tester.ensureVisible(find.byKey(const Key('connect-server')));
    await tester.tap(find.byKey(const Key('connect-server')));
    await tester.pumpAndSettle();
    expect(find.text('That is the secret key. Never share it: use the Publishable key.'), findsOneWidget);
    expect(starter.started, isEmpty);
    expect(await CloudConnectionStore().load(), isNull);
  });

  testWidgets('setting up a server: test, connect, then the code to share', (tester) async {
    await pump(tester);
    expect(find.textContaining('press Add user and create an account for each person'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('server-url')), 'https://abc.supabase.co/rest/v1/');
    await tester.enterText(find.byKey(const Key('server-key')), 'sb_publishable_xyz');
    await tester.ensureVisible(find.text('Test connection'));
    await tester.tap(find.text('Test connection'));
    await tester.pumpAndSettle();
    expect(find.text('Connected. The server is set up and ready.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('connect-server')));
    await tester.tap(find.byKey(const Key('connect-server')));
    await tester.pumpAndSettle();
    expect(starter.started.single.url, 'https://abc.supabase.co');
    expect(find.textContaining('DTR1.'), findsOneWidget);
  });
}
