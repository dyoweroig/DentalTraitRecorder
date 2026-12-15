import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cloud/auth_service.dart';
import '../cloud/cloud_api.dart';
import '../cloud/cloud_connection.dart';
import '../cloud/supabase_cloud_api.dart';
import '../cloud/sync_engine.dart';
import '../platform.dart';
import 'providers.dart';

/// Starts and stops the Supabase client for a team's server (replaceable in tests).
abstract class CloudStarter {
  Future<SupabaseClient> start(CloudConnection c);
  Future<void> stop();
}

class SupabaseStarter implements CloudStarter {
  @override
  Future<SupabaseClient> start(CloudConnection c) async {
    // initialize() silently returns the previous client if one is still up.
    if (Supabase.instance.isInitialized) await Supabase.instance.dispose();
    final s = await Supabase.initialize(
      url: c.url,
      publishableKey: c.anonKey,
      // One saved session per host, so a session is never sent to another server.
      authOptions: FlutterAuthClientOptions(
        localStorage: SharedPreferencesLocalStorage(persistSessionKey: 'dtr-${Uri.parse(c.url).host}-auth-token'),
      ),
    );
    return s.client;
  }

  @override
  Future<void> stop() async {
    if (Supabase.instance.isInitialized) await Supabase.instance.dispose();
  }
}

final cloudStarterProvider = Provider<CloudStarter>((ref) => SupabaseStarter());

class RuntimeCloud {
  const RuntimeCloud(this.connection, this.client);
  final CloudConnection connection;
  final SupabaseClient? client;
}

/// The team server this device is connected to, or null.
class RuntimeCloudNotifier extends Notifier<RuntimeCloud?> {
  RuntimeCloudNotifier([this._initial]);
  final RuntimeCloud? _initial;

  @override
  RuntimeCloud? build() => _initial;

  Future<void> connect(CloudConnection c) async {
    final problem = validateConnection(c.url, c.anonKey);
    if (problem != null) throw ArgumentError(problem);
    await _stop();
    final client = await ref.read(cloudStarterProvider).start(c);
    await CloudConnectionStore().save(c);
    state = RuntimeCloud(c, client);
  }

  /// Back to local only: signs this device out and forgets the server, even if stopping the client fails.
  Future<void> disconnect() async {
    if (state == null) return;
    try {
      try {
        await state?.client?.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        // Offline or already signed out: nothing to undo.
      }
      try {
        await _stop();
      } catch (_) {
        // A client that won't stop cleanly must not keep this device connected.
      }
    } finally {
      state = null;
      await CloudConnectionStore().clear();
    }
  }

  Future<void> _stop() async {
    if (state == null) return;
    state = null;
    await ref.read(cloudStarterProvider).stop();
  }
}

final runtimeCloudProvider = NotifierProvider<RuntimeCloudNotifier, RuntimeCloud?>(RuntimeCloudNotifier.new);

/// URL of the team server this device uses, or null.
final activeServerUrlProvider = Provider<String?>((ref) => ref.watch(runtimeCloudProvider)?.connection.url);

/// Set in main when the saved team server could not be restored at start-up.
final cloudRestoreProblemProvider = Provider<String?>((ref) => null);

/// "Test connection" (replaceable in tests).
final serverCheckProvider = Provider<Future<ServerCheck> Function(CloudConnection)>((ref) => checkServer);

/// Sign-in for the team server, or null without one.
final authServiceProvider = Provider<AuthService?>((ref) {
  final client = ref.watch(runtimeCloudProvider)?.client;
  return client == null ? null : SupabaseAuthService(client);
});

/// Team server calls, or null without a server.
final cloudApiProvider = Provider<CloudApi?>((ref) {
  final client = ref.watch(runtimeCloudProvider)?.client;
  return client == null ? null : SupabaseCloudApi(client);
});

