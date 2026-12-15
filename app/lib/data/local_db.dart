import 'package:drift/drift.dart';

part 'local_db.g.dart';

/// One row: the project's name and settings.
class Meta extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get observer => text()();

  /// JSON list of active trait ids; empty list = every trait active.
  TextColumn get activeTraitsJson => text().withDefault(const Constant('[]'))();

  // v2: team server link. cloudId null = local project.
  TextColumn get cloudId => text().nullable()();
  TextColumn get serverUrl => text().nullable()();
  TextColumn get lastPull => text().nullable()();
  IntColumn get defVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LabelRow')
class LabelDefs extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get level => text()(); // individual | tooth
  TextColumn get kind => text()(); // text | number | choice
  TextColumn get optionsJson => text().withDefault(const Constant('[]'))();
  BoolColumn get required => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UnitRow')
class Units extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // individual | isolated
  TextColumn get code => text()();
  TextColumn get labelsJson => text().withDefault(const Constant('{}'))();
  TextColumn get scoresJson => text().withDefault(const Constant('{}'))();
  TextColumn get absentJson => text().withDefault(const Constant('[]'))();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  // v2: local revision (the server's version once synced), 'synced' | 'pending', and the server version
  // a pending edit started from (0 = never uploaded).
  IntColumn get version => integer().withDefault(const Constant(0))();
  TextColumn get syncState => text().withDefault(const Constant('synced'))();
  IntColumn get baseVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ToothRow')
class Teeth extends Table {
  TextColumn get id => text()();
  TextColumn get unitId => text()();
  TextColumn get dentition => text()();
  TextColumn get jaw => text()();
  TextColumn get side => text()();
  TextColumn get type => text()();
  TextColumn get inventoryNo => text().nullable()();
  TextColumn get labelsJson => text().withDefault(const Constant('{}'))();
  TextColumn get scoresJson => text().withDefault(const Constant('{}'))();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  // v2: local revision (the server's version once synced), 'synced' | 'pending', and the server version
  // a pending edit started from (0 = never uploaded).
  IntColumn get version => integer().withDefault(const Constant(0))();
  TextColumn get syncState => text().withDefault(const Constant('synced'))();
  IntColumn get baseVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// v2: a server version that clashed with this device's copy, waiting for the user.
/// kind 'unit' | 'tooth'; reason 'edited' | 'code_taken' | 'deleted'.
@DataClassName('ConflictRow')
class Conflicts extends Table {
  TextColumn get kind => text()();
  TextColumn get rowId => text()();
  TextColumn get reason => text()();
  TextColumn get serverJson => text()();

  @override
  Set<Column> get primaryKey => {kind, rowId};
}

@DriftDatabase(tables: [Meta, LabelDefs, Units, Teeth, Conflicts])
class LocalDb extends _$LocalDb {
  LocalDb(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            for (final c in [meta.cloudId, meta.serverUrl, meta.lastPull, meta.defVersion]) {
              await m.addColumn(meta, c);
            }
            for (final c in [units.version, units.syncState, units.baseVersion]) {
              await m.addColumn(units, c);
            }
            for (final c in [teeth.version, teeth.syncState, teeth.baseVersion]) {
              await m.addColumn(teeth, c);
            }
            await m.createTable(conflicts);
          }
        },
      );
}
