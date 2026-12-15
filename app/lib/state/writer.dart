import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cloud/cloud_api.dart';
import '../cloud/sync_engine.dart';
import 'cloud_providers.dart';

/// Runs a change to the open project. In a team project it goes through the sync engine (on a phone it
/// needs the server). Connection and permission problems are shown in a SnackBar; then it returns null.
/// [done] is the message for a change that went through completely: it never covers one of those problems.
Future<T?> guardedWrite<T>(BuildContext context, WidgetRef ref, Future<T> Function() change,
    {String Function(T result)? done}) async {
  final engine = ref.read(syncEngineProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  void show(String text) => messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
  try {
    final result = engine == null ? await change() : await engine.write(change);
    if (done != null) show(done(result));
    return result;
  } on NeedsConnection catch (e) {
    show('$e');
    // Kept on the device: it is saved, so the caller goes on as after any save.
    if (e.keptOnDevice) return e.result as T?;
  } on NotUploaded catch (e) {
    show('$e');
    return e.result as T?;
  } on CloudDenied catch (e) {
    show(e.message);
  }
  return null;
}

/// Changes a team project's settings (name, labels, active traits): needs the server. Local projects run
/// [change] directly. Returns false when it did not go through.
/// [after] runs once the change is accepted (in a team project: by the server).
Future<bool> guardedSettingsChange(BuildContext context, WidgetRef ref, Future<void> Function() change,
    {Future<void> Function()? after}) async {
  final engine = ref.read(syncEngineProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    if (engine == null) {
      await change();
      await after?.call();
    } else {
      await engine.changeDefinition(change, afterAccepted: after);
    }
    return true;
  } on NeedsConnection {
    messenger?.showSnackBar(const SnackBar(content: Text('Changing project settings needs a connection.')));
  } on CloudDenied catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(e.message)));
  }
  return false;
}
