import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_button.dart';
import '../help/help_content.dart';
import '../help/tips.dart';
import '../cloud/sync_engine.dart';
import '../platform.dart';
import '../state/backup_settings.dart';
import '../state/cloud_providers.dart';
import '../state/providers.dart';
import 'conflict_dialog.dart';
import 'entry/entry_screen.dart';
import 'export_dialog.dart';
import 'settings_tab.dart';
import 'summary_tab.dart';
import 'sync_status_chip.dart';
import 'units_tab.dart';

/// The open project: Units, Summary and Settings, with New entry always at hand (for those who may edit).
class WorkspaceScreen extends ConsumerStatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  ConsumerState<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends ConsumerState<WorkspaceScreen> {
  SyncEngine? _listening;
  StreamSubscription<SyncEvent>? _events;

  void _follow(SyncEngine? engine) {
    if (identical(engine, _listening)) return;
    _events?.cancel();
    _listening = engine;
    _events = engine?.events.listen((e) {
      final m = syncEventMessage(e, phone: isMobile);
      if (m != null && mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(m)));
      }
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(storeProvider);
    final engine = ref.watch(syncEngineProvider);
    _follow(engine);
    final access = ref.watch(editAccessProvider).value;
    final canEdit = access?.entries ?? store?.isTeam != true;
    // The bar of a phone has no room for the chip: there it gets its own line under the tabs.
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final chip = engine == null
        ? null
        : SyncStatusChip(
            status: engine.status,
            problem: engine.problem,
            onConflicts: () => showConflictDialog(context, engine),
          );
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        // Read everything now: the widget goes away while the project closes.
        final current = ref.read(storeProvider.notifier);
        final service = isMobile ? null : ref.read(backupServiceProvider).value;
        final daily = !isMobile && (ref.read(backupSettingsProvider).value?.daily ?? false);
        closeProject(current, service, backUp: daily);
      },
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(store?.projectName ?? ''),
            actions: [
              if (chip != null && !narrow) Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: chip),
              IconButton(
                tooltip: 'Export to Excel',
                icon: const Icon(Icons.table_view_outlined),
                onPressed: () => showExportDialog(context),
              ),
              _PerTab((topic) => HelpButton(topic)),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Units'),
                Tab(text: 'Summary'),
                Tab(text: 'Settings'),
              ],
            ),
          ),
          floatingActionButton: !canEdit
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EntryScreen()),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('New entry'),
                ),
          body: store == null
              ? const SizedBox.shrink()
              : _PerTab((topic) => TipHost(topic: topic, child: Column(children: [
                  if (chip != null && narrow)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: chip),
                    ),
                  if (isMobile && engine != null)
                    ValueListenableBuilder<SyncStatus>(
                      valueListenable: engine.status,
                      builder: (context, s, _) => s.connection == Connection.offline
                          ? MaterialBanner(
                              leading: const Icon(Icons.cloud_off_outlined),
                              content: const Text("You're offline. You can browse, but saving needs a connection."),
                              actions: const [SizedBox.shrink()],
                            )
                          : const SizedBox.shrink(),
                    ),
                  const Expanded(child: TabBarView(children: [UnitsTab(), SummaryTab(), SettingsTab()])),
                ]))),
        ),
      ),
    );
  }
}

/// Builds something that depends on the selected tab.
class _PerTab extends StatelessWidget {
  const _PerTab(this.builder);

  final Widget Function(HelpTopic topic) builder;

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    return ListenableBuilder(
      listenable: tabs,
      builder: (_, _) => builder(const [HelpTopic.units, HelpTopic.summary, HelpTopic.settings][tabs.index]),
    );
  }
}
