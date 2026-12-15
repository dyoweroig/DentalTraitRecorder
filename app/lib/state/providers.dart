import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/local_store.dart';
import '../data/registry.dart';

export '../catalog/catalog.dart' show catalogProvider;

/// Folder where new projects are saved: Documents/Dental Trait Recorder.
final projectsDirProvider = FutureProvider<Directory>((ref) async {
  final docs = await getApplicationDocumentsDirectory();
  return Directory('${docs.path}${Platform.pathSeparator}Dental Trait Recorder')..createSync(recursive: true);
});

final registryProvider = Provider<Registry>((ref) => Registry());

/// The open project, or null on the home screen.
class CurrentStore extends Notifier<LocalStore?> {
  @override
  LocalStore? build() => null;

  void set(LocalStore? s) => state = s;

  LocalStore? get current => state;

  /// Tells watchers the open project changed in place (linked to a team, settings pulled).
  void refresh() => ref.notifyListeners();

  final _closeHooks = <Future<void> Function()>[];

  /// Runs before the open project's database closes (the sync engine stops here).
  void addCloseHook(Future<void> Function() hook) => _closeHooks.add(hook);

  Future<void> runCloseHooks() async {
    final hooks = [..._closeHooks];
    _closeHooks.clear();
    for (final h in hooks) {
      await h();
    }
  }
}

final storeProvider = NotifierProvider<CurrentStore, LocalStore?>(CurrentStore.new);

/// Observer ID kept on this computer.
class ObserverNotifier extends AsyncNotifier<String?> {
  static const key = 'observer';

  @override
  Future<String?> build() async => (await SharedPreferences.getInstance()).getString(key);

  Future<void> set(String id) async {
    await (await SharedPreferences.getInstance()).setString(key, id);
    state = AsyncData(id);
  }
}

final observerProvider = AsyncNotifierProvider<ObserverNotifier, String?>(ObserverNotifier.new);
