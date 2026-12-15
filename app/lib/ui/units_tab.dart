import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/model.dart';
import '../state/cloud_providers.dart';
import 'unit_sheet.dart';
import 'widgets/select_chips.dart';
import 'widgets/store_builder.dart';

typedef _UnitsData = ({List<Unit> units, Map<String, int> teeth, List<LabelDef> filters});

/// Every unit, with search by ID and filters by choice label.
class UnitsTab extends ConsumerStatefulWidget {
  const UnitsTab({super.key});

  @override
  ConsumerState<UnitsTab> createState() => _UnitsTabState();
}

class _UnitsTabState extends ConsumerState<UnitsTab> {
  String _query = '';
  final Map<String, Set<String>> _filters = {};
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final readOnly = ref.watch(editAccessProvider).value?.reason;
    // On a phone everything scrolls together and the filters open from a button, so the list keeps its place.
    final phone = MediaQuery.sizeOf(context).shortestSide < 600;
    return StoreBuilder<_UnitsData>(
      load: (s) async {
        final units = await s.units()..sort((a, b) => a.code.compareTo(b.code));
        final counts = <String, int>{};
        for (final t in await s.allTeeth()) {
          counts[t.unitId] = (counts[t.unitId] ?? 0) + 1;
        }
        final filters = (await s.labels())
            .where((l) => l.level == LabelLevel.individual && l.kind == LabelKind.choice && l.options.isNotEmpty)
            .toList();
        return (units: units, teeth: counts, filters: filters);
      },
      builder: (context, store, d) {
        final q = _query.trim().toLowerCase();
        final shown = d.units.where((u) {
          if (q.isNotEmpty && !u.code.toLowerCase().contains(q)) return false;
          for (final e in _filters.entries) {
            if (e.value.isNotEmpty && !e.value.contains(u.labels[e.key])) return false;
          }
          return true;
        }).toList();
        final active = _filters.values.where((f) => f.isNotEmpty).length;
        final header = [
          if (readOnly != null)
            MaterialBanner(
              leading: const Icon(Icons.visibility_outlined),
              content: Text(readOnly),
              actions: const [SizedBox.shrink()],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('units-search'),
              decoration: const InputDecoration(labelText: 'Search by ID', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (!phone || _showFilters)
            for (final l in d.filters)
              Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                SizedBox(width: 110, child: Text(l.name)),
                Expanded(
                  child: SelectChips<String>(
                    values: l.options,
                    label: (v) => v,
                    selected: _filters[l.id] ?? const {},
                    keyPrefix: 'filter-${l.id}',
                    onChanged: (s) => setState(() => _filters[l.id] = s),
                  ),
                ),
              ]),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, phone ? 0 : 8, 16, phone ? 0 : 4),
            child: Row(children: [
              Expanded(
                child: Text('${shown.length} of ${d.units.length} units', style: Theme.of(context).textTheme.bodySmall),
              ),
              if (phone && d.filters.isNotEmpty)
                TextButton.icon(
                  key: const Key('filters'),
                  onPressed: () => setState(() => _showFilters = !_showFilters),
                  icon: Icon(_showFilters ? Icons.expand_less : Icons.filter_list),
                  label: Text(active == 0 ? 'Filters' : 'Filters ($active)'),
                ),
            ]),
          ),
        ];
        final list = d.units.isEmpty
            ? const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No units yet. Tap New entry to record the first tooth.'),
                  ),
                ),
              )
            : SliverPadding(
                padding: const EdgeInsets.only(bottom: 96),
                sliver: SliverList.builder(
                  itemCount: shown.length,
                  itemBuilder: (context, i) {
                    final u = shown[i];
                    final n = d.teeth[u.id] ?? 0;
                    return ListTile(
                      title: Text(u.code),
                      subtitle: Text(
                          '${u.kind == UnitKind.individual ? 'Individual' : 'Isolated tooth'} · $n ${n == 1 ? 'tooth' : 'teeth'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => UnitSheet(unitId: u.id))),
                    );
                  },
                ),
              );
        final top = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: header);
        return phone
            ? CustomScrollView(slivers: [SliverToBoxAdapter(child: top), list])
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                top,
                Expanded(child: CustomScrollView(slivers: [list])),
              ]);
      },
    );
  }
}
