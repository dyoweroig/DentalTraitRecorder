import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../data/model.dart';
import 'widgets/select_chips.dart';

/// Adds or edits a label. Returns the label, or null if cancelled.
Future<LabelDef?> showLabelEditor(BuildContext context, {LabelDef? initial}) =>
    showDialog<LabelDef>(context: context, builder: (_) => LabelEditorDialog(initial: initial));

class LabelEditorDialog extends StatefulWidget {
  const LabelEditorDialog({super.key, this.initial});

  final LabelDef? initial;

  @override
  State<LabelEditorDialog> createState() => _LabelEditorDialogState();
}

class _LabelEditorDialogState extends State<LabelEditorDialog> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _options = TextEditingController(text: (widget.initial?.options ?? const []).join('\n'));
  late LabelLevel _level = widget.initial?.level ?? LabelLevel.individual;
  late LabelKind _kind = widget.initial?.kind ?? LabelKind.text;
  late bool _required = widget.initial?.required ?? false;
  String? _error;

  static const _levelNames = {LabelLevel.individual: 'Individual', LabelLevel.tooth: 'Tooth'};
  static const _kindNames = {LabelKind.text: 'Text', LabelKind.number: 'Number', LabelKind.choice: 'Choice'};

  void _save() {
    final name = _name.text.trim();
    final options = _options.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (name.isEmpty) return setState(() => _error = 'Give the label a name');
    if (_kind == LabelKind.choice && options.length < 2) {
      return setState(() => _error = 'A choice label needs at least two options');
    }
    Navigator.of(context).pop(LabelDef(
      id: widget.initial?.id ?? const Uuid().v4(),
      name: name,
      level: _level,
      kind: _kind,
      options: _kind == LabelKind.choice ? options : const [],
      required: _required,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.initial == null ? 'New label' : 'Edit label'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                key: const Key('label-name'),
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: 'Name', errorText: _error),
              ),
              const SizedBox(height: 16),
              const Text('Recorded for'),
              // Values live on units or on teeth: moving a label between them would hide its data.
              if (widget.initial != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('${_levelNames[_level]} (cannot be changed once the label exists)'),
                )
              else
                SelectChips<LabelLevel>(
                  values: LabelLevel.values,
                  label: (v) => _levelNames[v]!,
                  selected: {_level},
                  multi: false,
                  keyPrefix: 'level',
                  onChanged: (s) => setState(() => _level = s.isEmpty ? _level : s.first),
                ),
              const SizedBox(height: 12),
              const Text('Type'),
              SelectChips<LabelKind>(
                values: LabelKind.values,
                label: (v) => _kindNames[v]!,
                selected: {_kind},
                multi: false,
                keyPrefix: 'kind',
                onChanged: (s) => setState(() => _kind = s.isEmpty ? _kind : s.first),
              ),
              if (_kind == LabelKind.choice) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('label-options'),
                  controller: _options,
                  minLines: 3,
                  maxLines: 8,
                  decoration: const InputDecoration(labelText: 'Options, one per line'),
                ),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _required,
                onChanged: (v) => setState(() => _required = v ?? false),
                title: const Text('Required'),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      );
}