/// The signed-in email, or null when signed out or without a server.
final signedInEmailProvider = StreamProvider<String?>((ref) async* {
  final auth = ref.watch(authServiceProvider);
  if (auth == null) {
    yield null;
    return;
  }
  yield auth.email;
  yield* auth.emailChanges;
});

/// Team projects the signed-in user belongs to (empty when signed out).
final teamProjectsProvider = FutureProvider<List<CloudProject>>((ref) async {
  final email = await ref.watch(signedInEmailProvider.future);
  final api = ref.watch(cloudApiProvider);
  if (email == null || api == null) return const [];
  return api.listProjects();
});

/// Why the open team copy must stay read-only, or null. A copy is only editable through its own server.
final copyGuardProvider = FutureProvider<String?>((ref) async {
  final cloudId = ref.watch(storeProvider.select((s) => s?.cloudId));
  if (cloudId == null) return null;
  if (ref.watch(cloudApiProvider) == null) {
    return "This is a copy of a team project. Connect to your team's server to edit it.";
  }
  final active = ref.watch(activeServerUrlProvider);
  final recorded = ref.read(storeProvider)?.serverUrl ?? await ref.read(registryProvider).serverFor(cloudId);
  if (active != null && recorded != null && normalizeUrl(active) != normalizeUrl(recorded)) {
    return 'This project belongs to ${Uri.parse(recorded).host}. Connect to that server to edit it.';
  }
  return null;
});

/// The sync engine of the open project when it is a team copy with its server.
final syncEngineProvider = Provider<SyncEngine?>((ref) {
  final (store, cloudId) = ref.watch(storeProvider.select((s) => (s, s?.cloudId)));
  final api = ref.watch(cloudApiProvider);
  if (store == null || cloudId == null || api == null) return null;
  final engine = SyncEngine(store, api, allowOffline: !isMobile);
  var stopped = false;
  Future<void> stop() async {
    if (stopped) return;
    stopped = true;
    await engine.dispose();
  }

  ref.read(storeProvider.notifier).addCloseHook(stop);
  ref.onDispose(stop);
  engine.events.listen((e) {
    if (e is DefinitionChanged && !stopped) ref.read(storeProvider.notifier).refresh();
  });
  engine.start();
  return engine;
});

/// The user's role in the open project: 'owner' for local projects. Offline: the last role seen, or
/// 'viewer' if never seen.
final currentRoleProvider = FutureProvider<String>((ref) async {
  final cloudId = ref.watch(storeProvider.select((s) => s?.cloudId));
  if (cloudId == null) return 'owner';
  final registry = ref.read(registryProvider);
  final cached = await registry.roleFor(cloudId);
  final api = ref.watch(cloudApiProvider);
  if (api == null) return cached ?? 'viewer';
  try {
    final role = await api.myRole(cloudId) ?? 'viewer';
    await registry.rememberRole(cloudId, role);
    return role;
  } on CloudOffline {
    return cached ?? 'viewer';
  } on CloudDenied {
    return cached ?? 'viewer';
  }
});

/// What the user may change in the open project.
class EditAccess {
  const EditAccess({required this.entries, required this.settings, this.reason});

  /// Units, teeth and their scores.
  final bool entries;

  /// Name, labels, active traits and members (owners).
  final bool settings;

  /// Why entries are read-only, or null.
  final String? reason;

  static const full = EditAccess(entries: true, settings: true);
}

const viewerMessage =
    'You can view and export this project. Ask an owner for editor access to add or change teeth.';

final editAccessProvider = FutureProvider<EditAccess>((ref) async {
  final guard = await ref.watch(copyGuardProvider.future);
  if (guard != null) return EditAccess(entries: false, settings: false, reason: guard);
  final role = await ref.watch(currentRoleProvider.future);
  return switch (role) {
    'owner' => EditAccess.full,
    'editor' => const EditAccess(entries: true, settings: false),
    _ => const EditAccess(entries: false, settings: false, reason: viewerMessage),
  };
});
