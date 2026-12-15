import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info.dart';
import 'help_content.dart';
import 'open_guide.dart';

/// The ? in the app bar of every screen.
class HelpButton extends StatelessWidget {
  const HelpButton(this.topic, {super.key});

  final HelpTopic topic;

  @override
  Widget build(BuildContext context) => IconButton(
        key: const Key('help'),
        tooltip: 'Help',
        icon: const Icon(Icons.help_outline),
        onPressed: () => showHelp(context, topic),
      );
}

Future<void> showHelp(BuildContext context, HelpTopic topic) {
  if (MediaQuery.sizeOf(context).width >= 900) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
          child: _HelpPanel(topic),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _HelpPanel(topic),
  );
}

class _HelpPanel extends ConsumerStatefulWidget {
  const _HelpPanel(this.topic);
  final HelpTopic topic;

  @override
  ConsumerState<_HelpPanel> createState() => _HelpPanelState();
}

class _HelpPanelState extends ConsumerState<_HelpPanel> {
  /// Shown in the panel: a SnackBar would be hidden behind it.
  String? _problem;

  Future<void> _guide() async {
    final problem = await ref.read(openGuideProvider)();
    if (mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final help = helpFor(widget.topic);
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 8, 0),
        child: Row(children: [
          Expanded(child: Text(help.title, style: theme.textTheme.titleLarge)),
          IconButton(
            key: const Key('help-close'),
            tooltip: 'Close',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ]),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final p in help.points) ...[
              const SizedBox(height: 16),
              Text(p.heading, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(p.body),
            ],
            const SizedBox(height: 24),
            if (_problem != null) ...[
              Text(_problem!, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
            ],
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.icon(
                key: const Key('open-guide'),
                onPressed: _guide,
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Open the full guide'),
              ),
              TextButton(onPressed: () => _about(context), child: const Text('About')),
            ]),
          ]),
        ),
      ),
    ]);
  }
}

Future<void> _about(BuildContext context) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dental Trait Recorder'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Version $appVersion'),
            const SizedBox(height: 4),
            const Text('Albert Epitíe Dyowe Roig, Jilin University'),
            const SizedBox(height: 16),
            Text('How to cite', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(citation(appVersion)),
            const SizedBox(height: 16),
            const Text('Free software under the MIT licence.'),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => showLicensePage(
                context: context, applicationName: 'Dental Trait Recorder', applicationVersion: appVersion),
            child: const Text('Licences'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
