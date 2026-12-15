import 'package:flutter/material.dart';

import '../../catalog/teeth.dart';
import '../../data/model.dart';
import '../widgets/select_chips.dart';
import 'label_fields.dart';

/// Step 2: which tooth, and its own labels.
class ToothStep extends StatelessWidget {
  const ToothStep({
    super.key,
    required this.dentition,
    required this.jaw,
    required this.side,
    required this.type,
    required this.labelDefs,
    required this.labels,
    required this.round,
    required this.onDentition,
    required this.onJaw,
    required this.onSide,
    required this.onType,
    required this.onLabels,
  });

  final Dentition dentition;
  final Jaw? jaw;
  final Side? side;
  final ToothType? type;
  final List<LabelDef> labelDefs;
  final Map<String, String> labels;

  /// Changes after each saved tooth so the label fields start empty.
  final int round;
  final ValueChanged<Dentition> onDentition;
  final ValueChanged<Jaw> onJaw;
  final ValueChanged<Side> onSide;
  final ValueChanged<ToothType> onType;
  final ValueChanged<Map<String, String>> onLabels;

  static String _cap(String s) => s[0].toUpperCase() + s.substring(1);

  Widget _chips<T>(String title, List<T> values, String Function(T) label, T? selected, ValueChanged<T> on,
          String prefix) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title),
          const SizedBox(height: 6),
          SelectChips<T>(
            values: values,
            label: label,
            selected: {?selected},
            multi: false,
            keyPrefix: prefix,
            onChanged: (s) {
              if (s.isNotEmpty) on(s.first);
            },
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Tooth', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      _chips<Dentition>('Dentition', Dentition.values, (d) => _cap(d.name), dentition, onDentition, 'dentition'),
      _chips<Jaw>('Jaw', Jaw.values, (j) => _cap(j.name), jaw, onJaw, 'jaw'),
      _chips<Side>('Side', Side.values, (s) => _cap(s.name), side, onSide, 'side'),
      _chips<ToothType>('Tooth type', ToothType.of(dentition), (t) => t.label, type, onType, 'type'),
      if (labelDefs.isNotEmpty)
        LabelFields(key: ValueKey('tooth-labels-$round'), defs: labelDefs, values: labels, onChanged: onLabels),
    ]);
  }
}
