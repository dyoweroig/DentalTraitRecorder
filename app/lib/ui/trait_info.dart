import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../catalog/catalog.dart';

/// The ⓘ panel of a trait. Returns the code of the grade card the user taps, or null.
/// [current] highlights the grade already chosen.
Future<int?> showTraitInfo(BuildContext context, Trait t, {Object? current}) {
  final wide = MediaQuery.sizeOf(context).width >= 900;
  if (wide) {
    return showDialog<int>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 900),
          child: TraitInfo(trait: t, current: current),
        ),
      ),
    );
  }
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.92,
      child: TraitInfo(trait: t, current: current),
    ),
  );
}

String _codes(List<int> codes) => codes.join(', ');

class TraitInfo extends StatelessWidget {
  const TraitInfo({super.key, required this.trait, this.current});

  final Trait trait;
  final Object? current;

  @override
  Widget build(BuildContext context) {
    final t = trait;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final observed = t.level == TraitLevel.individual
        ? 'Scored on the individual · ${t.view}'
        : 'Observed on ${t.applies.join(', ')} · key tooth ${t.keyTeeth.join(', ')} · ${t.view}';
    final irish = t.irish2020.isEmpty
        ? 'not used'
        : t.level == TraitLevel.individual
        ? _codes(t.irish2020.values.first)
        : t.irish2020.entries
              .map((e) => '${e.key}: ${_codes(e.value)}')
              .join('; ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 4),
          child: Row(
            children: [
              Expanded(child: Text(t.name, style: theme.textTheme.titleLarge)),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(observed, style: small),
        ),
        const Divider(height: 20),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tap a grade to choose it.', style: small),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final g in t.grades)
                      _GradeCard(grade: g, selected: current == g.code),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Breakpoint', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text('Scott & Irish (2017): ${t.bookBreakpoint}'),
                Text('Irish et al. (2020): $irish'),
                Text(
                  'You choose the breakpoint in the Excel file, not here.',
                  style: small,
                ),
                if (t.note != null) ...[
                  const SizedBox(height: 16),
                  Text('Note', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(t.note!),
                ],
                const SizedBox(height: 16),
                Text('Source: ${t.source}', style: small),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GradeCard extends StatelessWidget {
  const _GradeCard({required this.grade, required this.selected});

  final Grade grade;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 200,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: selected ? scheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).pop(grade.code),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: SvgPicture.asset(grade.svg, height: 150)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      grade.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.check, size: 16, color: scheme.primary),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  grade.definition,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
