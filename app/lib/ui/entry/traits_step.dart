import 'package:flutter/material.dart';

import '../../catalog/catalog.dart';
import '../../catalog/teeth.dart';
import 'trait_row.dart';

/// Step 3: the traits that apply to the chosen tooth.
class TraitsStep extends StatelessWidget {
  const TraitsStep({
    super.key,
    required this.catalog,
    required this.traits,
    required this.ready,
    required this.dentition,
    required this.jaw,
    required this.scores,
    required this.onScore,
    required this.onNoneObservable,
  });

  final Catalog catalog;
  final List<Trait> traits;

  /// Jaw, side and tooth are chosen.
  final bool ready;
  final Dentition dentition;
  final Jaw? jaw;
  final Map<String, Object> scores;
  final void Function(String traitId, Object? value) onScore;
  final VoidCallback onNoneObservable;

  @override
  Widget build(BuildContext context) {
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Traits', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (dentition == Dentition.deciduous)
        const Text('No ASUDAS traits are scored on deciduous teeth.')
      else if (!ready)
        Text('Choose jaw, side and tooth first.', style: small)
      else if (traits.isEmpty)
        const Text('No active trait applies to this tooth.')
      else ...[
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('no-trait-observable'),
            onPressed: onNoneObservable,
            icon: const Icon(Icons.visibility_off_outlined),
            label: const Text('No trait observable'),
          ),
        ),
        const SizedBox(height: 12),
        for (final t in traits)
          TraitRow(
            key: ValueKey('row-${t.id}'),
            trait: t,
            value: scores[t.id],
            onChanged: (v) => onScore(t.id, v),
            jawUnknownWarning: jaw == Jaw.unknown && catalog.bothJaws(t),
          ),
      ],
    ]);
  }
}
