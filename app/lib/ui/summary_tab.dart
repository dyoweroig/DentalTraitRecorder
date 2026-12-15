import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../analysis/summary.dart';
import '../state/providers.dart';
import 'widgets/store_builder.dart';

/// Counts and grade frequencies, per tooth or per individual. Breakpoints live in the Excel file.
class SummaryTab extends ConsumerStatefulWidget {
  const SummaryTab({super.key});

  @override
  ConsumerState<SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends ConsumerState<SummaryTab> {
  bool _perIndividual = false;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider).value;
    if (catalog == null) return const Center(child: CircularProgressIndicator());
    final names = {for (final t in catalog.traits) t.id: t.name};
    return StoreBuilder<ProjectSummary>(
      load: (s) async => summarize(catalog, await s.units(), await s.allTeeth()),
      builder: (context, store, s) {
        final theme = Theme.of(context);
        final rows = (_perIndividual ? s.perIndividual : s.perTooth).where((x) => x.n > 0).toList();
        String pct(int k, int n) => '${(100 * k / n).toStringAsFixed(0)}%';
        return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 96), children: [
          Wrap(spacing: 24, runSpacing: 8, children: [
            for (final (label, n) in [
              ('Teeth', s.teeth),
              ('Individuals', s.individuals),
              ('Isolated teeth', s.isolated),
              ('Teeth with at least one scored trait', s.teethWithScore),
            ])
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$n', style: theme.textTheme.headlineSmall),
                Text(label, style: theme.textTheme.bodySmall),
              ]),
          ]),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Teeth')),
                ButtonSegment(value: true, label: Text('Individuals')),
              ],
              selected: {_perIndividual},
              onSelectionChanged: (v) => setState(() => _perIndividual = v.first),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _perIndividual
                ? 'Individual count: the highest grade of each tooth type, left and right together.'
                : 'Every scored tooth. Not observable is left out of N.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (rows.isEmpty) const Text('Nothing scored yet.'),
          if (rows.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 36,
                dataRowMinHeight: 32,
                dataRowMaxHeight: 40,
                columns: const [
                  DataColumn(label: Text('Trait')),
                  DataColumn(label: Text('Tooth')),
                  DataColumn(label: Text('N'), numeric: true),
                  DataColumn(label: Text('Grades (code: %)')),
                ],
                rows: [
                  for (final x in rows)
                    DataRow(cells: [
                      DataCell(Text(names[x.traitId] ?? x.traitId)),
                      DataCell(Text(x.tooth)),
                      DataCell(Text('${x.n}')),
                      DataCell(Text((x.byCode.keys.toList()..sort())
                          .map((c) => '$c: ${pct(x.byCode[c]!, x.n)}')
                          .join('  '))),
                    ]),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text('Breakpoints and presence frequencies are in the exported Excel file.',
              style: theme.textTheme.bodySmall),
        ]);
      },
    );
  }
}
