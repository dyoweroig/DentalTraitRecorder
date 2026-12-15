import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'teeth.dart';

/// One grade of a trait's scale. [code] is what the app stores and the Excel file holds.
class Grade {
  const Grade({required this.grade, required this.code, required this.label, required this.definition, required this.svg});

  final String grade;
  final int code;
  final String label;
  final String definition;
  final String svg;
}

enum TraitLevel { tooth, individual }

class Trait {
  const Trait({
    required this.id,
    required this.name,
    required this.group,
    required this.view,
    required this.source,
    required this.bookBreakpoint,
    required this.note,
    required this.level,
    required this.applies,
    required this.keyTeeth,
    required this.nominal,
    required this.renumbered,
    required this.irish2020,
    required this.grades,
  });

  final String id;
  final String name;
  final String group;
  final String view;
  final String source;
  final String bookBreakpoint;
  final String? note;
  final TraitLevel level;

  /// Tooth labels it is scored on, e.g. `UI1`.
  final List<String> applies;
  final List<String> keyTeeth;
  final bool nominal;
  final bool renumbered;

  /// Irish et al. 2020 present codes per key tooth (empty when they give none).
  final Map<String, List<int>> irish2020;
  final List<Grade> grades;

  int get maxCode => grades.map((g) => g.code).reduce((a, b) => a > b ? a : b);

  Grade? gradeFor(int code) {
    for (final g in grades) {
      if (g.code == code) return g;
    }
    return null;
  }

  factory Trait.fromJson(Map<String, dynamic> j) => Trait(
        id: j['id'] as String,
        name: j['name'] as String,
        group: j['group'] as String,
        view: j['view'] as String,
        source: j['source'] as String,
        bookBreakpoint: j['breakpoint'] as String,
        note: j['note'] as String?,
        level: j['level'] == 'individual' ? TraitLevel.individual : TraitLevel.tooth,
        applies: (j['applies'] as List).cast<String>(),
        keyTeeth: (j['key_teeth'] as List).cast<String>(),
        nominal: j['nominal'] as bool,
        renumbered: j['renumbered'] as bool,
        irish2020: (j['irish2020_codes'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as List).cast<int>())),
        grades: [
          for (final g in j['grades'] as List)
            Grade(
              grade: g['grade'] as String,
              code: g['code'] as int,
              label: g['label'] as String,
              definition: g['definition'] as String,
              svg: g['svg'] as String,
            ),
        ],
      );
}

class Catalog {
  Catalog.fromJson(String json)
      : traits = [for (final t in jsonDecode(json) as List) Trait.fromJson(t as Map<String, dynamic>)];

  final List<Trait> traits;

  late final Map<String, Trait> _byId = {for (final t in traits) t.id: t};

  Trait byId(String id) => _byId[id] ?? (throw ArgumentError('Unknown trait $id'));

  /// Traits scored on this tooth. Jaw unknown: those of either jaw. Deciduous: none.
  List<Trait> traitsFor(Dentition d, Jaw j, ToothType t) {
    if (d == Dentition.deciduous || t.deciduous) return const [];
    final labels = j == Jaw.unknown
        ? {toothLabel(Jaw.upper, t), toothLabel(Jaw.lower, t)}
        : {toothLabel(j, t)};
    return traits.where((x) => x.applies.any(labels.contains)).toList();
  }

  List<Trait> get individualTraits => traits.where((t) => t.level == TraitLevel.individual).toList();

  bool bothJaws(Trait t) => t.applies.any((a) => a.startsWith('U')) && t.applies.any((a) => a.startsWith('L'));
}

final catalogProvider = FutureProvider<Catalog>(
  (ref) async => Catalog.fromJson(await rootBundle.loadString('assets/traits/traits.json')),
);
