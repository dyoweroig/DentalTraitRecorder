import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/model.dart';
import '../widgets/select_chips.dart';

/// One input per label: a text field, a number field, or choice buttons.
class LabelFields extends StatelessWidget {
  const LabelFields({super.key, required this.defs, required this.values, required this.onChanged});

  final List<LabelDef> defs;
  final Map<String, String> values;
  final ValueChanged<Map<String, String>> onChanged;

  void _set(String id, String v) {
    final next = {...values};
    if (v.trim().isEmpty) {
      next.remove(id);
    } else {
      next[id] = v.trim();
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final d in defs)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: d.kind == LabelKind.choice
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.required ? '${d.name} *' : d.name, style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 6),
                  SelectChips<String>(
                    values: d.options,
                    label: (v) => v,
                    selected: {if (values[d.id] != null) values[d.id]!},
                    multi: false,
                    keyPrefix: 'label-${d.id}',
                    onChanged: (s) => _set(d.id, s.isEmpty ? '' : s.first),
                  ),
                ])
              : TextFormField(
                  key: Key('label-field-${d.id}'),
                  initialValue: values[d.id] ?? '',
                  decoration: InputDecoration(labelText: d.required ? '${d.name} *' : d.name),
                  keyboardType: d.kind == LabelKind.number
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  inputFormatters: d.kind == LabelKind.number
                      ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]'))]
                      : null,
                  maxLines: d.id == 'notes' ? 3 : 1,
                  onChanged: (v) => _set(d.id, v),
                ),
        ),
    ]);
  }
}

/// Names of required labels in [defs] that have no value.
List<String> missingRequired(List<LabelDef> defs, Map<String, String> values) =>
    [for (final d in defs) if (d.required && (values[d.id] ?? '').trim().isEmpty) d.name];
