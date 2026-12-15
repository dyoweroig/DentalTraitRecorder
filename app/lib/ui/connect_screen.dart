import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../help/help_button.dart';
import '../help/help_content.dart';
import '../help/tips.dart';
import '../cloud/cloud_connection.dart';
import '../state/cloud_providers.dart';

/// Join a team's server with its connection code, set up a new server, or manage the connection.
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final _code = TextEditingController();
  final _url = TextEditingController();
  final _key = TextEditingController();
  String? _codeError;
  String? _error;
  ServerCheck? _check;
  bool _busy = false;

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<ServerCheck> _checkServer(CloudConnection c) async {
    try {
      return await ref.read(serverCheckProvider)(c);
    } catch (_) {
      return const ServerCheck(ServerState.unreachable);
    }
  }

  /// Checks the server, then connects. Returns an error to show, or null.
  Future<String?> _connectTo(CloudConnection c) async {
    final check = await _checkServer(c);
    if (check.state != ServerState.ready) return check.message;
    try {
      await ref.read(runtimeCloudProvider.notifier).connect(c);
      return null;
    } catch (e) {
      return "Couldn't connect: $e";
    }
  }

  Future<void> _joinWithCode() async {
    final CloudConnection c;
    try {
      c = decodeConnectionCode(_code.text);
    } on FormatException catch (e) {
      return setState(() => _codeError = e.message);
    }
    setState(() {
      _busy = true;
      _codeError = null;
    });
    final problem = await _connectTo(c);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _codeError = problem;
    });
    if (problem == null) _toast('Connected to ${c.host}. Sign in to continue.');
  }

  CloudConnection get _typed => CloudConnection(url: normalizeUrl(_url.text), anonKey: _key.text.trim());

  Future<void> _test() async {
    final problem = validateConnection(_url.text, _key.text);
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
      _check = null;
    });
    final r = await _checkServer(_typed);
    if (mounted) {
      setState(() {
        _busy = false;
        _check = r;
      });
    }
  }

  Future<void> _connectServer() async {
    final problem = validateConnection(_url.text, _key.text);
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
      _check = null;
    });
    final c = _typed;
    final failed = await _connectTo(c);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = failed;
    });
    if (failed == null) _toast('Connected to ${c.host}. Share the connection code with your team.');
  }

  Future<void> _copySetupSql() async {
    final sql = await rootBundle.loadString('assets/supabase_setup.sql');
    await Clipboard.setData(ClipboardData(text: sql));
    if (mounted) _toast('Setup SQL copied. Paste it in Supabase > SQL Editor and press Run.');
  }

  Future<void> _copyCode(CloudConnection c) async {
    await Clipboard.setData(ClipboardData(text: encodeConnectionCode(c)));
    if (mounted) _toast("Connection code copied. Send it to your team's computers and phones.");
  }

  Future<void> _disconnect(CloudConnection c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Disconnect from ${c.host}?'),
        content: const Text(
          'This device goes back to local projects only. Nothing is deleted on the server, '
          'and you can connect again later with the same code.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Disconnect')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(runtimeCloudProvider.notifier).disconnect();
    if (mounted) _toast('Disconnected. Working locally.');
  }

  Widget _connected(ThemeData theme, CloudConnection c) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Card.outlined(
        child: ListTile(
          leading: const Icon(Icons.cloud_done_outlined),
          title: Text('Connected to ${c.host}'),
          subtitle: const Text('Everyone on the team signs in with their own account on this server.'),
        ),
      ),
      const SizedBox(height: 16),
      Text('Connection code', style: theme.textTheme.titleSmall),
      const SizedBox(height: 4),
      const Text(
        'Paste this code on every computer and phone of your team. It holds the server address and '
        'its public key, never a password.',
      ),
      const SizedBox(height: 8),
      SelectableText(encodeConnectionCode(c), style: theme.textTheme.bodySmall),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.icon(
            onPressed: () => _copyCode(c),
            icon: const Icon(Icons.copy),
            label: const Text('Copy connection code'),
          ),
          OutlinedButton.icon(
            onPressed: () => _disconnect(c),
            icon: const Icon(Icons.link_off),
            label: const Text('Disconnect'),
          ),
        ],
      ),
    ],
  );

  List<Widget> _notConnected(ThemeData theme) => [
    Text('Join a team', style: theme.textTheme.titleLarge),
    const SizedBox(height: 4),
    const Text('Ask whoever set up your team\'s server for its connection code (it starts with DTR1.).'),
    const SizedBox(height: 12),
    TextField(
      key: const Key('connection-code'),
      controller: _code,
      decoration: InputDecoration(labelText: 'Connection code', hintText: 'DTR1.…', errorText: _codeError),
      onChanged: (_) => setState(() => _codeError = null),
    ),
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: FilledButton(
        key: const Key('connect'),
        onPressed: _busy ? null : _joinWithCode,
        child: const Text('Connect'),
      ),
    ),
    const SizedBox(height: 32),
    Text("Set up your team's server", style: theme.textTheme.titleLarge),
    const SizedBox(height: 4),
    const Text(
      'Each team uses its own free Supabase project, so your data stays on your server.\n'
      '1. Create a free project at supabase.com.\n'
      '2. Open SQL Editor, paste the setup SQL and press Run.\n'
      '3. In Authentication > Sign In / Providers, keep "Confirm email" on. Members are invited by '
      'email, so this stops anyone from claiming an invitation with an address they do not own.\n'
      '4. In Authentication > Users, press Add user and create an account for each person, starting with '
      'yourself. Give each one their password.\n'
      '5. On the project\'s home page, press Copy beside its address. Copy the Project URL and the Publishable key '
      'here.\n'
      '6. Connect, then send the connection code to your team.\n'
      'The full guide, in Help, shows each of these pages.',
    ),
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        onPressed: _copySetupSql,
        icon: const Icon(Icons.copy),
        label: const Text('Copy setup SQL'),
      ),
    ),
    const SizedBox(height: 12),
    TextField(
      key: const Key('server-url'),
      controller: _url,
      keyboardType: TextInputType.url,
      decoration: const InputDecoration(labelText: 'Project URL', hintText: 'https://xxxx.supabase.co'),
      onChanged: (_) => setState(() => _check = null),
    ),
    const SizedBox(height: 8),
    TextField(
      key: const Key('server-key'),
      controller: _key,
      decoration: const InputDecoration(
        labelText: 'Publishable key',
        helperText: 'Never the secret or service_role key',
      ),
      onChanged: (_) => setState(() => _check = null),
    ),
    if (_error != null) ...[
      const SizedBox(height: 12),
      Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
    ],
    if (_check != null) ...[
      const SizedBox(height: 12),
      Text(
        _check!.message,
        style: TextStyle(
          color: _check!.state == ServerState.ready ? theme.colorScheme.primary : theme.colorScheme.error,
        ),
      ),
    ],
    const SizedBox(height: 16),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton(onPressed: _busy ? null : _test, child: const Text('Test connection')),
        FilledButton(
          key: const Key('connect-server'),
          onPressed: _busy ? null : _connectServer,
          child: const Text('Connect'),
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = ref.watch(runtimeCloudProvider)?.connection;
    return Scaffold(
      appBar: AppBar(title: const Text('Team server'), actions: const [HelpButton(HelpTopic.connect)]),
      body: TipHost(
        topic: HelpTopic.connect,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: current != null ? [_connected(theme, current)] : _notConnected(theme),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
