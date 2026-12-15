import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../catalog/catalog.dart';
import '../../data/model.dart';
import '../trait_info.dart';

const jawUnknownText = 'Jaw unknown: this score will not count in individual totals.';

/// A trait with its grade illustrations in a row. Tap a grade to choose it (tap again to clear),
/// or Not observable. ⓘ opens the full information panel.
class TraitRow extends StatelessWidget {
  const TraitRow({
    super.key,
    required this.trait,
    this.value,
    required this.onChanged,
    this.jawUnknownWarning = false,
  });

  final Trait trait;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool jawUnknownWarning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = trait;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(t.name, style: Theme.of(context).textTheme.titleSmall)),
          IconButton(
            key: Key('info-${t.id}'),
            tooltip: 'About ${t.name}',
            icon: const Icon(Icons.info_outline),
            onPressed: () async {
              final picked = await showTraitInfo(context, t, current: value);
              if (picked != null) onChanged(picked);
            },
          ),
        ]),
        if (jawUnknownWarning)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(jawUnknownText, style: TextStyle(color: scheme.error, fontSize: 12)),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final g in t.grades)
              _GradeTile(
                key: Key('grade-${t.id}-${g.code}'),
                grade: g,
                selected: value == g.code,
                onTap: () => onChanged(value == g.code ? null : g.code),
              ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: value == notObservable
                  ? FilledButton(key: Key('no-${t.id}'), onPressed: () => onChanged(null), child: const Text('Not observable'))
                  : OutlinedButton(
                      key: Key('no-${t.id}'),
                      onPressed: () => onChanged(notObservable),
                      child: const Text('Not observable')),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _GradeTile extends StatelessWidget {
  const _GradeTile({super.key, required this.grade, required this.selected, required this.onTap});

  final Grade grade;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: selected ? scheme.primary.withValues(alpha: 0.12) : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Tooltip(
            message: grade.definition,
            waitDuration: const Duration(milliseconds: 600),
            child: SizedBox(
              width: 76,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Column(children: [
                  SvgPicture.asset(grade.svg, height: 64),
                  const SizedBox(height: 2),
                  Text(grade.label,
                      style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w700 : FontWeight.w400),
                      overflow: TextOverflow.ellipsis),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
