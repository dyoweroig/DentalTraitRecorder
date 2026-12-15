import 'package:flutter/material.dart';

import '../../data/model.dart';
import '../widgets/select_chips.dart';
import 'label_fields.dart';

enum UnitMode {
  newIndividual('New individual'),
  existing('Existing individual'),
  isolated('Isolated tooth');

  const UnitMode(this.label);
  final String label;
}

/// Step 1: whose tooth this is.
class UnitStep extends StatelessWidget {
  const UnitStep({
    super.key,
    required this.fixed,
    required this.canChange,
    required this.mode,
    required this.codeController,
    required this.search,
    required this.individuals,
    required this.selected,
    required this.labelDefs,
    required this.labels,
    required this.onMode,
    required this.onCode,
    required this.onSearch,
    required this.onSelect,
    required this.onLabels,
    required this.onChangeUnit,
  });

  /// The unit already chosen (opened from its sheet, or kept by Save & next).
  final Unit? fixed;
  final bool canChange;
  final UnitMode? mode;
  final TextEditingController codeController;
  final String search;
  final List<Unit> individuals;
  final Unit? selected;

  /// Labels to fill in here: all individual labels for a new unit, only the missing required ones otherwise.
  final List<LabelDef> labelDefs;
  final Map<String, String> labels;
  final ValueChanged<UnitMode> onMode;
  final ValueChanged<String> onCode;
  final ValueChanged<String> onSearch;
  final ValueChanged<Unit> onSelect;
  final ValueChanged<Map<String, String>> onLabels;
  final VoidCallback onChangeUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fields = labelDefs.isEmpty
        ? const SizedBox.shrink()
        : LabelFields(key: ValueKey('unit-labels-${fixed?.id ?? selected?.id ?? mode}'), defs: labelDefs,
            values: labels, onChanged: onLabels);
    if (fixed != null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Unit', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(children: [
          Text(fixed!.code, style: theme.textTheme.titleLarge),
          const SizedBox(width: 8),
          Text(fixed!.kind == UnitKind.individual ? 'Individual' : 'Isolated tooth', style: theme.textTheme.bodySmall),
          const Spacer(),
          if (canChange) TextButton(onPressed: onChangeUnit, child: const Text('Change unit')),
        ]),
        const SizedBox(height: 8),
        fields,
      ]);
    }
    final q = search.trim().toLowerCase();
    final matches = individuals.where((u) => u.code.toLowerCase().contains(q)).take(30).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Unit', style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      SelectChips<UnitMode>(
        values: UnitMode.values,
        label: (m) => m.label,
        selected: {?mode},
        multi: false,
        keyPrefix: 'unit-mode',
        onChanged: (s) {
          if (s.isNotEmpty) onMode(s.first);
        },
      ),
      const SizedBox(height: 12),
      if (mode == UnitMode.newIndividual || mode == UnitMode.isolated) ...[
        TextField(
          key: const Key('unit-code'),
          controller: codeController,
          decoration: InputDecoration(labelText: mode == UnitMode.isolated ? 'Inventory no.' : 'Individual ID'),
          onChanged: onCode,
        ),
        const SizedBox(height: 12),
        fields,
      ],
      if (mode == UnitMode.existing) ...[
        TextField(
          key: const Key('unit-search'),
          decoration: const InputDecoration(labelText: 'Search individuals', prefixIcon: Icon(Icons.search)),
          onChanged: onSearch,
        ),
        const SizedBox(height: 8),
        if (individuals.isEmpty)
          Text('No individuals yet.', style: theme.textTheme.bodySmall)
        else
          SelectChips<Unit>(
            values: matches,
            label: (u) => u.code,
            selected: {if (selected != null) ...matches.where((u) => u.id == selected!.id)},
            multi: false,
            keyPrefix: 'unit',
            onChanged: (s) {
              if (s.isNotEmpty) onSelect(s.first);
            },
          ),
        const SizedBox(height: 12),
        fields,
      ],
    ]);
  }
}
