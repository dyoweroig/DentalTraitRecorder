import '../catalog/teeth.dart';

/// Stored score meaning "not observable". Every other score is an int code.
const notObservable = 'NO';

enum LabelLevel { individual, tooth }

enum LabelKind { text, number, choice }

enum UnitKind { individual, isolated }

class LabelDef {
  const LabelDef({
    required this.id,
    required this.name,
    required this.level,
    this.kind = LabelKind.text,
    this.options = const [],
    this.required = false,
  });

  final String id;
  final String name;
  final LabelLevel level;
  final LabelKind kind;
  final List<String> options;
  final bool required;

  LabelDef copyWith({String? name, LabelLevel? level, LabelKind? kind, List<String>? options, bool? required}) =>
      LabelDef(
        id: id,
        name: name ?? this.name,
        level: level ?? this.level,
        kind: kind ?? this.kind,
        options: options ?? this.options,
        required: required ?? this.required,
      );

  Map<String, Object?> toJson() =>
      {'id': id, 'name': name, 'level': level.name, 'kind': kind.name, 'options': options, 'required': required};

  factory LabelDef.fromJson(Map<String, dynamic> j) => LabelDef(
        id: j['id'] as String,
        name: j['name'] as String,
        level: LabelLevel.values.byName(j['level'] as String),
        kind: LabelKind.values.byName((j['kind'] as String?) ?? 'text'),
        options: ((j['options'] as List?) ?? const []).cast<String>(),
        required: (j['required'] as bool?) ?? false,
      );
}

class AbsentTooth {
  const AbsentTooth(this.jaw, this.side, this.type);

  final Jaw jaw;
  final Side side;
  final ToothType type;

  Map<String, String> toJson() => {'jaw': jaw.name, 'side': side.name, 'type': type.name};

  factory AbsentTooth.fromJson(Map<String, dynamic> j) => AbsentTooth(
      Jaw.values.byName(j['jaw'] as String), Side.values.byName(j['side'] as String),
      ToothType.values.byName(j['type'] as String));

  /// `UP4 R`
  String get label => '${toothLabel(jaw, type)} ${switch (side) { Side.right => 'R', Side.left => 'L', Side.unknown => '?' }}';

  @override
  bool operator ==(Object other) => other is AbsentTooth && other.jaw == jaw && other.side == side && other.type == type;

  @override
  int get hashCode => Object.hash(jaw, side, type);
}

class Unit {
  const Unit({
    required this.id,
    required this.kind,
    required this.code,
    this.labels = const {},
    this.scores = const {},
    this.absent = const [],
  });

  final String id;
  final UnitKind kind;

  /// Individual ID or, for an isolated tooth, its inventory number.
  final String code;
  final Map<String, String> labels;

  /// Unit-level trait scores (tori, rocker jaw): int code or [notObservable].
  final Map<String, Object> scores;
  final List<AbsentTooth> absent;

  Unit copyWith({UnitKind? kind, String? code, Map<String, String>? labels, Map<String, Object>? scores,
          List<AbsentTooth>? absent}) =>
      Unit(
        id: id,
        kind: kind ?? this.kind,
        code: code ?? this.code,
        labels: labels ?? this.labels,
        scores: scores ?? this.scores,
        absent: absent ?? this.absent,
      );
}

class Tooth {
  const Tooth({
    required this.id,
    required this.unitId,
    required this.dentition,
    required this.jaw,
    required this.side,
    required this.type,
    this.inventoryNo,
    this.labels = const {},
    this.scores = const {},
    this.createdBy = '',
  });

  final String id;
  final String unitId;
  final Dentition dentition;
  final Jaw jaw;
  final Side side;
  final ToothType type;

  /// Kept when an isolated tooth is moved into an individual.
  final String? inventoryNo;
  final Map<String, String> labels;

  /// trait id → int code or [notObservable].
  final Map<String, Object> scores;
  final String createdBy;

  String get label => toothLabel(jaw, type);

  Tooth copyWith({
    String? unitId,
    Dentition? dentition,
    Jaw? jaw,
    Side? side,
    ToothType? type,
    String? inventoryNo,
    Map<String, String>? labels,
    Map<String, Object>? scores,
  }) =>
      Tooth(
        id: id,
        unitId: unitId ?? this.unitId,
        dentition: dentition ?? this.dentition,
        jaw: jaw ?? this.jaw,
        side: side ?? this.side,
        type: type ?? this.type,
        inventoryNo: inventoryNo ?? this.inventoryNo,
        labels: labels ?? this.labels,
        scores: scores ?? this.scores,
        createdBy: createdBy,
      );
}
