// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $MetaTable extends Meta with TableInfo<$MetaTable, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observerMeta = const VerificationMeta(
    'observer',
  );
  @override
  late final GeneratedColumn<String> observer = GeneratedColumn<String>(
    'observer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeTraitsJsonMeta = const VerificationMeta(
    'activeTraitsJson',
  );
  @override
  late final GeneratedColumn<String> activeTraitsJson = GeneratedColumn<String>(
    'active_traits_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _cloudIdMeta = const VerificationMeta(
    'cloudId',
  );
  @override
  late final GeneratedColumn<String> cloudId = GeneratedColumn<String>(
    'cloud_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverUrlMeta = const VerificationMeta(
    'serverUrl',
  );
  @override
  late final GeneratedColumn<String> serverUrl = GeneratedColumn<String>(
    'server_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPullMeta = const VerificationMeta(
    'lastPull',
  );
  @override
  late final GeneratedColumn<String> lastPull = GeneratedColumn<String>(
    'last_pull',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defVersionMeta = const VerificationMeta(
    'defVersion',
  );
  @override
  late final GeneratedColumn<int> defVersion = GeneratedColumn<int>(
    'def_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    observer,
    activeTraitsJson,
    cloudId,
    serverUrl,
    lastPull,
    defVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('observer')) {
      context.handle(
        _observerMeta,
        observer.isAcceptableOrUnknown(data['observer']!, _observerMeta),
      );
    } else if (isInserting) {
      context.missing(_observerMeta);
    }
    if (data.containsKey('active_traits_json')) {
      context.handle(
        _activeTraitsJsonMeta,
        activeTraitsJson.isAcceptableOrUnknown(
          data['active_traits_json']!,
          _activeTraitsJsonMeta,
        ),
      );
    }
    if (data.containsKey('cloud_id')) {
      context.handle(
        _cloudIdMeta,
        cloudId.isAcceptableOrUnknown(data['cloud_id']!, _cloudIdMeta),
      );
    }
    if (data.containsKey('server_url')) {
      context.handle(
        _serverUrlMeta,
        serverUrl.isAcceptableOrUnknown(data['server_url']!, _serverUrlMeta),
      );
    }
    if (data.containsKey('last_pull')) {
      context.handle(
        _lastPullMeta,
        lastPull.isAcceptableOrUnknown(data['last_pull']!, _lastPullMeta),
      );
    }
    if (data.containsKey('def_version')) {
      context.handle(
        _defVersionMeta,
        defVersion.isAcceptableOrUnknown(data['def_version']!, _defVersionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      observer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observer'],
      )!,
      activeTraitsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_traits_json'],
      )!,
      cloudId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloud_id'],
      ),
      serverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_url'],
      ),
      lastPull: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_pull'],
      ),
      defVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}def_version'],
      )!,
    );
  }

  @override
  $MetaTable createAlias(String alias) {
    return $MetaTable(attachedDatabase, alias);
  }
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String id;
  final String name;
  final String observer;

  /// JSON list of active trait ids; empty list = every trait active.
  final String activeTraitsJson;
  final String? cloudId;
  final String? serverUrl;
  final String? lastPull;
  final int defVersion;
  const MetaData({
    required this.id,
    required this.name,
    required this.observer,
    required this.activeTraitsJson,
    this.cloudId,
    this.serverUrl,
    this.lastPull,
    required this.defVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['observer'] = Variable<String>(observer);
    map['active_traits_json'] = Variable<String>(activeTraitsJson);
    if (!nullToAbsent || cloudId != null) {
      map['cloud_id'] = Variable<String>(cloudId);
    }
    if (!nullToAbsent || serverUrl != null) {
      map['server_url'] = Variable<String>(serverUrl);
    }
    if (!nullToAbsent || lastPull != null) {
      map['last_pull'] = Variable<String>(lastPull);
    }
    map['def_version'] = Variable<int>(defVersion);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(
      id: Value(id),
      name: Value(name),
      observer: Value(observer),
      activeTraitsJson: Value(activeTraitsJson),
      cloudId: cloudId == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudId),
      serverUrl: serverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(serverUrl),
      lastPull: lastPull == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPull),
      defVersion: Value(defVersion),
    );
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      observer: serializer.fromJson<String>(json['observer']),
      activeTraitsJson: serializer.fromJson<String>(json['activeTraitsJson']),
      cloudId: serializer.fromJson<String?>(json['cloudId']),
      serverUrl: serializer.fromJson<String?>(json['serverUrl']),
      lastPull: serializer.fromJson<String?>(json['lastPull']),
      defVersion: serializer.fromJson<int>(json['defVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'observer': serializer.toJson<String>(observer),
      'activeTraitsJson': serializer.toJson<String>(activeTraitsJson),
      'cloudId': serializer.toJson<String?>(cloudId),
      'serverUrl': serializer.toJson<String?>(serverUrl),
      'lastPull': serializer.toJson<String?>(lastPull),
      'defVersion': serializer.toJson<int>(defVersion),
    };
  }

  MetaData copyWith({
    String? id,
    String? name,
    String? observer,
    String? activeTraitsJson,
    Value<String?> cloudId = const Value.absent(),
    Value<String?> serverUrl = const Value.absent(),
    Value<String?> lastPull = const Value.absent(),
    int? defVersion,
  }) => MetaData(
    id: id ?? this.id,
    name: name ?? this.name,
    observer: observer ?? this.observer,
    activeTraitsJson: activeTraitsJson ?? this.activeTraitsJson,
    cloudId: cloudId.present ? cloudId.value : this.cloudId,
    serverUrl: serverUrl.present ? serverUrl.value : this.serverUrl,
    lastPull: lastPull.present ? lastPull.value : this.lastPull,
    defVersion: defVersion ?? this.defVersion,
  );
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      observer: data.observer.present ? data.observer.value : this.observer,
      activeTraitsJson: data.activeTraitsJson.present
          ? data.activeTraitsJson.value
          : this.activeTraitsJson,
      cloudId: data.cloudId.present ? data.cloudId.value : this.cloudId,
      serverUrl: data.serverUrl.present ? data.serverUrl.value : this.serverUrl,
      lastPull: data.lastPull.present ? data.lastPull.value : this.lastPull,
      defVersion: data.defVersion.present
          ? data.defVersion.value
          : this.defVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('observer: $observer, ')
          ..write('activeTraitsJson: $activeTraitsJson, ')
          ..write('cloudId: $cloudId, ')
          ..write('serverUrl: $serverUrl, ')
          ..write('lastPull: $lastPull, ')
          ..write('defVersion: $defVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    observer,
    activeTraitsJson,
    cloudId,
    serverUrl,
    lastPull,
    defVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaData &&
          other.id == this.id &&
          other.name == this.name &&
          other.observer == this.observer &&
          other.activeTraitsJson == this.activeTraitsJson &&
          other.cloudId == this.cloudId &&
          other.serverUrl == this.serverUrl &&
          other.lastPull == this.lastPull &&
          other.defVersion == this.defVersion);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> observer;
  final Value<String> activeTraitsJson;
  final Value<String?> cloudId;
  final Value<String?> serverUrl;
  final Value<String?> lastPull;
  final Value<int> defVersion;
  final Value<int> rowid;
  const MetaCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.observer = const Value.absent(),
    this.activeTraitsJson = const Value.absent(),
    this.cloudId = const Value.absent(),
    this.serverUrl = const Value.absent(),
    this.lastPull = const Value.absent(),
    this.defVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String id,
    required String name,
    required String observer,
    this.activeTraitsJson = const Value.absent(),
    this.cloudId = const Value.absent(),
    this.serverUrl = const Value.absent(),
    this.lastPull = const Value.absent(),
    this.defVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       observer = Value(observer);
  static Insertable<MetaData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? observer,
    Expression<String>? activeTraitsJson,
    Expression<String>? cloudId,
    Expression<String>? serverUrl,
    Expression<String>? lastPull,
    Expression<int>? defVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (observer != null) 'observer': observer,
      if (activeTraitsJson != null) 'active_traits_json': activeTraitsJson,
      if (cloudId != null) 'cloud_id': cloudId,
      if (serverUrl != null) 'server_url': serverUrl,
      if (lastPull != null) 'last_pull': lastPull,
      if (defVersion != null) 'def_version': defVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? observer,
    Value<String>? activeTraitsJson,
    Value<String?>? cloudId,
    Value<String?>? serverUrl,
    Value<String?>? lastPull,
    Value<int>? defVersion,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      observer: observer ?? this.observer,
      activeTraitsJson: activeTraitsJson ?? this.activeTraitsJson,
      cloudId: cloudId ?? this.cloudId,
      serverUrl: serverUrl ?? this.serverUrl,
      lastPull: lastPull ?? this.lastPull,
      defVersion: defVersion ?? this.defVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (observer.present) {
      map['observer'] = Variable<String>(observer.value);
    }
    if (activeTraitsJson.present) {
      map['active_traits_json'] = Variable<String>(activeTraitsJson.value);
    }
    if (cloudId.present) {
      map['cloud_id'] = Variable<String>(cloudId.value);
    }
    if (serverUrl.present) {
      map['server_url'] = Variable<String>(serverUrl.value);
    }
    if (lastPull.present) {
      map['last_pull'] = Variable<String>(lastPull.value);
    }
    if (defVersion.present) {
      map['def_version'] = Variable<int>(defVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('observer: $observer, ')
          ..write('activeTraitsJson: $activeTraitsJson, ')
          ..write('cloudId: $cloudId, ')
          ..write('serverUrl: $serverUrl, ')
          ..write('lastPull: $lastPull, ')
          ..write('defVersion: $defVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LabelDefsTable extends LabelDefs
    with TableInfo<$LabelDefsTable, LabelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabelDefsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _optionsJsonMeta = const VerificationMeta(
    'optionsJson',
  );
  @override
  late final GeneratedColumn<String> optionsJson = GeneratedColumn<String>(
    'options_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _requiredMeta = const VerificationMeta(
    'required',
  );
  @override
  late final GeneratedColumn<bool> required = GeneratedColumn<bool>(
    'required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("required" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    level,
    kind,
    optionsJson,
    required,
    sortOrder,
    updatedAt,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'label_defs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('options_json')) {
      context.handle(
        _optionsJsonMeta,
        optionsJson.isAcceptableOrUnknown(
          data['options_json']!,
          _optionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('required')) {
      context.handle(
        _requiredMeta,
        required.isAcceptableOrUnknown(data['required']!, _requiredMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LabelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      optionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options_json'],
      )!,
      required: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}required'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $LabelDefsTable createAlias(String alias) {
    return $LabelDefsTable(attachedDatabase, alias);
  }
}

class LabelRow extends DataClass implements Insertable<LabelRow> {
  final String id;
  final String name;
  final String level;
  final String kind;
  final String optionsJson;
  final bool required;
  final int sortOrder;
  final DateTime updatedAt;
  final bool deleted;
  const LabelRow({
    required this.id,
    required this.name,
    required this.level,
    required this.kind,
    required this.optionsJson,
    required this.required,
    required this.sortOrder,
    required this.updatedAt,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['level'] = Variable<String>(level);
    map['kind'] = Variable<String>(kind);
    map['options_json'] = Variable<String>(optionsJson);
    map['required'] = Variable<bool>(required);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  LabelDefsCompanion toCompanion(bool nullToAbsent) {
    return LabelDefsCompanion(
      id: Value(id),
      name: Value(name),
      level: Value(level),
      kind: Value(kind),
      optionsJson: Value(optionsJson),
      required: Value(required),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
    );
  }

  factory LabelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabelRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      level: serializer.fromJson<String>(json['level']),
      kind: serializer.fromJson<String>(json['kind']),
      optionsJson: serializer.fromJson<String>(json['optionsJson']),
      required: serializer.fromJson<bool>(json['required']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'level': serializer.toJson<String>(level),
      'kind': serializer.toJson<String>(kind),
      'optionsJson': serializer.toJson<String>(optionsJson),
      'required': serializer.toJson<bool>(required),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  LabelRow copyWith({
    String? id,
    String? name,
    String? level,
    String? kind,
    String? optionsJson,
    bool? required,
    int? sortOrder,
    DateTime? updatedAt,
    bool? deleted,
  }) => LabelRow(
    id: id ?? this.id,
    name: name ?? this.name,
    level: level ?? this.level,
    kind: kind ?? this.kind,
    optionsJson: optionsJson ?? this.optionsJson,
    required: required ?? this.required,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
  );
  LabelRow copyWithCompanion(LabelDefsCompanion data) {
    return LabelRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      level: data.level.present ? data.level.value : this.level,
      kind: data.kind.present ? data.kind.value : this.kind,
      optionsJson: data.optionsJson.present
          ? data.optionsJson.value
          : this.optionsJson,
      required: data.required.present ? data.required.value : this.required,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabelRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('level: $level, ')
          ..write('kind: $kind, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('required: $required, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    level,
    kind,
    optionsJson,
    required,
    sortOrder,
    updatedAt,
    deleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabelRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.level == this.level &&
          other.kind == this.kind &&
          other.optionsJson == this.optionsJson &&
          other.required == this.required &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted);
}

class LabelDefsCompanion extends UpdateCompanion<LabelRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> level;
  final Value<String> kind;
  final Value<String> optionsJson;
  final Value<bool> required;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<int> rowid;
  const LabelDefsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.level = const Value.absent(),
    this.kind = const Value.absent(),
    this.optionsJson = const Value.absent(),
    this.required = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabelDefsCompanion.insert({
    required String id,
    required String name,
    required String level,
    required String kind,
    this.optionsJson = const Value.absent(),
    this.required = const Value.absent(),
    required int sortOrder,
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       level = Value(level),
       kind = Value(kind),
       sortOrder = Value(sortOrder),
       updatedAt = Value(updatedAt);
  static Insertable<LabelRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? level,
    Expression<String>? kind,
    Expression<String>? optionsJson,
    Expression<bool>? required,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (level != null) 'level': level,
      if (kind != null) 'kind': kind,
      if (optionsJson != null) 'options_json': optionsJson,
      if (required != null) 'required': required,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabelDefsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? level,
    Value<String>? kind,
    Value<String>? optionsJson,
    Value<bool>? required,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return LabelDefsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      kind: kind ?? this.kind,
      optionsJson: optionsJson ?? this.optionsJson,
      required: required ?? this.required,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (optionsJson.present) {
      map['options_json'] = Variable<String>(optionsJson.value);
    }
    if (required.present) {
      map['required'] = Variable<bool>(required.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabelDefsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('level: $level, ')
          ..write('kind: $kind, ')
          ..write('optionsJson: $optionsJson, ')
          ..write('required: $required, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitsTable extends Units with TableInfo<$UnitsTable, UnitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelsJsonMeta = const VerificationMeta(
    'labelsJson',
  );
  @override
  late final GeneratedColumn<String> labelsJson = GeneratedColumn<String>(
    'labels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _scoresJsonMeta = const VerificationMeta(
    'scoresJson',
  );
  @override
  late final GeneratedColumn<String> scoresJson = GeneratedColumn<String>(
    'scores_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _absentJsonMeta = const VerificationMeta(
    'absentJson',
  );
  @override
  late final GeneratedColumn<String> absentJson = GeneratedColumn<String>(
    'absent_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    code,
    labelsJson,
    scoresJson,
    absentJson,
    createdBy,
    createdAt,
    updatedAt,
    deleted,
    version,
    syncState,
    baseVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'units';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('labels_json')) {
      context.handle(
        _labelsJsonMeta,
        labelsJson.isAcceptableOrUnknown(data['labels_json']!, _labelsJsonMeta),
      );
    }
    if (data.containsKey('scores_json')) {
      context.handle(
        _scoresJsonMeta,
        scoresJson.isAcceptableOrUnknown(data['scores_json']!, _scoresJsonMeta),
      );
    }
    if (data.containsKey('absent_json')) {
      context.handle(
        _absentJsonMeta,
        absentJson.isAcceptableOrUnknown(data['absent_json']!, _absentJsonMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UnitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      labelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels_json'],
      )!,
      scoresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scores_json'],
      )!,
      absentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}absent_json'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      )!,
    );
  }

  @override
  $UnitsTable createAlias(String alias) {
    return $UnitsTable(attachedDatabase, alias);
  }
}

class UnitRow extends DataClass implements Insertable<UnitRow> {
  final String id;
  final String kind;
  final String code;
  final String labelsJson;
  final String scoresJson;
  final String absentJson;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final int version;
  final String syncState;
  final int baseVersion;
  const UnitRow({
    required this.id,
    required this.kind,
    required this.code,
    required this.labelsJson,
    required this.scoresJson,
    required this.absentJson,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.version,
    required this.syncState,
    required this.baseVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['code'] = Variable<String>(code);
    map['labels_json'] = Variable<String>(labelsJson);
    map['scores_json'] = Variable<String>(scoresJson);
    map['absent_json'] = Variable<String>(absentJson);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['base_version'] = Variable<int>(baseVersion);
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      kind: Value(kind),
      code: Value(code),
      labelsJson: Value(labelsJson),
      scoresJson: Value(scoresJson),
      absentJson: Value(absentJson),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      version: Value(version),
      syncState: Value(syncState),
      baseVersion: Value(baseVersion),
    );
  }

  factory UnitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnitRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      code: serializer.fromJson<String>(json['code']),
      labelsJson: serializer.fromJson<String>(json['labelsJson']),
      scoresJson: serializer.fromJson<String>(json['scoresJson']),
      absentJson: serializer.fromJson<String>(json['absentJson']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'code': serializer.toJson<String>(code),
      'labelsJson': serializer.toJson<String>(labelsJson),
      'scoresJson': serializer.toJson<String>(scoresJson),
      'absentJson': serializer.toJson<String>(absentJson),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'baseVersion': serializer.toJson<int>(baseVersion),
    };
  }

  UnitRow copyWith({
    String? id,
    String? kind,
    String? code,
    String? labelsJson,
    String? scoresJson,
    String? absentJson,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    int? version,
    String? syncState,
    int? baseVersion,
  }) => UnitRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    code: code ?? this.code,
    labelsJson: labelsJson ?? this.labelsJson,
    scoresJson: scoresJson ?? this.scoresJson,
    absentJson: absentJson ?? this.absentJson,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    version: version ?? this.version,
    syncState: syncState ?? this.syncState,
    baseVersion: baseVersion ?? this.baseVersion,
  );
  UnitRow copyWithCompanion(UnitsCompanion data) {
    return UnitRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      code: data.code.present ? data.code.value : this.code,
      labelsJson: data.labelsJson.present
          ? data.labelsJson.value
          : this.labelsJson,
      scoresJson: data.scoresJson.present
          ? data.scoresJson.value
          : this.scoresJson,
      absentJson: data.absentJson.present
          ? data.absentJson.value
          : this.absentJson,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnitRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('code: $code, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('scoresJson: $scoresJson, ')
          ..write('absentJson: $absentJson, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('baseVersion: $baseVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    code,
    labelsJson,
    scoresJson,
    absentJson,
    createdBy,
    createdAt,
    updatedAt,
    deleted,
    version,
    syncState,
    baseVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnitRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.code == this.code &&
          other.labelsJson == this.labelsJson &&
          other.scoresJson == this.scoresJson &&
          other.absentJson == this.absentJson &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.baseVersion == this.baseVersion);
}

class UnitsCompanion extends UpdateCompanion<UnitRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> code;
  final Value<String> labelsJson;
  final Value<String> scoresJson;
  final Value<String> absentJson;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<int> version;
  final Value<String> syncState;
  final Value<int> baseVersion;
  final Value<int> rowid;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.code = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.scoresJson = const Value.absent(),
    this.absentJson = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitsCompanion.insert({
    required String id,
    required String kind,
    required String code,
    this.labelsJson = const Value.absent(),
    this.scoresJson = const Value.absent(),
    this.absentJson = const Value.absent(),
    required String createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       code = Value(code),
       createdBy = Value(createdBy),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UnitRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? code,
    Expression<String>? labelsJson,
    Expression<String>? scoresJson,
    Expression<String>? absentJson,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<int>? baseVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (code != null) 'code': code,
      if (labelsJson != null) 'labels_json': labelsJson,
      if (scoresJson != null) 'scores_json': scoresJson,
      if (absentJson != null) 'absent_json': absentJson,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (baseVersion != null) 'base_version': baseVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? code,
    Value<String>? labelsJson,
    Value<String>? scoresJson,
    Value<String>? absentJson,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<int>? version,
    Value<String>? syncState,
    Value<int>? baseVersion,
    Value<int>? rowid,
  }) {
    return UnitsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      code: code ?? this.code,
      labelsJson: labelsJson ?? this.labelsJson,
      scoresJson: scoresJson ?? this.scoresJson,
      absentJson: absentJson ?? this.absentJson,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      baseVersion: baseVersion ?? this.baseVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (labelsJson.present) {
      map['labels_json'] = Variable<String>(labelsJson.value);
    }
    if (scoresJson.present) {
      map['scores_json'] = Variable<String>(scoresJson.value);
    }
    if (absentJson.present) {
      map['absent_json'] = Variable<String>(absentJson.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('code: $code, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('scoresJson: $scoresJson, ')
          ..write('absentJson: $absentJson, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TeethTable extends Teeth with TableInfo<$TeethTable, ToothRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeethTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dentitionMeta = const VerificationMeta(
    'dentition',
  );
  @override
  late final GeneratedColumn<String> dentition = GeneratedColumn<String>(
    'dentition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jawMeta = const VerificationMeta('jaw');
  @override
  late final GeneratedColumn<String> jaw = GeneratedColumn<String>(
    'jaw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inventoryNoMeta = const VerificationMeta(
    'inventoryNo',
  );
  @override
  late final GeneratedColumn<String> inventoryNo = GeneratedColumn<String>(
    'inventory_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelsJsonMeta = const VerificationMeta(
    'labelsJson',
  );
  @override
  late final GeneratedColumn<String> labelsJson = GeneratedColumn<String>(
    'labels_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _scoresJsonMeta = const VerificationMeta(
    'scoresJson',
  );
  @override
  late final GeneratedColumn<String> scoresJson = GeneratedColumn<String>(
    'scores_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    unitId,
    dentition,
    jaw,
    side,
    type,
    inventoryNo,
    labelsJson,
    scoresJson,
    createdBy,
    createdAt,
    updatedAt,
    deleted,
    version,
    syncState,
    baseVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teeth';
  @override
  VerificationContext validateIntegrity(
    Insertable<ToothRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('dentition')) {
      context.handle(
        _dentitionMeta,
        dentition.isAcceptableOrUnknown(data['dentition']!, _dentitionMeta),
      );
    } else if (isInserting) {
      context.missing(_dentitionMeta);
    }
    if (data.containsKey('jaw')) {
      context.handle(
        _jawMeta,
        jaw.isAcceptableOrUnknown(data['jaw']!, _jawMeta),
      );
    } else if (isInserting) {
      context.missing(_jawMeta);
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('inventory_no')) {
      context.handle(
        _inventoryNoMeta,
        inventoryNo.isAcceptableOrUnknown(
          data['inventory_no']!,
          _inventoryNoMeta,
        ),
      );
    }
    if (data.containsKey('labels_json')) {
      context.handle(
        _labelsJsonMeta,
        labelsJson.isAcceptableOrUnknown(data['labels_json']!, _labelsJsonMeta),
      );
    }
    if (data.containsKey('scores_json')) {
      context.handle(
        _scoresJsonMeta,
        scoresJson.isAcceptableOrUnknown(data['scores_json']!, _scoresJsonMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ToothRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ToothRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      dentition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dentition'],
      )!,
      jaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jaw'],
      )!,
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      inventoryNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inventory_no'],
      ),
      labelsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}labels_json'],
      )!,
      scoresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scores_json'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      )!,
    );
  }

  @override
  $TeethTable createAlias(String alias) {
    return $TeethTable(attachedDatabase, alias);
  }
}

class ToothRow extends DataClass implements Insertable<ToothRow> {
  final String id;
  final String unitId;
  final String dentition;
  final String jaw;
  final String side;
  final String type;
  final String? inventoryNo;
  final String labelsJson;
  final String scoresJson;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final int version;
  final String syncState;
  final int baseVersion;
  const ToothRow({
    required this.id,
    required this.unitId,
    required this.dentition,
    required this.jaw,
    required this.side,
    required this.type,
    this.inventoryNo,
    required this.labelsJson,
    required this.scoresJson,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.version,
    required this.syncState,
    required this.baseVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unit_id'] = Variable<String>(unitId);
    map['dentition'] = Variable<String>(dentition);
    map['jaw'] = Variable<String>(jaw);
    map['side'] = Variable<String>(side);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || inventoryNo != null) {
      map['inventory_no'] = Variable<String>(inventoryNo);
    }
    map['labels_json'] = Variable<String>(labelsJson);
    map['scores_json'] = Variable<String>(scoresJson);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['version'] = Variable<int>(version);
    map['sync_state'] = Variable<String>(syncState);
    map['base_version'] = Variable<int>(baseVersion);
    return map;
  }

  TeethCompanion toCompanion(bool nullToAbsent) {
    return TeethCompanion(
      id: Value(id),
      unitId: Value(unitId),
      dentition: Value(dentition),
      jaw: Value(jaw),
      side: Value(side),
      type: Value(type),
      inventoryNo: inventoryNo == null && nullToAbsent
          ? const Value.absent()
          : Value(inventoryNo),
      labelsJson: Value(labelsJson),
      scoresJson: Value(scoresJson),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      version: Value(version),
      syncState: Value(syncState),
      baseVersion: Value(baseVersion),
    );
  }

  factory ToothRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ToothRow(
      id: serializer.fromJson<String>(json['id']),
      unitId: serializer.fromJson<String>(json['unitId']),
      dentition: serializer.fromJson<String>(json['dentition']),
      jaw: serializer.fromJson<String>(json['jaw']),
      side: serializer.fromJson<String>(json['side']),
      type: serializer.fromJson<String>(json['type']),
      inventoryNo: serializer.fromJson<String?>(json['inventoryNo']),
      labelsJson: serializer.fromJson<String>(json['labelsJson']),
      scoresJson: serializer.fromJson<String>(json['scoresJson']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      version: serializer.fromJson<int>(json['version']),
      syncState: serializer.fromJson<String>(json['syncState']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unitId': serializer.toJson<String>(unitId),
      'dentition': serializer.toJson<String>(dentition),
      'jaw': serializer.toJson<String>(jaw),
      'side': serializer.toJson<String>(side),
      'type': serializer.toJson<String>(type),
      'inventoryNo': serializer.toJson<String?>(inventoryNo),
      'labelsJson': serializer.toJson<String>(labelsJson),
      'scoresJson': serializer.toJson<String>(scoresJson),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'version': serializer.toJson<int>(version),
      'syncState': serializer.toJson<String>(syncState),
      'baseVersion': serializer.toJson<int>(baseVersion),
    };
  }

  ToothRow copyWith({
    String? id,
    String? unitId,
    String? dentition,
    String? jaw,
    String? side,
    String? type,
    Value<String?> inventoryNo = const Value.absent(),
    String? labelsJson,
    String? scoresJson,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    int? version,
    String? syncState,
    int? baseVersion,
  }) => ToothRow(
    id: id ?? this.id,
    unitId: unitId ?? this.unitId,
    dentition: dentition ?? this.dentition,
    jaw: jaw ?? this.jaw,
    side: side ?? this.side,
    type: type ?? this.type,
    inventoryNo: inventoryNo.present ? inventoryNo.value : this.inventoryNo,
    labelsJson: labelsJson ?? this.labelsJson,
    scoresJson: scoresJson ?? this.scoresJson,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    version: version ?? this.version,
    syncState: syncState ?? this.syncState,
    baseVersion: baseVersion ?? this.baseVersion,
  );
  ToothRow copyWithCompanion(TeethCompanion data) {
    return ToothRow(
      id: data.id.present ? data.id.value : this.id,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      dentition: data.dentition.present ? data.dentition.value : this.dentition,
      jaw: data.jaw.present ? data.jaw.value : this.jaw,
      side: data.side.present ? data.side.value : this.side,
      type: data.type.present ? data.type.value : this.type,
      inventoryNo: data.inventoryNo.present
          ? data.inventoryNo.value
          : this.inventoryNo,
      labelsJson: data.labelsJson.present
          ? data.labelsJson.value
          : this.labelsJson,
      scoresJson: data.scoresJson.present
          ? data.scoresJson.value
          : this.scoresJson,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      version: data.version.present ? data.version.value : this.version,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ToothRow(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('dentition: $dentition, ')
          ..write('jaw: $jaw, ')
          ..write('side: $side, ')
          ..write('type: $type, ')
          ..write('inventoryNo: $inventoryNo, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('scoresJson: $scoresJson, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('baseVersion: $baseVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    unitId,
    dentition,
    jaw,
    side,
    type,
    inventoryNo,
    labelsJson,
    scoresJson,
    createdBy,
    createdAt,
    updatedAt,
    deleted,
    version,
    syncState,
    baseVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ToothRow &&
          other.id == this.id &&
          other.unitId == this.unitId &&
          other.dentition == this.dentition &&
          other.jaw == this.jaw &&
          other.side == this.side &&
          other.type == this.type &&
          other.inventoryNo == this.inventoryNo &&
          other.labelsJson == this.labelsJson &&
          other.scoresJson == this.scoresJson &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.version == this.version &&
          other.syncState == this.syncState &&
          other.baseVersion == this.baseVersion);
}

class TeethCompanion extends UpdateCompanion<ToothRow> {
  final Value<String> id;
  final Value<String> unitId;
  final Value<String> dentition;
  final Value<String> jaw;
  final Value<String> side;
  final Value<String> type;
  final Value<String?> inventoryNo;
  final Value<String> labelsJson;
  final Value<String> scoresJson;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<int> version;
  final Value<String> syncState;
  final Value<int> baseVersion;
  final Value<int> rowid;
  const TeethCompanion({
    this.id = const Value.absent(),
    this.unitId = const Value.absent(),
    this.dentition = const Value.absent(),
    this.jaw = const Value.absent(),
    this.side = const Value.absent(),
    this.type = const Value.absent(),
    this.inventoryNo = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.scoresJson = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TeethCompanion.insert({
    required String id,
    required String unitId,
    required String dentition,
    required String jaw,
    required String side,
    required String type,
    this.inventoryNo = const Value.absent(),
    this.labelsJson = const Value.absent(),
    this.scoresJson = const Value.absent(),
    required String createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deleted = const Value.absent(),
    this.version = const Value.absent(),
    this.syncState = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unitId = Value(unitId),
       dentition = Value(dentition),
       jaw = Value(jaw),
       side = Value(side),
       type = Value(type),
       createdBy = Value(createdBy),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ToothRow> custom({
    Expression<String>? id,
    Expression<String>? unitId,
    Expression<String>? dentition,
    Expression<String>? jaw,
    Expression<String>? side,
    Expression<String>? type,
    Expression<String>? inventoryNo,
    Expression<String>? labelsJson,
    Expression<String>? scoresJson,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<int>? version,
    Expression<String>? syncState,
    Expression<int>? baseVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unitId != null) 'unit_id': unitId,
      if (dentition != null) 'dentition': dentition,
      if (jaw != null) 'jaw': jaw,
      if (side != null) 'side': side,
      if (type != null) 'type': type,
      if (inventoryNo != null) 'inventory_no': inventoryNo,
      if (labelsJson != null) 'labels_json': labelsJson,
      if (scoresJson != null) 'scores_json': scoresJson,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (version != null) 'version': version,
      if (syncState != null) 'sync_state': syncState,
      if (baseVersion != null) 'base_version': baseVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TeethCompanion copyWith({
    Value<String>? id,
    Value<String>? unitId,
    Value<String>? dentition,
    Value<String>? jaw,
    Value<String>? side,
    Value<String>? type,
    Value<String?>? inventoryNo,
    Value<String>? labelsJson,
    Value<String>? scoresJson,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<int>? version,
    Value<String>? syncState,
    Value<int>? baseVersion,
    Value<int>? rowid,
  }) {
    return TeethCompanion(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      dentition: dentition ?? this.dentition,
      jaw: jaw ?? this.jaw,
      side: side ?? this.side,
      type: type ?? this.type,
      inventoryNo: inventoryNo ?? this.inventoryNo,
      labelsJson: labelsJson ?? this.labelsJson,
      scoresJson: scoresJson ?? this.scoresJson,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      version: version ?? this.version,
      syncState: syncState ?? this.syncState,
      baseVersion: baseVersion ?? this.baseVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (dentition.present) {
      map['dentition'] = Variable<String>(dentition.value);
    }
    if (jaw.present) {
      map['jaw'] = Variable<String>(jaw.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (inventoryNo.present) {
      map['inventory_no'] = Variable<String>(inventoryNo.value);
    }
    if (labelsJson.present) {
      map['labels_json'] = Variable<String>(labelsJson.value);
    }
    if (scoresJson.present) {
      map['scores_json'] = Variable<String>(scoresJson.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeethCompanion(')
          ..write('id: $id, ')
          ..write('unitId: $unitId, ')
          ..write('dentition: $dentition, ')
          ..write('jaw: $jaw, ')
          ..write('side: $side, ')
          ..write('type: $type, ')
          ..write('inventoryNo: $inventoryNo, ')
          ..write('labelsJson: $labelsJson, ')
          ..write('scoresJson: $scoresJson, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncState: $syncState, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConflictsTable extends Conflicts
    with TableInfo<$ConflictsTable, ConflictRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverJsonMeta = const VerificationMeta(
    'serverJson',
  );
  @override
  late final GeneratedColumn<String> serverJson = GeneratedColumn<String>(
    'server_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, rowId, reason, serverJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConflictRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('server_json')) {
      context.handle(
        _serverJsonMeta,
        serverJson.isAcceptableOrUnknown(data['server_json']!, _serverJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_serverJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, rowId};
  @override
  ConflictRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConflictRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      serverJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_json'],
      )!,
    );
  }

  @override
  $ConflictsTable createAlias(String alias) {
    return $ConflictsTable(attachedDatabase, alias);
  }
}

class ConflictRow extends DataClass implements Insertable<ConflictRow> {
  final String kind;
  final String rowId;
  final String reason;
  final String serverJson;
  const ConflictRow({
    required this.kind,
    required this.rowId,
    required this.reason,
    required this.serverJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['row_id'] = Variable<String>(rowId);
    map['reason'] = Variable<String>(reason);
    map['server_json'] = Variable<String>(serverJson);
    return map;
  }

  ConflictsCompanion toCompanion(bool nullToAbsent) {
    return ConflictsCompanion(
      kind: Value(kind),
      rowId: Value(rowId),
      reason: Value(reason),
      serverJson: Value(serverJson),
    );
  }

  factory ConflictRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConflictRow(
      kind: serializer.fromJson<String>(json['kind']),
      rowId: serializer.fromJson<String>(json['rowId']),
      reason: serializer.fromJson<String>(json['reason']),
      serverJson: serializer.fromJson<String>(json['serverJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'rowId': serializer.toJson<String>(rowId),
      'reason': serializer.toJson<String>(reason),
      'serverJson': serializer.toJson<String>(serverJson),
    };
  }

  ConflictRow copyWith({
    String? kind,
    String? rowId,
    String? reason,
    String? serverJson,
  }) => ConflictRow(
    kind: kind ?? this.kind,
    rowId: rowId ?? this.rowId,
    reason: reason ?? this.reason,
    serverJson: serverJson ?? this.serverJson,
  );
  ConflictRow copyWithCompanion(ConflictsCompanion data) {
    return ConflictRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      reason: data.reason.present ? data.reason.value : this.reason,
      serverJson: data.serverJson.present
          ? data.serverJson.value
          : this.serverJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConflictRow(')
          ..write('kind: $kind, ')
          ..write('rowId: $rowId, ')
          ..write('reason: $reason, ')
          ..write('serverJson: $serverJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, rowId, reason, serverJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConflictRow &&
          other.kind == this.kind &&
          other.rowId == this.rowId &&
          other.reason == this.reason &&
          other.serverJson == this.serverJson);
}

class ConflictsCompanion extends UpdateCompanion<ConflictRow> {
  final Value<String> kind;
  final Value<String> rowId;
  final Value<String> reason;
  final Value<String> serverJson;
  final Value<int> rowid;
  const ConflictsCompanion({
    this.kind = const Value.absent(),
    this.rowId = const Value.absent(),
    this.reason = const Value.absent(),
    this.serverJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConflictsCompanion.insert({
    required String kind,
    required String rowId,
    required String reason,
    required String serverJson,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       rowId = Value(rowId),
       reason = Value(reason),
       serverJson = Value(serverJson);
  static Insertable<ConflictRow> custom({
    Expression<String>? kind,
    Expression<String>? rowId,
    Expression<String>? reason,
    Expression<String>? serverJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (rowId != null) 'row_id': rowId,
      if (reason != null) 'reason': reason,
      if (serverJson != null) 'server_json': serverJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConflictsCompanion copyWith({
    Value<String>? kind,
    Value<String>? rowId,
    Value<String>? reason,
    Value<String>? serverJson,
    Value<int>? rowid,
  }) {
    return ConflictsCompanion(
      kind: kind ?? this.kind,
      rowId: rowId ?? this.rowId,
      reason: reason ?? this.reason,
      serverJson: serverJson ?? this.serverJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (serverJson.present) {
      map['server_json'] = Variable<String>(serverJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConflictsCompanion(')
          ..write('kind: $kind, ')
          ..write('rowId: $rowId, ')
          ..write('reason: $reason, ')
          ..write('serverJson: $serverJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $MetaTable meta = $MetaTable(this);
  late final $LabelDefsTable labelDefs = $LabelDefsTable(this);
  late final $UnitsTable units = $UnitsTable(this);
  late final $TeethTable teeth = $TeethTable(this);
  late final $ConflictsTable conflicts = $ConflictsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    meta,
    labelDefs,
    units,
    teeth,
    conflicts,
  ];
}

typedef $$MetaTableCreateCompanionBuilder = MetaCompanion Function({
  required String id,
  required String name,
  required String observer,
  Value<String> activeTraitsJson,
  Value<String?> cloudId,
  Value<String?> serverUrl,
  Value<String?> lastPull,
  Value<int> defVersion,
  Value<int> rowid,
});
typedef $$MetaTableUpdateCompanionBuilder = MetaCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> observer,
  Value<String> activeTraitsJson,
  Value<String?> cloudId,
  Value<String?> serverUrl,
  Value<String?> lastPull,
  Value<int> defVersion,
  Value<int> rowid,
});

class $$MetaTableFilterComposer extends Composer<_$LocalDb, $MetaTable> {
  $$MetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observer => $composableBuilder(
    column: $table.observer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeTraitsJson => $composableBuilder(
    column: $table.activeTraitsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloudId => $composableBuilder(
    column: $table.cloudId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverUrl => $composableBuilder(
    column: $table.serverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPull => $composableBuilder(
    column: $table.lastPull,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defVersion => $composableBuilder(
    column: $table.defVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaTableOrderingComposer extends Composer<_$LocalDb, $MetaTable> {
  $$MetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observer => $composableBuilder(
    column: $table.observer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeTraitsJson => $composableBuilder(
    column: $table.activeTraitsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloudId => $composableBuilder(
    column: $table.cloudId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverUrl => $composableBuilder(
    column: $table.serverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPull => $composableBuilder(
    column: $table.lastPull,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defVersion => $composableBuilder(
    column: $table.defVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaTableAnnotationComposer extends Composer<_$LocalDb, $MetaTable> {
  $$MetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get observer =>
      $composableBuilder(column: $table.observer, builder: (column) => column);

  GeneratedColumn<String> get activeTraitsJson => $composableBuilder(
    column: $table.activeTraitsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cloudId =>
      $composableBuilder(column: $table.cloudId, builder: (column) => column);

  GeneratedColumn<String> get serverUrl =>
      $composableBuilder(column: $table.serverUrl, builder: (column) => column);

  GeneratedColumn<String> get lastPull =>
      $composableBuilder(column: $table.lastPull, builder: (column) => column);

  GeneratedColumn<int> get defVersion => $composableBuilder(
    column: $table.defVersion,
    builder: (column) => column,
  );
}

class $$MetaTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $MetaTable,
          MetaData,
          $$MetaTableFilterComposer,
          $$MetaTableOrderingComposer,
          $$MetaTableAnnotationComposer,
          $$MetaTableCreateCompanionBuilder,
          $$MetaTableUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$LocalDb, $MetaTable, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $$MetaTableTableManager(_$LocalDb db, $MetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> observer = const Value.absent(),
                Value<String> activeTraitsJson = const Value.absent(),
                Value<String?> cloudId = const Value.absent(),
                Value<String?> serverUrl = const Value.absent(),
                Value<String?> lastPull = const Value.absent(),
                Value<int> defVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetaCompanion(
                id: id,
                name: name,
                observer: observer,
                activeTraitsJson: activeTraitsJson,
                cloudId: cloudId,
                serverUrl: serverUrl,
                lastPull: lastPull,
                defVersion: defVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String observer,
                Value<String> activeTraitsJson = const Value.absent(),
                Value<String?> cloudId = const Value.absent(),
                Value<String?> serverUrl = const Value.absent(),
                Value<String?> lastPull = const Value.absent(),
                Value<int> defVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetaCompanion.insert(
                id: id,
                name: name,
                observer: observer,
                activeTraitsJson: activeTraitsJson,
                cloudId: cloudId,
                serverUrl: serverUrl,
                lastPull: lastPull,
                defVersion: defVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTable, MetaData>(table),
                  BaseReferences<_$LocalDb, $MetaTable, MetaData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetaTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $MetaTable,
      MetaData,
      $$MetaTableFilterComposer,
      $$MetaTableOrderingComposer,
      $$MetaTableAnnotationComposer,
      $$MetaTableCreateCompanionBuilder,
      $$MetaTableUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$LocalDb, $MetaTable, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;
typedef $$LabelDefsTableCreateCompanionBuilder = LabelDefsCompanion Function({
  required String id,
  required String name,
  required String level,
  required String kind,
  Value<String> optionsJson,
  Value<bool> required,
  required int sortOrder,
  required DateTime updatedAt,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$LabelDefsTableUpdateCompanionBuilder = LabelDefsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> level,
  Value<String> kind,
  Value<String> optionsJson,
  Value<bool> required,
  Value<int> sortOrder,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> rowid,
});

class $$LabelDefsTableFilterComposer
    extends Composer<_$LocalDb, $LabelDefsTable> {
  $$LabelDefsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LabelDefsTableOrderingComposer
    extends Composer<_$LocalDb, $LabelDefsTable> {
  $$LabelDefsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get required => $composableBuilder(
    column: $table.required,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LabelDefsTableAnnotationComposer
    extends Composer<_$LocalDb, $LabelDefsTable> {
  $$LabelDefsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get optionsJson => $composableBuilder(
    column: $table.optionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get required =>
      $composableBuilder(column: $table.required, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);
}

class $$LabelDefsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $LabelDefsTable,
          LabelRow,
          $$LabelDefsTableFilterComposer,
          $$LabelDefsTableOrderingComposer,
          $$LabelDefsTableAnnotationComposer,
          $$LabelDefsTableCreateCompanionBuilder,
          $$LabelDefsTableUpdateCompanionBuilder,
          (LabelRow, BaseReferences<_$LocalDb, $LabelDefsTable, LabelRow>),
          LabelRow,
          PrefetchHooks Function()
        > {
  $$LabelDefsTableTableManager(_$LocalDb db, $LabelDefsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabelDefsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabelDefsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabelDefsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> optionsJson = const Value.absent(),
                Value<bool> required = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabelDefsCompanion(
                id: id,
                name: name,
                level: level,
                kind: kind,
                optionsJson: optionsJson,
                required: required,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String level,
                required String kind,
                Value<String> optionsJson = const Value.absent(),
                Value<bool> required = const Value.absent(),
                required int sortOrder,
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabelDefsCompanion.insert(
                id: id,
                name: name,
                level: level,
                kind: kind,
                optionsJson: optionsJson,
                required: required,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LabelDefsTable, LabelRow>(table),
                  BaseReferences<_$LocalDb, $LabelDefsTable, LabelRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LabelDefsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $LabelDefsTable,
      LabelRow,
      $$LabelDefsTableFilterComposer,
      $$LabelDefsTableOrderingComposer,
      $$LabelDefsTableAnnotationComposer,
      $$LabelDefsTableCreateCompanionBuilder,
      $$LabelDefsTableUpdateCompanionBuilder,
      (LabelRow, BaseReferences<_$LocalDb, $LabelDefsTable, LabelRow>),
      LabelRow,
      PrefetchHooks Function()
    >;
typedef $$UnitsTableCreateCompanionBuilder = UnitsCompanion Function({
  required String id,
  required String kind,
  required String code,
  Value<String> labelsJson,
  Value<String> scoresJson,
  Value<String> absentJson,
  required String createdBy,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<bool> deleted,
  Value<int> version,
  Value<String> syncState,
  Value<int> baseVersion,
  Value<int> rowid,
});
typedef $$UnitsTableUpdateCompanionBuilder = UnitsCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String> code,
  Value<String> labelsJson,
  Value<String> scoresJson,
  Value<String> absentJson,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> version,
  Value<String> syncState,
  Value<int> baseVersion,
  Value<int> rowid,
});

class $$UnitsTableFilterComposer extends Composer<_$LocalDb, $UnitsTable> {
  $$UnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get absentJson => $composableBuilder(
    column: $table.absentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnitsTableOrderingComposer extends Composer<_$LocalDb, $UnitsTable> {
  $$UnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get absentJson => $composableBuilder(
    column: $table.absentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnitsTableAnnotationComposer extends Composer<_$LocalDb, $UnitsTable> {
  $$UnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get absentJson => $composableBuilder(
    column: $table.absentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );
}

class $$UnitsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $UnitsTable,
          UnitRow,
          $$UnitsTableFilterComposer,
          $$UnitsTableOrderingComposer,
          $$UnitsTableAnnotationComposer,
          $$UnitsTableCreateCompanionBuilder,
          $$UnitsTableUpdateCompanionBuilder,
          (UnitRow, BaseReferences<_$LocalDb, $UnitsTable, UnitRow>),
          UnitRow,
          PrefetchHooks Function()
        > {
  $$UnitsTableTableManager(_$LocalDb db, $UnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<String> scoresJson = const Value.absent(),
                Value<String> absentJson = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion(
                id: id,
                kind: kind,
                code: code,
                labelsJson: labelsJson,
                scoresJson: scoresJson,
                absentJson: absentJson,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                version: version,
                syncState: syncState,
                baseVersion: baseVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String code,
                Value<String> labelsJson = const Value.absent(),
                Value<String> scoresJson = const Value.absent(),
                Value<String> absentJson = const Value.absent(),
                required String createdBy,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion.insert(
                id: id,
                kind: kind,
                code: code,
                labelsJson: labelsJson,
                scoresJson: scoresJson,
                absentJson: absentJson,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                version: version,
                syncState: syncState,
                baseVersion: baseVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitsTable, UnitRow>(table),
                  BaseReferences<_$LocalDb, $UnitsTable, UnitRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $UnitsTable,
      UnitRow,
      $$UnitsTableFilterComposer,
      $$UnitsTableOrderingComposer,
      $$UnitsTableAnnotationComposer,
      $$UnitsTableCreateCompanionBuilder,
      $$UnitsTableUpdateCompanionBuilder,
      (UnitRow, BaseReferences<_$LocalDb, $UnitsTable, UnitRow>),
      UnitRow,
      PrefetchHooks Function()
    >;
typedef $$TeethTableCreateCompanionBuilder = TeethCompanion Function({
  required String id,
  required String unitId,
  required String dentition,
  required String jaw,
  required String side,
  required String type,
  Value<String?> inventoryNo,
  Value<String> labelsJson,
  Value<String> scoresJson,
  required String createdBy,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<bool> deleted,
  Value<int> version,
  Value<String> syncState,
  Value<int> baseVersion,
  Value<int> rowid,
});
typedef $$TeethTableUpdateCompanionBuilder = TeethCompanion Function({
  Value<String> id,
  Value<String> unitId,
  Value<String> dentition,
  Value<String> jaw,
  Value<String> side,
  Value<String> type,
  Value<String?> inventoryNo,
  Value<String> labelsJson,
  Value<String> scoresJson,
  Value<String> createdBy,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> version,
  Value<String> syncState,
  Value<int> baseVersion,
  Value<int> rowid,
});

class $$TeethTableFilterComposer extends Composer<_$LocalDb, $TeethTable> {
  $$TeethTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dentition => $composableBuilder(
    column: $table.dentition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jaw => $composableBuilder(
    column: $table.jaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inventoryNo => $composableBuilder(
    column: $table.inventoryNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TeethTableOrderingComposer extends Composer<_$LocalDb, $TeethTable> {
  $$TeethTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dentition => $composableBuilder(
    column: $table.dentition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jaw => $composableBuilder(
    column: $table.jaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inventoryNo => $composableBuilder(
    column: $table.inventoryNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeethTableAnnotationComposer extends Composer<_$LocalDb, $TeethTable> {
  $$TeethTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get dentition =>
      $composableBuilder(column: $table.dentition, builder: (column) => column);

  GeneratedColumn<String> get jaw =>
      $composableBuilder(column: $table.jaw, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get inventoryNo => $composableBuilder(
    column: $table.inventoryNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labelsJson => $composableBuilder(
    column: $table.labelsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scoresJson => $composableBuilder(
    column: $table.scoresJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );
}

class $$TeethTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TeethTable,
          ToothRow,
          $$TeethTableFilterComposer,
          $$TeethTableOrderingComposer,
          $$TeethTableAnnotationComposer,
          $$TeethTableCreateCompanionBuilder,
          $$TeethTableUpdateCompanionBuilder,
          (ToothRow, BaseReferences<_$LocalDb, $TeethTable, ToothRow>),
          ToothRow,
          PrefetchHooks Function()
        > {
  $$TeethTableTableManager(_$LocalDb db, $TeethTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeethTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeethTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeethTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> dentition = const Value.absent(),
                Value<String> jaw = const Value.absent(),
                Value<String> side = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> inventoryNo = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<String> scoresJson = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeethCompanion(
                id: id,
                unitId: unitId,
                dentition: dentition,
                jaw: jaw,
                side: side,
                type: type,
                inventoryNo: inventoryNo,
                labelsJson: labelsJson,
                scoresJson: scoresJson,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                version: version,
                syncState: syncState,
                baseVersion: baseVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String unitId,
                required String dentition,
                required String jaw,
                required String side,
                required String type,
                Value<String?> inventoryNo = const Value.absent(),
                Value<String> labelsJson = const Value.absent(),
                Value<String> scoresJson = const Value.absent(),
                required String createdBy,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> deleted = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<int> baseVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TeethCompanion.insert(
                id: id,
                unitId: unitId,
                dentition: dentition,
                jaw: jaw,
                side: side,
                type: type,
                inventoryNo: inventoryNo,
                labelsJson: labelsJson,
                scoresJson: scoresJson,
                createdBy: createdBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                version: version,
                syncState: syncState,
                baseVersion: baseVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeethTable, ToothRow>(table),
                  BaseReferences<_$LocalDb, $TeethTable, ToothRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TeethTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TeethTable,
      ToothRow,
      $$TeethTableFilterComposer,
      $$TeethTableOrderingComposer,
      $$TeethTableAnnotationComposer,
      $$TeethTableCreateCompanionBuilder,
      $$TeethTableUpdateCompanionBuilder,
      (ToothRow, BaseReferences<_$LocalDb, $TeethTable, ToothRow>),
      ToothRow,
      PrefetchHooks Function()
    >;
typedef $$ConflictsTableCreateCompanionBuilder = ConflictsCompanion Function({
  required String kind,
  required String rowId,
  required String reason,
  required String serverJson,
  Value<int> rowid,
});
typedef $$ConflictsTableUpdateCompanionBuilder = ConflictsCompanion Function({
  Value<String> kind,
  Value<String> rowId,
  Value<String> reason,
  Value<String> serverJson,
  Value<int> rowid,
});

class $$ConflictsTableFilterComposer
    extends Composer<_$LocalDb, $ConflictsTable> {
  $$ConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverJson => $composableBuilder(
    column: $table.serverJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConflictsTableOrderingComposer
    extends Composer<_$LocalDb, $ConflictsTable> {
  $$ConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverJson => $composableBuilder(
    column: $table.serverJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConflictsTableAnnotationComposer
    extends Composer<_$LocalDb, $ConflictsTable> {
  $$ConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get serverJson => $composableBuilder(
    column: $table.serverJson,
    builder: (column) => column,
  );
}

class $$ConflictsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $ConflictsTable,
          ConflictRow,
          $$ConflictsTableFilterComposer,
          $$ConflictsTableOrderingComposer,
          $$ConflictsTableAnnotationComposer,
          $$ConflictsTableCreateCompanionBuilder,
          $$ConflictsTableUpdateCompanionBuilder,
          (
            ConflictRow,
            BaseReferences<_$LocalDb, $ConflictsTable, ConflictRow>,
          ),
          ConflictRow,
          PrefetchHooks Function()
        > {
  $$ConflictsTableTableManager(_$LocalDb db, $ConflictsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> serverJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConflictsCompanion(
                kind: kind,
                rowId: rowId,
                reason: reason,
                serverJson: serverJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String rowId,
                required String reason,
                required String serverJson,
                Value<int> rowid = const Value.absent(),
              }) => ConflictsCompanion.insert(
                kind: kind,
                rowId: rowId,
                reason: reason,
                serverJson: serverJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConflictsTable, ConflictRow>(table),
                  BaseReferences<_$LocalDb, $ConflictsTable, ConflictRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $ConflictsTable,
      ConflictRow,
      $$ConflictsTableFilterComposer,
      $$ConflictsTableOrderingComposer,
      $$ConflictsTableAnnotationComposer,
      $$ConflictsTableCreateCompanionBuilder,
      $$ConflictsTableUpdateCompanionBuilder,
      (ConflictRow, BaseReferences<_$LocalDb, $ConflictsTable, ConflictRow>),
      ConflictRow,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$MetaTableTableManager get meta => $$MetaTableTableManager(_db, _db.meta);
  $$LabelDefsTableTableManager get labelDefs =>
      $$LabelDefsTableTableManager(_db, _db.labelDefs);
  $$UnitsTableTableManager get units =>
      $$UnitsTableTableManager(_db, _db.units);
  $$TeethTableTableManager get teeth =>
      $$TeethTableTableManager(_db, _db.teeth);
  $$ConflictsTableTableManager get conflicts =>
      $$ConflictsTableTableManager(_db, _db.conflicts);
}
