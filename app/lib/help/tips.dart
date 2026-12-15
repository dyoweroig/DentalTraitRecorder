import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'help_button.dart';
import 'help_content.dart';

class TipsState {
  const TipsState({required this.on, required this.seen});

  final bool on;
  final Set<String> seen;

  bool shows(HelpTopic t) => on && !seen.contains(t.name);
}

/// Which first-visit tips are still to be shown on this device.
class TipsNotifier extends AsyncNotifier<TipsState> {
  static const _on = 'tips_on';
  static const _seen = 'tips_seen';

  @override
  Future<TipsState> build() async {
    final p = await SharedPreferences.getInstance();
    return TipsState(on: p.getBool(_on) ?? true, seen: {...?p.getStringList(_seen)});
  }

  Future<void> _save(TipsState s) async {
    state = AsyncData(s);
    final p = await SharedPreferences.getInstance();
    await p.setBool(_on, s.on);
    await p.setStringList(_seen, s.seen.toList());
  }

  Future<void> seen(HelpTopic t) async {
    final s = await future;
    await _save(TipsState(on: s.on, seen: {...s.seen, t.name}));
  }

  Future<void> turnOff() async => _save(TipsState(on: false, seen: (await future).seen));

  Future<void> reset() => _save(const TipsState(on: true, seen: {}));
}

final tipsProvider = AsyncNotifierProvider<TipsNotifier, TipsState>(TipsNotifier.new);

/// The tip of a screen on its first visit; nothing afterwards.
class TipCard extends ConsumerWidget {
  const TipCard(this.topic, {super.key, required this.space});

  final HelpTopic topic;

  /// Height of the screen's body. With little of it (an open keyboard, a phone on its side) the tip waits.
  final double space;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (space < 420 || ref.watch(tipsProvider).value?.shows(topic) != true) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final tips = ref.read(tipsProvider.notifier);
    return Container(
      width: double.infinity,
      // Never more than part of a small screen, however large the text.
      constraints: BoxConstraints(maxHeight: space * 0.35),
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.primary),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lightbulb_outline, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Semantics(liveRegion: true, child: Text(helpFor(topic).tip))),
          ]),
          Wrap(spacing: 4, children: [
            TextButton(key: const Key('tip-ok'), onPressed: () => tips.seen(topic), child: const Text('Got it')),
            TextButton(onPressed: () => showHelp(context, topic), child: const Text('More help')),
            TextButton(key: const Key('tip-off'), onPressed: tips.turnOff, child: const Text('No more tips')),
          ]),
        ]),
      ),
    );
  }
}

/// Puts the tip above a screen's [child]. It takes its own space, so it covers nothing.
class TipHost extends StatelessWidget {
  const TipHost({super.key, required this.topic, required this.child, this.ready = true});

  final HelpTopic topic;
  final Widget child;

  /// false holds the tip back while something else comes first.
  final bool ready;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => Column(children: [
          TipCard(topic, space: ready ? box.maxHeight : 0),
          Expanded(child: child),
        ]),
      );
}
