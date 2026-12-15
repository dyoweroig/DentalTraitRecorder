import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local_store.dart';
import '../../state/providers.dart';

/// Loads data from the open project, and loads it again whenever the project changes.
class StoreBuilder<T> extends ConsumerStatefulWidget {
  const StoreBuilder({super.key, required this.load, required this.builder});

  final Future<T> Function(LocalStore store) load;
  final Widget Function(BuildContext context, LocalStore store, T data) builder;

  @override
  ConsumerState<StoreBuilder<T>> createState() => _StoreBuilderState<T>();
}

class _StoreBuilderState<T> extends ConsumerState<StoreBuilder<T>> {
  late final LocalStore _store = ref.read(storeProvider)!;
  StreamSubscription<void>? _sub;
  T? _data;
  bool _has = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _reload();
    _sub = _store.changes.listen((_) => _reload());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final g = ++_generation;
    final d = await widget.load(_store);
    if (!mounted || g != _generation) return;
    setState(() {
      _data = d;
      _has = true;
    });
  }

  @override
  Widget build(BuildContext context) =>
      _has ? widget.builder(context, _store, _data as T) : const Center(child: CircularProgressIndicator());
}
