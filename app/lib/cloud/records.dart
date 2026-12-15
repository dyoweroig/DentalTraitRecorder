import '../catalog/teeth.dart';
import '../data/model.dart';

/// A unit or tooth as it travels to and from the team server, with its sync fields.
/// JSON keys match the server columns; `modifiedAt` is the local `updatedAt`.

Map<String, Object> scoresFromJson(Object? j) =>
    ((j as Map?) ?? const {}).map((k, v) => MapEntry(k as String, v is num ? v.toInt() : v as Object));

Map<String, String> _labels(Object? j) => ((j as Map?) ?? const {}).map((k, v) => MapEntry(k as String, '$v'));

DateTime _time(Object? j) => DateTime.parse(j as String).toUtc();

class UnitRecord {
  const UnitRecord({
    required this.unit,
    required this.createdBy,
    required this.createdAt,
    required this.modifiedAt,
    required this.version,
    required this.deleted,
  });

  final Unit unit;
  final String createdBy;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final int version;
  final bool deleted;

  Map<String, Object?> toJson() => {
        'id': unit.id,
        'kind': unit.kind.name,
        'code': unit.code,
        'labels': unit.labels,
        'scores': unit.scores,
        'absent': [for (final a in unit.absent) a.toJson()],
        'created_by': createdBy,
        'created_at': createdAt.toUtc().toIso8601String(),
        'modified_at': modifiedAt.toUtc().toIso8601String(),
        'version': version,
        'deleted': deleted,
      };

  factory UnitRecord.fromJson(Map<String, dynamic> j) => UnitRecord(
        unit: Unit(
          id: j['id'] as String,
          kind: UnitKind.values.byName(j['kind'] as String),
          code: j['code'] as String,
          labels: _labels(j['labels']),
          scores: scoresFromJson(j['scores']),
          absent: [
            for (final a in (j['absent'] as List?) ?? const []) AbsentTooth.fromJson((a as Map).cast<String, dynamic>()),
          ],
        ),
        createdBy: (j['created_by'] as String?) ?? '',
        createdAt: _time(j['created_at']),
        modifiedAt: _time(j['modified_at']),
        version: (j['version'] as num).toInt(),
        deleted: (j['deleted'] as bool?) ?? false,
      );
}

class ToothRecord {
  const ToothRecord({
    required this.tooth,
    required this.createdBy,
    required this.createdAt,
    required this.modifiedAt,
    required this.version,
    required this.deleted,
  });

  final Tooth tooth;
  final String createdBy;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final int version;
  final bool deleted;

  Map<String, Object?> toJson() => {
        'id': tooth.id,
        'unit_id': tooth.unitId,
        'dentition': tooth.dentition.name,
        'jaw': tooth.jaw.name,
        'side': tooth.side.name,
        'type': tooth.type.name,
        'inventory_no': tooth.inventoryNo,
        'labels': tooth.labels,
        'scores': tooth.scores,
        'created_by': createdBy,
        'created_at': createdAt.toUtc().toIso8601String(),
        'modified_at': modifiedAt.toUtc().toIso8601String(),
        'version': version,
        'deleted': deleted,
      };

  factory ToothRecord.fromJson(Map<String, dynamic> j) {
    final createdBy = (j['created_by'] as String?) ?? '';
    return ToothRecord(
      tooth: Tooth(
        id: j['id'] as String,
        unitId: j['unit_id'] as String,
        dentition: Dentition.values.byName(j['dentition'] as String),
        jaw: Jaw.values.byName(j['jaw'] as String),
        side: Side.values.byName(j['side'] as String),
        type: ToothType.values.byName(j['type'] as String),
        inventoryNo: j['inventory_no'] as String?,
        labels: _labels(j['labels']),
        scores: scoresFromJson(j['scores']),
        createdBy: createdBy,
      ),
      createdBy: createdBy,
      createdAt: _time(j['created_at']),
      modifiedAt: _time(j['modified_at']),
      version: (j['version'] as num).toInt(),
      deleted: (j['deleted'] as bool?) ?? false,
    );
  }
}

/// A project's shared settings: name, labels (in order) and active traits.
class ProjectDef {
  const ProjectDef({
    required this.id,
    required this.name,
    required this.labels,
    required this.activeTraits,
    required this.version,
  });

  final String id;
  final String name;
  final List<LabelDef> labels;

  /// Empty = every trait active.
  final Set<String> activeTraits;
  final int version;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'labels': [for (final l in labels) l.toJson()],
        'active_traits': activeTraits.toList()..sort(),
        'version': version,
      };

  factory ProjectDef.fromJson(Map<String, dynamic> j) => ProjectDef(
        id: j['id'] as String,
        name: j['name'] as String,
        labels: [for (final l in (j['labels'] as List?) ?? const []) LabelDef.fromJson((l as Map).cast<String, dynamic>())],
        activeTraits: ((j['active_traits'] as List?) ?? const []).cast<String>().toSet(),
        version: ((j['version'] as num?) ?? 1).toInt(),
      );
}
