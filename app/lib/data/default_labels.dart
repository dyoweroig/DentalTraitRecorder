import 'model.dart';

/// Labels offered when a project is created. Ids are fixed so projects stay comparable.
List<LabelDef> defaultLabels() => const [
      LabelDef(id: 'site', name: 'Site', level: LabelLevel.individual),
      LabelDef(id: 'context', name: 'Context / burial', level: LabelLevel.individual),
      LabelDef(id: 'period', name: 'Period', level: LabelLevel.individual),
      LabelDef(id: 'collection', name: 'Collection', level: LabelLevel.individual),
      LabelDef(
          id: 'sex',
          name: 'Sex',
          level: LabelLevel.individual,
          kind: LabelKind.choice,
          options: ['F', 'M', 'Probable F', 'Probable M', 'Indeterminate']),
      LabelDef(id: 'age_group', name: 'Age group', level: LabelLevel.individual, kind: LabelKind.choice, options: [
        'Infant',
        'Child',
        'Adolescent',
        'Young adult',
        'Middle adult',
        'Old adult',
        'Adult indet.',
        'Indeterminate',
      ]),
      LabelDef(
          id: 'wear',
          name: 'Wear',
          level: LabelLevel.tooth,
          kind: LabelKind.choice,
          options: ['1', '2', '3', '4', '5', '6', '7', '8']),
      LabelDef(
          id: 'preservation',
          name: 'Preservation',
          level: LabelLevel.tooth,
          kind: LabelKind.choice,
          options: ['Complete', 'Partial', 'Fragment']),
      LabelDef(id: 'notes', name: 'Notes', level: LabelLevel.tooth),
    ];
