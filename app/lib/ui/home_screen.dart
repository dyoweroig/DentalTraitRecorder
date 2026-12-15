import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../help/help_button.dart';
import '../help/help_content.dart';
import '../help/tips.dart';
import '../cloud/cloud_api.dart';
import '../cloud/team_projects.dart';
import '../data/local_store.dart';
import '../data/registry.dart';
import '../platform.dart';
import '../state/cloud_providers.dart';
import '../state/providers.dart';
import 'connect_screen.dart';
import 'new_project_screen.dart';
import 'sign_in_screen.dart';
import 'observer_dialog.dart';
import 'workspace_screen.dart';

/// Folder for this device's copies of a team server's projects: Projects/Team/(host) on a computer,
/// the app's private storage on a phone.
final teamFolderProvider = FutureProvider.family<Directory, String>((ref, host) async {
  if (isMobile) {
    return Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}projects');
  }
  final dir = await ref.read(projectsDirProvider.future);
  return Directory('${dir.path}${Platform.pathSeparator}Team${Platform.pathSeparator}$host');
});

final recentProjectsProvider = FutureProvider.autoDispose<List<RecentProject>>(
  (ref) => ref.watch(registryProvider).recents(),
);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _asked = false;

  Future<void> _askObserverIfNeeded(String? observer) async {
    if (_asked || observer != null) return;
    _asked = true;
    final id = await showObserverDialog(context);
    if (id != null) await ref.read(observerProvider.notifier).set(id);
  }

  Future<void> _open(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      await ref.read(registryProvider).forget(path);
      ref.invalidate(recentProjectsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('File not found: $path')));
      }
      return;
    }
    final LocalStore store;
    try {
      store = await LocalStore.open(file);
    } on Exception catch (e) {
      // Not a project, in use, or not readable.
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return;
    }
    final observer = ref.read(observerProvider).value;
    if (observer != null && observer != store.observer) await store.setObserver(observer);
    await ref.read(registryProvider).remember(path, store.projectName);
    ref.read(storeProvider.notifier).set(store);
    await _workspace();
  }

  Future<void> _workspace() async {
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WorkspaceScreen()));
    ref.invalidate(recentProjectsProvider);
    ref.invalidate(teamProjectsProvider);
  }

  /// Opens this device's copy of a team project, making it on first open.
  Future<void> _openTeam(CloudProject p) async {
    final messenger = ScaffoldMessenger.of(context);
    final registry = ref.read(registryProvider);
    final path = await registry.copyFor(p.id);
    if (path != null && File(path).existsSync()) return _open(path);
    final api = ref.read(cloudApiProvider);
    final server = ref.read(activeServerUrlProvider);
    if (api == null || server == null) return;
    final folder = await ref.read(teamFolderProvider(Uri.parse(server).host).future);
    try {
      final store = await openTeamCopy(
        api: api,
        projectId: p.id,
        folder: folder,
        observer: ref.read(observerProvider).value ?? '',
        serverUrl: server,
      );
      await registry.rememberCopy(p.id, store.file.path, server);
      await registry.remember(store.file.path, store.projectName);
      ref.read(storeProvider.notifier).set(store);
      await _workspace();
    } on CloudOffline {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("You're offline. Connect to the internet to open this project for the first time."),
        ),
      );
    } on CloudDenied catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _connect() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ConnectScreen()));

  Future<void> _signIn() async {
    final auth = ref.read(authServiceProvider);
    if (auth == null) return;
    await Navigator.of(context).push(MaterialPageRoute<bool>(builder: (_) => SignInScreen(auth: auth)));
    ref.invalidate(teamProjectsProvider);
  }

  Widget _teamSection(BuildContext context) {
    final cloud = ref.watch(runtimeCloudProvider);
    if (cloud == null) return const SizedBox.shrink();
    final email = ref.watch(signedInEmailProvider).value;
    final title = Theme.of(context).textTheme.titleMedium;
    if (email == null) {
      return Card.outlined(
        child: ListTile(
          leading: const Icon(Icons.cloud_outlined),
          title: Text('Team server ${cloud.connection.host}'),
          subtitle: const Text('Sign in to see your team projects.'),
          trailing: FilledButton(key: const Key('sign-in'), onPressed: _signIn, child: const Text('Sign in')),
        ),
      );
    }
    final projects = ref.watch(teamProjectsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Team projects', style: title),
        const SizedBox(height: 8),
        projects.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) =>
              Text(e is CloudOffline ? "You're offline. Team projects show when you're back online." : '$e'),
          data: (list) => list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No team projects yet. Create one, or ask an owner to add you.'),
                )
              : Column(
                  children: [
                    for (final p in list)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.groups_outlined),
                          title: Text(p.name),
                          subtitle: Text('${p.role[0].toUpperCase()}${p.role.substring(1)} · ${cloud.connection.host}'),
                          onTap: () => _openTeam(p),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  Future<void> _pick() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Open a project',
      type: FileType.custom,
      allowedExtensions: ['sqlite'],
    );
    final path = picked?.path;
    if (path != null) await _open(path);
  }

  Future<void> _new() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NewProjectScreen()));
    ref.invalidate(recentProjectsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final observer = ref.watch(observerProvider);
    observer.whenData((o) => WidgetsBinding.instance.addPostFrameCallback((_) => _askObserverIfNeeded(o)));
    final recents = ref.watch(recentProjectsProvider);
    final email = ref.watch(signedInEmailProvider).value;
    final restoreProblem = ref.watch(cloudRestoreProblemProvider);
    final fmt = DateFormat('d MMM yyyy, HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SvgPicture.asset('assets/branding/dtr-icon.svg', height: 28),
            const SizedBox(width: 10),
            const Flexible(child: Text('Dental Trait Recorder', overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          if (observer.value != null)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () async {
                final id = await showObserverDialog(context, initial: observer.value, required: false);
                if (id != null) await ref.read(observerProvider.notifier).set(id);
              },
              icon: const Icon(Icons.person_outline),
              label: Text(observer.value!),
            ),
          if (email != null)
            PopupMenuButton<String>(
              key: const Key('account'),
              tooltip: email,
              icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
              itemBuilder: (_) => [
                PopupMenuItem(enabled: false, child: Text(email)),
                const PopupMenuItem(value: 'out', child: Text('Sign out')),
              ],
              onSelected: (_) async {
                await ref.read(authServiceProvider)?.signOut();
                ref.invalidate(teamProjectsProvider);
              },
            ),
          const HelpButton(HelpTopic.home),
        ],
      ),
      body: TipHost(
        topic: HelpTopic.home,
        ready: observer.value != null, // the observer question comes first
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (!isMobile)
                      FilledButton.icon(onPressed: _new, icon: const Icon(Icons.add), label: const Text('New project')),
                    if (!isMobile)
                      OutlinedButton.icon(
                        onPressed: _pick,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Open project…'),
                      ),
                    OutlinedButton.icon(
                      key: const Key('connect-team'),
                      onPressed: _connect,
                      icon: const Icon(Icons.groups_outlined),
                      label: Text(ref.watch(runtimeCloudProvider) == null ? 'Connect to a team' : 'Team server'),
                    ),
                  ],
                ),
                if (restoreProblem != null) ...[
                  const SizedBox(height: 12),
                  Text(restoreProblem, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 28),
                _teamSection(context),
                if (!isMobile) ...[
                  Text('Recent projects', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  recents.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, _) => Text('$e'),
                    data: (list) => list.isEmpty
                        ? const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No projects yet'))
                        : Column(
                            children: [
                              for (final p in list)
                                Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.folder_outlined),
                                    title: Text(p.name),
                                    subtitle: Text('${p.path}\nOpened ${fmt.format(p.openedAt)}'),
                                    isThreeLine: true,
                                    onTap: () => _open(p.path),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
