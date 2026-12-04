// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TeamsTable extends Teams with TableInfo<$TeamsTable, TeamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    name,
    category,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'teams';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeamRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TeamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeamRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TeamsTable createAlias(String alias) {
    return $TeamsTable(attachedDatabase, alias);
  }
}

class TeamRow extends DataClass implements Insertable<TeamRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final String name;
  final String category;
  final DateTime createdAt;
  const TeamRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.name,
    required this.category,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TeamsCompanion toCompanion(bool nullToAbsent) {
    return TeamsCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      name: Value(name),
      category: Value(category),
      createdAt: Value(createdAt),
    );
  }

  factory TeamRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeamRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TeamRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    String? name,
    String? category,
    DateTime? createdAt,
  }) => TeamRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );
  TeamRow copyWithCompanion(TeamsCompanion data) {
    return TeamRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeamRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, dirty, rev, id, name, category, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeamRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.createdAt == this.createdAt);
}

class TeamsCompanion extends UpdateCompanion<TeamRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<String> name;
  final Value<String> category;
  final Value<DateTime> createdAt;
  const TeamsCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TeamsCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<TeamRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TeamsCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<String>? name,
    Value<String>? category,
    Value<DateTime>? createdAt,
  }) {
    return TeamsCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeamsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players with TableInfo<$PlayersTable, PlayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<int> teamId = GeneratedColumn<int>(
    'team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES teams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _defaultNumberMeta = const VerificationMeta(
    'defaultNumber',
  );
  @override
  late final GeneratedColumn<int> defaultNumber = GeneratedColumn<int>(
    'default_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
    'position',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<Uint8List> photo = GeneratedColumn<Uint8List>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    teamId,
    firstName,
    lastName,
    defaultNumber,
    position,
    photo,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('team_id')) {
      context.handle(
        _teamIdMeta,
        teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta),
      );
    } else if (isInserting) {
      context.missing(_teamIdMeta);
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('default_number')) {
      context.handle(
        _defaultNumberMeta,
        defaultNumber.isAcceptableOrUnknown(
          data['default_number']!,
          _defaultNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultNumberMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      teamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_id'],
      )!,
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      )!,
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      )!,
      defaultNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_number'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position'],
      ),
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}photo'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class PlayerRow extends DataClass implements Insertable<PlayerRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int teamId;
  final String firstName;
  final String lastName;
  final int defaultNumber;
  final String? position;
  final Uint8List? photo;
  final bool active;
  const PlayerRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.teamId,
    required this.firstName,
    required this.lastName,
    required this.defaultNumber,
    this.position,
    this.photo,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['team_id'] = Variable<int>(teamId);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['default_number'] = Variable<int>(defaultNumber);
    if (!nullToAbsent || position != null) {
      map['position'] = Variable<String>(position);
    }
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<Uint8List>(photo);
    }
    map['active'] = Variable<bool>(active);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      teamId: Value(teamId),
      firstName: Value(firstName),
      lastName: Value(lastName),
      defaultNumber: Value(defaultNumber),
      position: position == null && nullToAbsent
          ? const Value.absent()
          : Value(position),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      active: Value(active),
    );
  }

  factory PlayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      teamId: serializer.fromJson<int>(json['teamId']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      defaultNumber: serializer.fromJson<int>(json['defaultNumber']),
      position: serializer.fromJson<String?>(json['position']),
      photo: serializer.fromJson<Uint8List?>(json['photo']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'teamId': serializer.toJson<int>(teamId),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'defaultNumber': serializer.toJson<int>(defaultNumber),
      'position': serializer.toJson<String?>(position),
      'photo': serializer.toJson<Uint8List?>(photo),
      'active': serializer.toJson<bool>(active),
    };
  }

  PlayerRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? teamId,
    String? firstName,
    String? lastName,
    int? defaultNumber,
    Value<String?> position = const Value.absent(),
    Value<Uint8List?> photo = const Value.absent(),
    bool? active,
  }) => PlayerRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    teamId: teamId ?? this.teamId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    defaultNumber: defaultNumber ?? this.defaultNumber,
    position: position.present ? position.value : this.position,
    photo: photo.present ? photo.value : this.photo,
    active: active ?? this.active,
  );
  PlayerRow copyWithCompanion(PlayersCompanion data) {
    return PlayerRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      defaultNumber: data.defaultNumber.present
          ? data.defaultNumber.value
          : this.defaultNumber,
      position: data.position.present ? data.position.value : this.position,
      photo: data.photo.present ? data.photo.value : this.photo,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('defaultNumber: $defaultNumber, ')
          ..write('position: $position, ')
          ..write('photo: $photo, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    dirty,
    rev,
    id,
    teamId,
    firstName,
    lastName,
    defaultNumber,
    position,
    $driftBlobEquality.hash(photo),
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.teamId == this.teamId &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.defaultNumber == this.defaultNumber &&
          other.position == this.position &&
          $driftBlobEquality.equals(other.photo, this.photo) &&
          other.active == this.active);
}

class PlayersCompanion extends UpdateCompanion<PlayerRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> teamId;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<int> defaultNumber;
  final Value<String?> position;
  final Value<Uint8List?> photo;
  final Value<bool> active;
  const PlayersCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.teamId = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.defaultNumber = const Value.absent(),
    this.position = const Value.absent(),
    this.photo = const Value.absent(),
    this.active = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int teamId,
    required String firstName,
    this.lastName = const Value.absent(),
    required int defaultNumber,
    this.position = const Value.absent(),
    this.photo = const Value.absent(),
    this.active = const Value.absent(),
  }) : teamId = Value(teamId),
       firstName = Value(firstName),
       defaultNumber = Value(defaultNumber);
  static Insertable<PlayerRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? teamId,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<int>? defaultNumber,
    Expression<String>? position,
    Expression<Uint8List>? photo,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (teamId != null) 'team_id': teamId,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (defaultNumber != null) 'default_number': defaultNumber,
      if (position != null) 'position': position,
      if (photo != null) 'photo': photo,
      if (active != null) 'active': active,
    });
  }

  PlayersCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? teamId,
    Value<String>? firstName,
    Value<String>? lastName,
    Value<int>? defaultNumber,
    Value<String?>? position,
    Value<Uint8List?>? photo,
    Value<bool>? active,
  }) {
    return PlayersCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      defaultNumber: defaultNumber ?? this.defaultNumber,
      position: position ?? this.position,
      photo: photo ?? this.photo,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<int>(teamId.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (defaultNumber.present) {
      map['default_number'] = Variable<int>(defaultNumber.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (photo.present) {
      map['photo'] = Variable<Uint8List>(photo.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('defaultNumber: $defaultNumber, ')
          ..write('position: $position, ')
          ..write('photo: $photo, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, MatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _teamIdMeta = const VerificationMeta('teamId');
  @override
  late final GeneratedColumn<int> teamId = GeneratedColumn<int>(
    'team_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES teams (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _opponentMeta = const VerificationMeta(
    'opponent',
  );
  @override
  late final GeneratedColumn<String> opponent = GeneratedColumn<String>(
    'opponent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isHomeMeta = const VerificationMeta('isHome');
  @override
  late final GeneratedColumn<bool> isHome = GeneratedColumn<bool>(
    'is_home',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_home" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _competitionMeta = const VerificationMeta(
    'competition',
  );
  @override
  late final GeneratedColumn<String> competition = GeneratedColumn<String>(
    'competition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  static const VerificationMeta _currentPeriodMeta = const VerificationMeta(
    'currentPeriod',
  );
  @override
  late final GeneratedColumn<int> currentPeriod = GeneratedColumn<int>(
    'current_period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _playersOnFieldMeta = const VerificationMeta(
    'playersOnField',
  );
  @override
  late final GeneratedColumn<int> playersOnField = GeneratedColumn<int>(
    'players_on_field',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(11),
  );
  static const VerificationMeta _numPeriodsMeta = const VerificationMeta(
    'numPeriods',
  );
  @override
  late final GeneratedColumn<int> numPeriods = GeneratedColumn<int>(
    'num_periods',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _periodMinutesMeta = const VerificationMeta(
    'periodMinutes',
  );
  @override
  late final GeneratedColumn<int> periodMinutes = GeneratedColumn<int>(
    'period_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(35),
  );
  static const VerificationMeta _unlimitedSubsMeta = const VerificationMeta(
    'unlimitedSubs',
  );
  @override
  late final GeneratedColumn<bool> unlimitedSubs = GeneratedColumn<bool>(
    'unlimited_subs',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unlimited_subs" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _breakMinutesMeta = const VerificationMeta(
    'breakMinutes',
  );
  @override
  late final GeneratedColumn<int> breakMinutes = GeneratedColumn<int>(
    'break_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _formationMeta = const VerificationMeta(
    'formation',
  );
  @override
  late final GeneratedColumn<String> formation = GeneratedColumn<String>(
    'formation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedOurScoreMeta = const VerificationMeta(
    'importedOurScore',
  );
  @override
  late final GeneratedColumn<int> importedOurScore = GeneratedColumn<int>(
    'imported_our_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importedRivalScoreMeta =
      const VerificationMeta('importedRivalScore');
  @override
  late final GeneratedColumn<int> importedRivalScore = GeneratedColumn<int>(
    'imported_rival_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    teamId,
    opponent,
    date,
    isHome,
    competition,
    status,
    currentPeriod,
    playersOnField,
    numPeriods,
    periodMinutes,
    unlimitedSubs,
    breakMinutes,
    formation,
    finishedAt,
    importedOurScore,
    importedRivalScore,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('team_id')) {
      context.handle(
        _teamIdMeta,
        teamId.isAcceptableOrUnknown(data['team_id']!, _teamIdMeta),
      );
    } else if (isInserting) {
      context.missing(_teamIdMeta);
    }
    if (data.containsKey('opponent')) {
      context.handle(
        _opponentMeta,
        opponent.isAcceptableOrUnknown(data['opponent']!, _opponentMeta),
      );
    } else if (isInserting) {
      context.missing(_opponentMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('is_home')) {
      context.handle(
        _isHomeMeta,
        isHome.isAcceptableOrUnknown(data['is_home']!, _isHomeMeta),
      );
    }
    if (data.containsKey('competition')) {
      context.handle(
        _competitionMeta,
        competition.isAcceptableOrUnknown(
          data['competition']!,
          _competitionMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('current_period')) {
      context.handle(
        _currentPeriodMeta,
        currentPeriod.isAcceptableOrUnknown(
          data['current_period']!,
          _currentPeriodMeta,
        ),
      );
    }
    if (data.containsKey('players_on_field')) {
      context.handle(
        _playersOnFieldMeta,
        playersOnField.isAcceptableOrUnknown(
          data['players_on_field']!,
          _playersOnFieldMeta,
        ),
      );
    }
    if (data.containsKey('num_periods')) {
      context.handle(
        _numPeriodsMeta,
        numPeriods.isAcceptableOrUnknown(data['num_periods']!, _numPeriodsMeta),
      );
    }
    if (data.containsKey('period_minutes')) {
      context.handle(
        _periodMinutesMeta,
        periodMinutes.isAcceptableOrUnknown(
          data['period_minutes']!,
          _periodMinutesMeta,
        ),
      );
    }
    if (data.containsKey('unlimited_subs')) {
      context.handle(
        _unlimitedSubsMeta,
        unlimitedSubs.isAcceptableOrUnknown(
          data['unlimited_subs']!,
          _unlimitedSubsMeta,
        ),
      );
    }
    if (data.containsKey('break_minutes')) {
      context.handle(
        _breakMinutesMeta,
        breakMinutes.isAcceptableOrUnknown(
          data['break_minutes']!,
          _breakMinutesMeta,
        ),
      );
    }
    if (data.containsKey('formation')) {
      context.handle(
        _formationMeta,
        formation.isAcceptableOrUnknown(data['formation']!, _formationMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('imported_our_score')) {
      context.handle(
        _importedOurScoreMeta,
        importedOurScore.isAcceptableOrUnknown(
          data['imported_our_score']!,
          _importedOurScoreMeta,
        ),
      );
    }
    if (data.containsKey('imported_rival_score')) {
      context.handle(
        _importedRivalScoreMeta,
        importedRivalScore.isAcceptableOrUnknown(
          data['imported_rival_score']!,
          _importedRivalScoreMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      teamId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}team_id'],
      )!,
      opponent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opponent'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      isHome: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_home'],
      )!,
      competition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}competition'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      currentPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_period'],
      )!,
      playersOnField: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}players_on_field'],
      )!,
      numPeriods: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}num_periods'],
      )!,
      periodMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_minutes'],
      )!,
      unlimitedSubs: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unlimited_subs'],
      )!,
      breakMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}break_minutes'],
      )!,
      formation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}formation'],
      ),
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      importedOurScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_our_score'],
      ),
      importedRivalScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_rival_score'],
      ),
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class MatchRow extends DataClass implements Insertable<MatchRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int teamId;
  final String opponent;
  final DateTime date;
  final bool isHome;
  final String? competition;
  final String status;
  final int currentPeriod;
  final int playersOnField;
  final int numPeriods;
  final int periodMinutes;
  final bool unlimitedSubs;
  final int breakMinutes;
  final String? formation;
  final DateTime? finishedAt;
  final int? importedOurScore;
  final int? importedRivalScore;
  const MatchRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.teamId,
    required this.opponent,
    required this.date,
    required this.isHome,
    this.competition,
    required this.status,
    required this.currentPeriod,
    required this.playersOnField,
    required this.numPeriods,
    required this.periodMinutes,
    required this.unlimitedSubs,
    required this.breakMinutes,
    this.formation,
    this.finishedAt,
    this.importedOurScore,
    this.importedRivalScore,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['team_id'] = Variable<int>(teamId);
    map['opponent'] = Variable<String>(opponent);
    map['date'] = Variable<DateTime>(date);
    map['is_home'] = Variable<bool>(isHome);
    if (!nullToAbsent || competition != null) {
      map['competition'] = Variable<String>(competition);
    }
    map['status'] = Variable<String>(status);
    map['current_period'] = Variable<int>(currentPeriod);
    map['players_on_field'] = Variable<int>(playersOnField);
    map['num_periods'] = Variable<int>(numPeriods);
    map['period_minutes'] = Variable<int>(periodMinutes);
    map['unlimited_subs'] = Variable<bool>(unlimitedSubs);
    map['break_minutes'] = Variable<int>(breakMinutes);
    if (!nullToAbsent || formation != null) {
      map['formation'] = Variable<String>(formation);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    if (!nullToAbsent || importedOurScore != null) {
      map['imported_our_score'] = Variable<int>(importedOurScore);
    }
    if (!nullToAbsent || importedRivalScore != null) {
      map['imported_rival_score'] = Variable<int>(importedRivalScore);
    }
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      teamId: Value(teamId),
      opponent: Value(opponent),
      date: Value(date),
      isHome: Value(isHome),
      competition: competition == null && nullToAbsent
          ? const Value.absent()
          : Value(competition),
      status: Value(status),
      currentPeriod: Value(currentPeriod),
      playersOnField: Value(playersOnField),
      numPeriods: Value(numPeriods),
      periodMinutes: Value(periodMinutes),
      unlimitedSubs: Value(unlimitedSubs),
      breakMinutes: Value(breakMinutes),
      formation: formation == null && nullToAbsent
          ? const Value.absent()
          : Value(formation),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      importedOurScore: importedOurScore == null && nullToAbsent
          ? const Value.absent()
          : Value(importedOurScore),
      importedRivalScore: importedRivalScore == null && nullToAbsent
          ? const Value.absent()
          : Value(importedRivalScore),
    );
  }

  factory MatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      teamId: serializer.fromJson<int>(json['teamId']),
      opponent: serializer.fromJson<String>(json['opponent']),
      date: serializer.fromJson<DateTime>(json['date']),
      isHome: serializer.fromJson<bool>(json['isHome']),
      competition: serializer.fromJson<String?>(json['competition']),
      status: serializer.fromJson<String>(json['status']),
      currentPeriod: serializer.fromJson<int>(json['currentPeriod']),
      playersOnField: serializer.fromJson<int>(json['playersOnField']),
      numPeriods: serializer.fromJson<int>(json['numPeriods']),
      periodMinutes: serializer.fromJson<int>(json['periodMinutes']),
      unlimitedSubs: serializer.fromJson<bool>(json['unlimitedSubs']),
      breakMinutes: serializer.fromJson<int>(json['breakMinutes']),
      formation: serializer.fromJson<String?>(json['formation']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      importedOurScore: serializer.fromJson<int?>(json['importedOurScore']),
      importedRivalScore: serializer.fromJson<int?>(json['importedRivalScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'teamId': serializer.toJson<int>(teamId),
      'opponent': serializer.toJson<String>(opponent),
      'date': serializer.toJson<DateTime>(date),
      'isHome': serializer.toJson<bool>(isHome),
      'competition': serializer.toJson<String?>(competition),
      'status': serializer.toJson<String>(status),
      'currentPeriod': serializer.toJson<int>(currentPeriod),
      'playersOnField': serializer.toJson<int>(playersOnField),
      'numPeriods': serializer.toJson<int>(numPeriods),
      'periodMinutes': serializer.toJson<int>(periodMinutes),
      'unlimitedSubs': serializer.toJson<bool>(unlimitedSubs),
      'breakMinutes': serializer.toJson<int>(breakMinutes),
      'formation': serializer.toJson<String?>(formation),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'importedOurScore': serializer.toJson<int?>(importedOurScore),
      'importedRivalScore': serializer.toJson<int?>(importedRivalScore),
    };
  }

  MatchRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? teamId,
    String? opponent,
    DateTime? date,
    bool? isHome,
    Value<String?> competition = const Value.absent(),
    String? status,
    int? currentPeriod,
    int? playersOnField,
    int? numPeriods,
    int? periodMinutes,
    bool? unlimitedSubs,
    int? breakMinutes,
    Value<String?> formation = const Value.absent(),
    Value<DateTime?> finishedAt = const Value.absent(),
    Value<int?> importedOurScore = const Value.absent(),
    Value<int?> importedRivalScore = const Value.absent(),
  }) => MatchRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    teamId: teamId ?? this.teamId,
    opponent: opponent ?? this.opponent,
    date: date ?? this.date,
    isHome: isHome ?? this.isHome,
    competition: competition.present ? competition.value : this.competition,
    status: status ?? this.status,
    currentPeriod: currentPeriod ?? this.currentPeriod,
    playersOnField: playersOnField ?? this.playersOnField,
    numPeriods: numPeriods ?? this.numPeriods,
    periodMinutes: periodMinutes ?? this.periodMinutes,
    unlimitedSubs: unlimitedSubs ?? this.unlimitedSubs,
    breakMinutes: breakMinutes ?? this.breakMinutes,
    formation: formation.present ? formation.value : this.formation,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    importedOurScore: importedOurScore.present
        ? importedOurScore.value
        : this.importedOurScore,
    importedRivalScore: importedRivalScore.present
        ? importedRivalScore.value
        : this.importedRivalScore,
  );
  MatchRow copyWithCompanion(MatchesCompanion data) {
    return MatchRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      teamId: data.teamId.present ? data.teamId.value : this.teamId,
      opponent: data.opponent.present ? data.opponent.value : this.opponent,
      date: data.date.present ? data.date.value : this.date,
      isHome: data.isHome.present ? data.isHome.value : this.isHome,
      competition: data.competition.present
          ? data.competition.value
          : this.competition,
      status: data.status.present ? data.status.value : this.status,
      currentPeriod: data.currentPeriod.present
          ? data.currentPeriod.value
          : this.currentPeriod,
      playersOnField: data.playersOnField.present
          ? data.playersOnField.value
          : this.playersOnField,
      numPeriods: data.numPeriods.present
          ? data.numPeriods.value
          : this.numPeriods,
      periodMinutes: data.periodMinutes.present
          ? data.periodMinutes.value
          : this.periodMinutes,
      unlimitedSubs: data.unlimitedSubs.present
          ? data.unlimitedSubs.value
          : this.unlimitedSubs,
      breakMinutes: data.breakMinutes.present
          ? data.breakMinutes.value
          : this.breakMinutes,
      formation: data.formation.present ? data.formation.value : this.formation,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      importedOurScore: data.importedOurScore.present
          ? data.importedOurScore.value
          : this.importedOurScore,
      importedRivalScore: data.importedRivalScore.present
          ? data.importedRivalScore.value
          : this.importedRivalScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('opponent: $opponent, ')
          ..write('date: $date, ')
          ..write('isHome: $isHome, ')
          ..write('competition: $competition, ')
          ..write('status: $status, ')
          ..write('currentPeriod: $currentPeriod, ')
          ..write('playersOnField: $playersOnField, ')
          ..write('numPeriods: $numPeriods, ')
          ..write('periodMinutes: $periodMinutes, ')
          ..write('unlimitedSubs: $unlimitedSubs, ')
          ..write('breakMinutes: $breakMinutes, ')
          ..write('formation: $formation, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('importedOurScore: $importedOurScore, ')
          ..write('importedRivalScore: $importedRivalScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    dirty,
    rev,
    id,
    teamId,
    opponent,
    date,
    isHome,
    competition,
    status,
    currentPeriod,
    playersOnField,
    numPeriods,
    periodMinutes,
    unlimitedSubs,
    breakMinutes,
    formation,
    finishedAt,
    importedOurScore,
    importedRivalScore,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.teamId == this.teamId &&
          other.opponent == this.opponent &&
          other.date == this.date &&
          other.isHome == this.isHome &&
          other.competition == this.competition &&
          other.status == this.status &&
          other.currentPeriod == this.currentPeriod &&
          other.playersOnField == this.playersOnField &&
          other.numPeriods == this.numPeriods &&
          other.periodMinutes == this.periodMinutes &&
          other.unlimitedSubs == this.unlimitedSubs &&
          other.breakMinutes == this.breakMinutes &&
          other.formation == this.formation &&
          other.finishedAt == this.finishedAt &&
          other.importedOurScore == this.importedOurScore &&
          other.importedRivalScore == this.importedRivalScore);
}

class MatchesCompanion extends UpdateCompanion<MatchRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> teamId;
  final Value<String> opponent;
  final Value<DateTime> date;
  final Value<bool> isHome;
  final Value<String?> competition;
  final Value<String> status;
  final Value<int> currentPeriod;
  final Value<int> playersOnField;
  final Value<int> numPeriods;
  final Value<int> periodMinutes;
  final Value<bool> unlimitedSubs;
  final Value<int> breakMinutes;
  final Value<String?> formation;
  final Value<DateTime?> finishedAt;
  final Value<int?> importedOurScore;
  final Value<int?> importedRivalScore;
  const MatchesCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.teamId = const Value.absent(),
    this.opponent = const Value.absent(),
    this.date = const Value.absent(),
    this.isHome = const Value.absent(),
    this.competition = const Value.absent(),
    this.status = const Value.absent(),
    this.currentPeriod = const Value.absent(),
    this.playersOnField = const Value.absent(),
    this.numPeriods = const Value.absent(),
    this.periodMinutes = const Value.absent(),
    this.unlimitedSubs = const Value.absent(),
    this.breakMinutes = const Value.absent(),
    this.formation = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.importedOurScore = const Value.absent(),
    this.importedRivalScore = const Value.absent(),
  });
  MatchesCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int teamId,
    required String opponent,
    required DateTime date,
    this.isHome = const Value.absent(),
    this.competition = const Value.absent(),
    this.status = const Value.absent(),
    this.currentPeriod = const Value.absent(),
    this.playersOnField = const Value.absent(),
    this.numPeriods = const Value.absent(),
    this.periodMinutes = const Value.absent(),
    this.unlimitedSubs = const Value.absent(),
    this.breakMinutes = const Value.absent(),
    this.formation = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.importedOurScore = const Value.absent(),
    this.importedRivalScore = const Value.absent(),
  }) : teamId = Value(teamId),
       opponent = Value(opponent),
       date = Value(date);
  static Insertable<MatchRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? teamId,
    Expression<String>? opponent,
    Expression<DateTime>? date,
    Expression<bool>? isHome,
    Expression<String>? competition,
    Expression<String>? status,
    Expression<int>? currentPeriod,
    Expression<int>? playersOnField,
    Expression<int>? numPeriods,
    Expression<int>? periodMinutes,
    Expression<bool>? unlimitedSubs,
    Expression<int>? breakMinutes,
    Expression<String>? formation,
    Expression<DateTime>? finishedAt,
    Expression<int>? importedOurScore,
    Expression<int>? importedRivalScore,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (teamId != null) 'team_id': teamId,
      if (opponent != null) 'opponent': opponent,
      if (date != null) 'date': date,
      if (isHome != null) 'is_home': isHome,
      if (competition != null) 'competition': competition,
      if (status != null) 'status': status,
      if (currentPeriod != null) 'current_period': currentPeriod,
      if (playersOnField != null) 'players_on_field': playersOnField,
      if (numPeriods != null) 'num_periods': numPeriods,
      if (periodMinutes != null) 'period_minutes': periodMinutes,
      if (unlimitedSubs != null) 'unlimited_subs': unlimitedSubs,
      if (breakMinutes != null) 'break_minutes': breakMinutes,
      if (formation != null) 'formation': formation,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (importedOurScore != null) 'imported_our_score': importedOurScore,
      if (importedRivalScore != null)
        'imported_rival_score': importedRivalScore,
    });
  }

  MatchesCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? teamId,
    Value<String>? opponent,
    Value<DateTime>? date,
    Value<bool>? isHome,
    Value<String?>? competition,
    Value<String>? status,
    Value<int>? currentPeriod,
    Value<int>? playersOnField,
    Value<int>? numPeriods,
    Value<int>? periodMinutes,
    Value<bool>? unlimitedSubs,
    Value<int>? breakMinutes,
    Value<String?>? formation,
    Value<DateTime?>? finishedAt,
    Value<int?>? importedOurScore,
    Value<int?>? importedRivalScore,
  }) {
    return MatchesCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      opponent: opponent ?? this.opponent,
      date: date ?? this.date,
      isHome: isHome ?? this.isHome,
      competition: competition ?? this.competition,
      status: status ?? this.status,
      currentPeriod: currentPeriod ?? this.currentPeriod,
      playersOnField: playersOnField ?? this.playersOnField,
      numPeriods: numPeriods ?? this.numPeriods,
      periodMinutes: periodMinutes ?? this.periodMinutes,
      unlimitedSubs: unlimitedSubs ?? this.unlimitedSubs,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      formation: formation ?? this.formation,
      finishedAt: finishedAt ?? this.finishedAt,
      importedOurScore: importedOurScore ?? this.importedOurScore,
      importedRivalScore: importedRivalScore ?? this.importedRivalScore,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (teamId.present) {
      map['team_id'] = Variable<int>(teamId.value);
    }
    if (opponent.present) {
      map['opponent'] = Variable<String>(opponent.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (isHome.present) {
      map['is_home'] = Variable<bool>(isHome.value);
    }
    if (competition.present) {
      map['competition'] = Variable<String>(competition.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (currentPeriod.present) {
      map['current_period'] = Variable<int>(currentPeriod.value);
    }
    if (playersOnField.present) {
      map['players_on_field'] = Variable<int>(playersOnField.value);
    }
    if (numPeriods.present) {
      map['num_periods'] = Variable<int>(numPeriods.value);
    }
    if (periodMinutes.present) {
      map['period_minutes'] = Variable<int>(periodMinutes.value);
    }
    if (unlimitedSubs.present) {
      map['unlimited_subs'] = Variable<bool>(unlimitedSubs.value);
    }
    if (breakMinutes.present) {
      map['break_minutes'] = Variable<int>(breakMinutes.value);
    }
    if (formation.present) {
      map['formation'] = Variable<String>(formation.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (importedOurScore.present) {
      map['imported_our_score'] = Variable<int>(importedOurScore.value);
    }
    if (importedRivalScore.present) {
      map['imported_rival_score'] = Variable<int>(importedRivalScore.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('teamId: $teamId, ')
          ..write('opponent: $opponent, ')
          ..write('date: $date, ')
          ..write('isHome: $isHome, ')
          ..write('competition: $competition, ')
          ..write('status: $status, ')
          ..write('currentPeriod: $currentPeriod, ')
          ..write('playersOnField: $playersOnField, ')
          ..write('numPeriods: $numPeriods, ')
          ..write('periodMinutes: $periodMinutes, ')
          ..write('unlimitedSubs: $unlimitedSubs, ')
          ..write('breakMinutes: $breakMinutes, ')
          ..write('formation: $formation, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('importedOurScore: $importedOurScore, ')
          ..write('importedRivalScore: $importedRivalScore')
          ..write(')'))
        .toString();
  }
}

class $MatchPlayersTable extends MatchPlayers
    with TableInfo<$MatchPlayersTable, MatchPlayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _matchNumberMeta = const VerificationMeta(
    'matchNumber',
  );
  @override
  late final GeneratedColumn<int> matchNumber = GeneratedColumn<int>(
    'match_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('substitute'),
  );
  static const VerificationMeta _sentOffMeta = const VerificationMeta(
    'sentOff',
  );
  @override
  late final GeneratedColumn<bool> sentOff = GeneratedColumn<bool>(
    'sent_off',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sent_off" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _yellowCountMeta = const VerificationMeta(
    'yellowCount',
  );
  @override
  late final GeneratedColumn<int> yellowCount = GeneratedColumn<int>(
    'yellow_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fieldSlotMeta = const VerificationMeta(
    'fieldSlot',
  );
  @override
  late final GeneratedColumn<int> fieldSlot = GeneratedColumn<int>(
    'field_slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    matchId,
    playerId,
    matchNumber,
    role,
    sentOff,
    yellowCount,
    fieldSlot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchPlayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('match_number')) {
      context.handle(
        _matchNumberMeta,
        matchNumber.isAcceptableOrUnknown(
          data['match_number']!,
          _matchNumberMeta,
        ),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('sent_off')) {
      context.handle(
        _sentOffMeta,
        sentOff.isAcceptableOrUnknown(data['sent_off']!, _sentOffMeta),
      );
    }
    if (data.containsKey('yellow_count')) {
      context.handle(
        _yellowCountMeta,
        yellowCount.isAcceptableOrUnknown(
          data['yellow_count']!,
          _yellowCountMeta,
        ),
      );
    }
    if (data.containsKey('field_slot')) {
      context.handle(
        _fieldSlotMeta,
        fieldSlot.isAcceptableOrUnknown(data['field_slot']!, _fieldSlotMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {matchId, playerId},
  ];
  @override
  MatchPlayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchPlayerRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      matchNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_number'],
      ),
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      sentOff: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sent_off'],
      )!,
      yellowCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yellow_count'],
      )!,
      fieldSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}field_slot'],
      ),
    );
  }

  @override
  $MatchPlayersTable createAlias(String alias) {
    return $MatchPlayersTable(attachedDatabase, alias);
  }
}

class MatchPlayerRow extends DataClass implements Insertable<MatchPlayerRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int matchId;
  final int playerId;
  final int? matchNumber;
  final String role;
  final bool sentOff;
  final int yellowCount;
  final int? fieldSlot;
  const MatchPlayerRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.matchId,
    required this.playerId,
    this.matchNumber,
    required this.role,
    required this.sentOff,
    required this.yellowCount,
    this.fieldSlot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['player_id'] = Variable<int>(playerId);
    if (!nullToAbsent || matchNumber != null) {
      map['match_number'] = Variable<int>(matchNumber);
    }
    map['role'] = Variable<String>(role);
    map['sent_off'] = Variable<bool>(sentOff);
    map['yellow_count'] = Variable<int>(yellowCount);
    if (!nullToAbsent || fieldSlot != null) {
      map['field_slot'] = Variable<int>(fieldSlot);
    }
    return map;
  }

  MatchPlayersCompanion toCompanion(bool nullToAbsent) {
    return MatchPlayersCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      matchId: Value(matchId),
      playerId: Value(playerId),
      matchNumber: matchNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(matchNumber),
      role: Value(role),
      sentOff: Value(sentOff),
      yellowCount: Value(yellowCount),
      fieldSlot: fieldSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldSlot),
    );
  }

  factory MatchPlayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchPlayerRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      playerId: serializer.fromJson<int>(json['playerId']),
      matchNumber: serializer.fromJson<int?>(json['matchNumber']),
      role: serializer.fromJson<String>(json['role']),
      sentOff: serializer.fromJson<bool>(json['sentOff']),
      yellowCount: serializer.fromJson<int>(json['yellowCount']),
      fieldSlot: serializer.fromJson<int?>(json['fieldSlot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'playerId': serializer.toJson<int>(playerId),
      'matchNumber': serializer.toJson<int?>(matchNumber),
      'role': serializer.toJson<String>(role),
      'sentOff': serializer.toJson<bool>(sentOff),
      'yellowCount': serializer.toJson<int>(yellowCount),
      'fieldSlot': serializer.toJson<int?>(fieldSlot),
    };
  }

  MatchPlayerRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? matchId,
    int? playerId,
    Value<int?> matchNumber = const Value.absent(),
    String? role,
    bool? sentOff,
    int? yellowCount,
    Value<int?> fieldSlot = const Value.absent(),
  }) => MatchPlayerRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    playerId: playerId ?? this.playerId,
    matchNumber: matchNumber.present ? matchNumber.value : this.matchNumber,
    role: role ?? this.role,
    sentOff: sentOff ?? this.sentOff,
    yellowCount: yellowCount ?? this.yellowCount,
    fieldSlot: fieldSlot.present ? fieldSlot.value : this.fieldSlot,
  );
  MatchPlayerRow copyWithCompanion(MatchPlayersCompanion data) {
    return MatchPlayerRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      matchNumber: data.matchNumber.present
          ? data.matchNumber.value
          : this.matchNumber,
      role: data.role.present ? data.role.value : this.role,
      sentOff: data.sentOff.present ? data.sentOff.value : this.sentOff,
      yellowCount: data.yellowCount.present
          ? data.yellowCount.value
          : this.yellowCount,
      fieldSlot: data.fieldSlot.present ? data.fieldSlot.value : this.fieldSlot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchPlayerRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('playerId: $playerId, ')
          ..write('matchNumber: $matchNumber, ')
          ..write('role: $role, ')
          ..write('sentOff: $sentOff, ')
          ..write('yellowCount: $yellowCount, ')
          ..write('fieldSlot: $fieldSlot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    dirty,
    rev,
    id,
    matchId,
    playerId,
    matchNumber,
    role,
    sentOff,
    yellowCount,
    fieldSlot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchPlayerRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.playerId == this.playerId &&
          other.matchNumber == this.matchNumber &&
          other.role == this.role &&
          other.sentOff == this.sentOff &&
          other.yellowCount == this.yellowCount &&
          other.fieldSlot == this.fieldSlot);
}

class MatchPlayersCompanion extends UpdateCompanion<MatchPlayerRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> playerId;
  final Value<int?> matchNumber;
  final Value<String> role;
  final Value<bool> sentOff;
  final Value<int> yellowCount;
  final Value<int?> fieldSlot;
  const MatchPlayersCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.matchNumber = const Value.absent(),
    this.role = const Value.absent(),
    this.sentOff = const Value.absent(),
    this.yellowCount = const Value.absent(),
    this.fieldSlot = const Value.absent(),
  });
  MatchPlayersCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int matchId,
    required int playerId,
    this.matchNumber = const Value.absent(),
    this.role = const Value.absent(),
    this.sentOff = const Value.absent(),
    this.yellowCount = const Value.absent(),
    this.fieldSlot = const Value.absent(),
  }) : matchId = Value(matchId),
       playerId = Value(playerId);
  static Insertable<MatchPlayerRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? playerId,
    Expression<int>? matchNumber,
    Expression<String>? role,
    Expression<bool>? sentOff,
    Expression<int>? yellowCount,
    Expression<int>? fieldSlot,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (playerId != null) 'player_id': playerId,
      if (matchNumber != null) 'match_number': matchNumber,
      if (role != null) 'role': role,
      if (sentOff != null) 'sent_off': sentOff,
      if (yellowCount != null) 'yellow_count': yellowCount,
      if (fieldSlot != null) 'field_slot': fieldSlot,
    });
  }

  MatchPlayersCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? playerId,
    Value<int?>? matchNumber,
    Value<String>? role,
    Value<bool>? sentOff,
    Value<int>? yellowCount,
    Value<int?>? fieldSlot,
  }) {
    return MatchPlayersCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      playerId: playerId ?? this.playerId,
      matchNumber: matchNumber ?? this.matchNumber,
      role: role ?? this.role,
      sentOff: sentOff ?? this.sentOff,
      yellowCount: yellowCount ?? this.yellowCount,
      fieldSlot: fieldSlot ?? this.fieldSlot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (matchNumber.present) {
      map['match_number'] = Variable<int>(matchNumber.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (sentOff.present) {
      map['sent_off'] = Variable<bool>(sentOff.value);
    }
    if (yellowCount.present) {
      map['yellow_count'] = Variable<int>(yellowCount.value);
    }
    if (fieldSlot.present) {
      map['field_slot'] = Variable<int>(fieldSlot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchPlayersCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('playerId: $playerId, ')
          ..write('matchNumber: $matchNumber, ')
          ..write('role: $role, ')
          ..write('sentOff: $sentOff, ')
          ..write('yellowCount: $yellowCount, ')
          ..write('fieldSlot: $fieldSlot')
          ..write(')'))
        .toString();
  }
}

class $MatchPeriodsTable extends MatchPeriods
    with TableInfo<$MatchPeriodsTable, PeriodRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchPeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _indexMeta = const VerificationMeta('index');
  @override
  late final GeneratedColumn<int> index = GeneratedColumn<int>(
    'index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    matchId,
    index,
    startedAt,
    endedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeriodRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('index')) {
      context.handle(
        _indexMeta,
        index.isAcceptableOrUnknown(data['index']!, _indexMeta),
      );
    } else if (isInserting) {
      context.missing(_indexMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeriodRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      index: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}index'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
    );
  }

  @override
  $MatchPeriodsTable createAlias(String alias) {
    return $MatchPeriodsTable(attachedDatabase, alias);
  }
}

class PeriodRow extends DataClass implements Insertable<PeriodRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int matchId;
  final int index;
  final DateTime startedAt;
  final DateTime? endedAt;
  const PeriodRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.matchId,
    required this.index,
    required this.startedAt,
    this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['index'] = Variable<int>(index);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    return map;
  }

  MatchPeriodsCompanion toCompanion(bool nullToAbsent) {
    return MatchPeriodsCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      matchId: Value(matchId),
      index: Value(index),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
    );
  }

  factory PeriodRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      index: serializer.fromJson<int>(json['index']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'index': serializer.toJson<int>(index),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
    };
  }

  PeriodRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? matchId,
    int? index,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
  }) => PeriodRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    index: index ?? this.index,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
  );
  PeriodRow copyWithCompanion(MatchPeriodsCompanion data) {
    return PeriodRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      index: data.index.present ? data.index.value : this.index,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('index: $index, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, dirty, rev, id, matchId, index, startedAt, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.index == this.index &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt);
}

class MatchPeriodsCompanion extends UpdateCompanion<PeriodRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> matchId;
  final Value<int> index;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  const MatchPeriodsCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.index = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
  });
  MatchPeriodsCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int matchId,
    required int index,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
  }) : matchId = Value(matchId),
       index = Value(index),
       startedAt = Value(startedAt);
  static Insertable<PeriodRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<int>? index,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (index != null) 'index': index,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
    });
  }

  MatchPeriodsCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? matchId,
    Value<int>? index,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
  }) {
    return MatchPeriodsCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      index: index ?? this.index,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (index.present) {
      map['index'] = Variable<int>(index.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchPeriodsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('index: $index, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }
}

class $PeriodPausesTable extends PeriodPauses
    with TableInfo<$PeriodPausesTable, PauseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodPausesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES match_periods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resumedAtMeta = const VerificationMeta(
    'resumedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resumedAt = GeneratedColumn<DateTime>(
    'resumed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    periodId,
    pausedAt,
    resumedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'period_pauses';
  @override
  VerificationContext validateIntegrity(
    Insertable<PauseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_periodIdMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pausedAtMeta);
    }
    if (data.containsKey('resumed_at')) {
      context.handle(
        _resumedAtMeta,
        resumedAt.isAcceptableOrUnknown(data['resumed_at']!, _resumedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PauseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PauseRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      )!,
      resumedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resumed_at'],
      ),
    );
  }

  @override
  $PeriodPausesTable createAlias(String alias) {
    return $PeriodPausesTable(attachedDatabase, alias);
  }
}

class PauseRow extends DataClass implements Insertable<PauseRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int periodId;
  final DateTime pausedAt;
  final DateTime? resumedAt;
  const PauseRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.periodId,
    required this.pausedAt,
    this.resumedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['period_id'] = Variable<int>(periodId);
    map['paused_at'] = Variable<DateTime>(pausedAt);
    if (!nullToAbsent || resumedAt != null) {
      map['resumed_at'] = Variable<DateTime>(resumedAt);
    }
    return map;
  }

  PeriodPausesCompanion toCompanion(bool nullToAbsent) {
    return PeriodPausesCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      periodId: Value(periodId),
      pausedAt: Value(pausedAt),
      resumedAt: resumedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resumedAt),
    );
  }

  factory PauseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PauseRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      periodId: serializer.fromJson<int>(json['periodId']),
      pausedAt: serializer.fromJson<DateTime>(json['pausedAt']),
      resumedAt: serializer.fromJson<DateTime?>(json['resumedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'periodId': serializer.toJson<int>(periodId),
      'pausedAt': serializer.toJson<DateTime>(pausedAt),
      'resumedAt': serializer.toJson<DateTime?>(resumedAt),
    };
  }

  PauseRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? periodId,
    DateTime? pausedAt,
    Value<DateTime?> resumedAt = const Value.absent(),
  }) => PauseRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    pausedAt: pausedAt ?? this.pausedAt,
    resumedAt: resumedAt.present ? resumedAt.value : this.resumedAt,
  );
  PauseRow copyWithCompanion(PeriodPausesCompanion data) {
    return PauseRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      resumedAt: data.resumedAt.present ? data.resumedAt.value : this.resumedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PauseRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('resumedAt: $resumedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, dirty, rev, id, periodId, pausedAt, resumedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PauseRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.pausedAt == this.pausedAt &&
          other.resumedAt == this.resumedAt);
}

class PeriodPausesCompanion extends UpdateCompanion<PauseRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> periodId;
  final Value<DateTime> pausedAt;
  final Value<DateTime?> resumedAt;
  const PeriodPausesCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.resumedAt = const Value.absent(),
  });
  PeriodPausesCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int periodId,
    required DateTime pausedAt,
    this.resumedAt = const Value.absent(),
  }) : periodId = Value(periodId),
       pausedAt = Value(pausedAt);
  static Insertable<PauseRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? periodId,
    Expression<DateTime>? pausedAt,
    Expression<DateTime>? resumedAt,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (resumedAt != null) 'resumed_at': resumedAt,
    });
  }

  PeriodPausesCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? periodId,
    Value<DateTime>? pausedAt,
    Value<DateTime?>? resumedAt,
  }) {
    return PeriodPausesCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      pausedAt: pausedAt ?? this.pausedAt,
      resumedAt: resumedAt ?? this.resumedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (resumedAt.present) {
      map['resumed_at'] = Variable<DateTime>(resumedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodPausesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('resumedAt: $resumedAt')
          ..write(')'))
        .toString();
  }
}

class $PlayerStintsTable extends PlayerStints
    with TableInfo<$PlayerStintsTable, StintRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerStintsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchPlayerIdMeta = const VerificationMeta(
    'matchPlayerId',
  );
  @override
  late final GeneratedColumn<int> matchPlayerId = GeneratedColumn<int>(
    'match_player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES match_players (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _enterSecondMeta = const VerificationMeta(
    'enterSecond',
  );
  @override
  late final GeneratedColumn<int> enterSecond = GeneratedColumn<int>(
    'enter_second',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exitSecondMeta = const VerificationMeta(
    'exitSecond',
  );
  @override
  late final GeneratedColumn<int> exitSecond = GeneratedColumn<int>(
    'exit_second',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<int> period = GeneratedColumn<int>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _closedByPeriodMeta = const VerificationMeta(
    'closedByPeriod',
  );
  @override
  late final GeneratedColumn<bool> closedByPeriod = GeneratedColumn<bool>(
    'closed_by_period',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed_by_period" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    matchPlayerId,
    enterSecond,
    exitSecond,
    period,
    closedByPeriod,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_stints';
  @override
  VerificationContext validateIntegrity(
    Insertable<StintRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_player_id')) {
      context.handle(
        _matchPlayerIdMeta,
        matchPlayerId.isAcceptableOrUnknown(
          data['match_player_id']!,
          _matchPlayerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchPlayerIdMeta);
    }
    if (data.containsKey('enter_second')) {
      context.handle(
        _enterSecondMeta,
        enterSecond.isAcceptableOrUnknown(
          data['enter_second']!,
          _enterSecondMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_enterSecondMeta);
    }
    if (data.containsKey('exit_second')) {
      context.handle(
        _exitSecondMeta,
        exitSecond.isAcceptableOrUnknown(data['exit_second']!, _exitSecondMeta),
      );
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    }
    if (data.containsKey('closed_by_period')) {
      context.handle(
        _closedByPeriodMeta,
        closedByPeriod.isAcceptableOrUnknown(
          data['closed_by_period']!,
          _closedByPeriodMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StintRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StintRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_player_id'],
      )!,
      enterSecond: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enter_second'],
      )!,
      exitSecond: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exit_second'],
      ),
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period'],
      )!,
      closedByPeriod: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed_by_period'],
      )!,
    );
  }

  @override
  $PlayerStintsTable createAlias(String alias) {
    return $PlayerStintsTable(attachedDatabase, alias);
  }
}

class StintRow extends DataClass implements Insertable<StintRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int matchPlayerId;
  final int enterSecond;
  final int? exitSecond;
  final int period;
  final bool closedByPeriod;
  const StintRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.matchPlayerId,
    required this.enterSecond,
    this.exitSecond,
    required this.period,
    required this.closedByPeriod,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['match_player_id'] = Variable<int>(matchPlayerId);
    map['enter_second'] = Variable<int>(enterSecond);
    if (!nullToAbsent || exitSecond != null) {
      map['exit_second'] = Variable<int>(exitSecond);
    }
    map['period'] = Variable<int>(period);
    map['closed_by_period'] = Variable<bool>(closedByPeriod);
    return map;
  }

  PlayerStintsCompanion toCompanion(bool nullToAbsent) {
    return PlayerStintsCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      matchPlayerId: Value(matchPlayerId),
      enterSecond: Value(enterSecond),
      exitSecond: exitSecond == null && nullToAbsent
          ? const Value.absent()
          : Value(exitSecond),
      period: Value(period),
      closedByPeriod: Value(closedByPeriod),
    );
  }

  factory StintRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StintRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      matchPlayerId: serializer.fromJson<int>(json['matchPlayerId']),
      enterSecond: serializer.fromJson<int>(json['enterSecond']),
      exitSecond: serializer.fromJson<int?>(json['exitSecond']),
      period: serializer.fromJson<int>(json['period']),
      closedByPeriod: serializer.fromJson<bool>(json['closedByPeriod']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'matchPlayerId': serializer.toJson<int>(matchPlayerId),
      'enterSecond': serializer.toJson<int>(enterSecond),
      'exitSecond': serializer.toJson<int?>(exitSecond),
      'period': serializer.toJson<int>(period),
      'closedByPeriod': serializer.toJson<bool>(closedByPeriod),
    };
  }

  StintRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? matchPlayerId,
    int? enterSecond,
    Value<int?> exitSecond = const Value.absent(),
    int? period,
    bool? closedByPeriod,
  }) => StintRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    matchPlayerId: matchPlayerId ?? this.matchPlayerId,
    enterSecond: enterSecond ?? this.enterSecond,
    exitSecond: exitSecond.present ? exitSecond.value : this.exitSecond,
    period: period ?? this.period,
    closedByPeriod: closedByPeriod ?? this.closedByPeriod,
  );
  StintRow copyWithCompanion(PlayerStintsCompanion data) {
    return StintRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      matchPlayerId: data.matchPlayerId.present
          ? data.matchPlayerId.value
          : this.matchPlayerId,
      enterSecond: data.enterSecond.present
          ? data.enterSecond.value
          : this.enterSecond,
      exitSecond: data.exitSecond.present
          ? data.exitSecond.value
          : this.exitSecond,
      period: data.period.present ? data.period.value : this.period,
      closedByPeriod: data.closedByPeriod.present
          ? data.closedByPeriod.value
          : this.closedByPeriod,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StintRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchPlayerId: $matchPlayerId, ')
          ..write('enterSecond: $enterSecond, ')
          ..write('exitSecond: $exitSecond, ')
          ..write('period: $period, ')
          ..write('closedByPeriod: $closedByPeriod')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    dirty,
    rev,
    id,
    matchPlayerId,
    enterSecond,
    exitSecond,
    period,
    closedByPeriod,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StintRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.matchPlayerId == this.matchPlayerId &&
          other.enterSecond == this.enterSecond &&
          other.exitSecond == this.exitSecond &&
          other.period == this.period &&
          other.closedByPeriod == this.closedByPeriod);
}

class PlayerStintsCompanion extends UpdateCompanion<StintRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> matchPlayerId;
  final Value<int> enterSecond;
  final Value<int?> exitSecond;
  final Value<int> period;
  final Value<bool> closedByPeriod;
  const PlayerStintsCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.matchPlayerId = const Value.absent(),
    this.enterSecond = const Value.absent(),
    this.exitSecond = const Value.absent(),
    this.period = const Value.absent(),
    this.closedByPeriod = const Value.absent(),
  });
  PlayerStintsCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int matchPlayerId,
    required int enterSecond,
    this.exitSecond = const Value.absent(),
    this.period = const Value.absent(),
    this.closedByPeriod = const Value.absent(),
  }) : matchPlayerId = Value(matchPlayerId),
       enterSecond = Value(enterSecond);
  static Insertable<StintRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? matchPlayerId,
    Expression<int>? enterSecond,
    Expression<int>? exitSecond,
    Expression<int>? period,
    Expression<bool>? closedByPeriod,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (matchPlayerId != null) 'match_player_id': matchPlayerId,
      if (enterSecond != null) 'enter_second': enterSecond,
      if (exitSecond != null) 'exit_second': exitSecond,
      if (period != null) 'period': period,
      if (closedByPeriod != null) 'closed_by_period': closedByPeriod,
    });
  }

  PlayerStintsCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? matchPlayerId,
    Value<int>? enterSecond,
    Value<int?>? exitSecond,
    Value<int>? period,
    Value<bool>? closedByPeriod,
  }) {
    return PlayerStintsCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      matchPlayerId: matchPlayerId ?? this.matchPlayerId,
      enterSecond: enterSecond ?? this.enterSecond,
      exitSecond: exitSecond ?? this.exitSecond,
      period: period ?? this.period,
      closedByPeriod: closedByPeriod ?? this.closedByPeriod,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchPlayerId.present) {
      map['match_player_id'] = Variable<int>(matchPlayerId.value);
    }
    if (enterSecond.present) {
      map['enter_second'] = Variable<int>(enterSecond.value);
    }
    if (exitSecond.present) {
      map['exit_second'] = Variable<int>(exitSecond.value);
    }
    if (period.present) {
      map['period'] = Variable<int>(period.value);
    }
    if (closedByPeriod.present) {
      map['closed_by_period'] = Variable<bool>(closedByPeriod.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerStintsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchPlayerId: $matchPlayerId, ')
          ..write('enterSecond: $enterSecond, ')
          ..write('exitSecond: $exitSecond, ')
          ..write('period: $period, ')
          ..write('closedByPeriod: $closedByPeriod')
          ..write(')'))
        .toString();
  }
}

class $MatchEventsTable extends MatchEvents
    with TableInfo<$MatchEventsTable, EventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES matches (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _secondMeta = const VerificationMeta('second');
  @override
  late final GeneratedColumn<int> second = GeneratedColumn<int>(
    'second',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<int> period = GeneratedColumn<int>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _matchPlayer1IdMeta = const VerificationMeta(
    'matchPlayer1Id',
  );
  @override
  late final GeneratedColumn<int> matchPlayer1Id = GeneratedColumn<int>(
    'match_player1_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchPlayer2IdMeta = const VerificationMeta(
    'matchPlayer2Id',
  );
  @override
  late final GeneratedColumn<int> matchPlayer2Id = GeneratedColumn<int>(
    'match_player2_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stintOutIdMeta = const VerificationMeta(
    'stintOutId',
  );
  @override
  late final GeneratedColumn<int> stintOutId = GeneratedColumn<int>(
    'stint_out_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stintInIdMeta = const VerificationMeta(
    'stintInId',
  );
  @override
  late final GeneratedColumn<int> stintInId = GeneratedColumn<int>(
    'stint_in_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    dirty,
    rev,
    id,
    matchId,
    type,
    second,
    period,
    matchPlayer1Id,
    matchPlayer2Id,
    stintOutId,
    stintInId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('second')) {
      context.handle(
        _secondMeta,
        second.isAcceptableOrUnknown(data['second']!, _secondMeta),
      );
    } else if (isInserting) {
      context.missing(_secondMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    }
    if (data.containsKey('match_player1_id')) {
      context.handle(
        _matchPlayer1IdMeta,
        matchPlayer1Id.isAcceptableOrUnknown(
          data['match_player1_id']!,
          _matchPlayer1IdMeta,
        ),
      );
    }
    if (data.containsKey('match_player2_id')) {
      context.handle(
        _matchPlayer2IdMeta,
        matchPlayer2Id.isAcceptableOrUnknown(
          data['match_player2_id']!,
          _matchPlayer2IdMeta,
        ),
      );
    }
    if (data.containsKey('stint_out_id')) {
      context.handle(
        _stintOutIdMeta,
        stintOutId.isAcceptableOrUnknown(
          data['stint_out_id']!,
          _stintOutIdMeta,
        ),
      );
    }
    if (data.containsKey('stint_in_id')) {
      context.handle(
        _stintInIdMeta,
        stintInId.isAcceptableOrUnknown(data['stint_in_id']!, _stintInIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      second: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}second'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period'],
      )!,
      matchPlayer1Id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_player1_id'],
      ),
      matchPlayer2Id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_player2_id'],
      ),
      stintOutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stint_out_id'],
      ),
      stintInId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stint_in_id'],
      ),
    );
  }

  @override
  $MatchEventsTable createAlias(String alias) {
    return $MatchEventsTable(attachedDatabase, alias);
  }
}

class EventRow extends DataClass implements Insertable<EventRow> {
  final String? uuid;
  final bool dirty;
  final int rev;
  final int id;
  final int matchId;
  final String type;
  final int second;
  final int period;
  final int? matchPlayer1Id;
  final int? matchPlayer2Id;
  final int? stintOutId;
  final int? stintInId;
  const EventRow({
    this.uuid,
    required this.dirty,
    required this.rev,
    required this.id,
    required this.matchId,
    required this.type,
    required this.second,
    required this.period,
    this.matchPlayer1Id,
    this.matchPlayer2Id,
    this.stintOutId,
    this.stintInId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['id'] = Variable<int>(id);
    map['match_id'] = Variable<int>(matchId);
    map['type'] = Variable<String>(type);
    map['second'] = Variable<int>(second);
    map['period'] = Variable<int>(period);
    if (!nullToAbsent || matchPlayer1Id != null) {
      map['match_player1_id'] = Variable<int>(matchPlayer1Id);
    }
    if (!nullToAbsent || matchPlayer2Id != null) {
      map['match_player2_id'] = Variable<int>(matchPlayer2Id);
    }
    if (!nullToAbsent || stintOutId != null) {
      map['stint_out_id'] = Variable<int>(stintOutId);
    }
    if (!nullToAbsent || stintInId != null) {
      map['stint_in_id'] = Variable<int>(stintInId);
    }
    return map;
  }

  MatchEventsCompanion toCompanion(bool nullToAbsent) {
    return MatchEventsCompanion(
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      dirty: Value(dirty),
      rev: Value(rev),
      id: Value(id),
      matchId: Value(matchId),
      type: Value(type),
      second: Value(second),
      period: Value(period),
      matchPlayer1Id: matchPlayer1Id == null && nullToAbsent
          ? const Value.absent()
          : Value(matchPlayer1Id),
      matchPlayer2Id: matchPlayer2Id == null && nullToAbsent
          ? const Value.absent()
          : Value(matchPlayer2Id),
      stintOutId: stintOutId == null && nullToAbsent
          ? const Value.absent()
          : Value(stintOutId),
      stintInId: stintInId == null && nullToAbsent
          ? const Value.absent()
          : Value(stintInId),
    );
  }

  factory EventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventRow(
      uuid: serializer.fromJson<String?>(json['uuid']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      id: serializer.fromJson<int>(json['id']),
      matchId: serializer.fromJson<int>(json['matchId']),
      type: serializer.fromJson<String>(json['type']),
      second: serializer.fromJson<int>(json['second']),
      period: serializer.fromJson<int>(json['period']),
      matchPlayer1Id: serializer.fromJson<int?>(json['matchPlayer1Id']),
      matchPlayer2Id: serializer.fromJson<int?>(json['matchPlayer2Id']),
      stintOutId: serializer.fromJson<int?>(json['stintOutId']),
      stintInId: serializer.fromJson<int?>(json['stintInId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String?>(uuid),
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'id': serializer.toJson<int>(id),
      'matchId': serializer.toJson<int>(matchId),
      'type': serializer.toJson<String>(type),
      'second': serializer.toJson<int>(second),
      'period': serializer.toJson<int>(period),
      'matchPlayer1Id': serializer.toJson<int?>(matchPlayer1Id),
      'matchPlayer2Id': serializer.toJson<int?>(matchPlayer2Id),
      'stintOutId': serializer.toJson<int?>(stintOutId),
      'stintInId': serializer.toJson<int?>(stintInId),
    };
  }

  EventRow copyWith({
    Value<String?> uuid = const Value.absent(),
    bool? dirty,
    int? rev,
    int? id,
    int? matchId,
    String? type,
    int? second,
    int? period,
    Value<int?> matchPlayer1Id = const Value.absent(),
    Value<int?> matchPlayer2Id = const Value.absent(),
    Value<int?> stintOutId = const Value.absent(),
    Value<int?> stintInId = const Value.absent(),
  }) => EventRow(
    uuid: uuid.present ? uuid.value : this.uuid,
    dirty: dirty ?? this.dirty,
    rev: rev ?? this.rev,
    id: id ?? this.id,
    matchId: matchId ?? this.matchId,
    type: type ?? this.type,
    second: second ?? this.second,
    period: period ?? this.period,
    matchPlayer1Id: matchPlayer1Id.present
        ? matchPlayer1Id.value
        : this.matchPlayer1Id,
    matchPlayer2Id: matchPlayer2Id.present
        ? matchPlayer2Id.value
        : this.matchPlayer2Id,
    stintOutId: stintOutId.present ? stintOutId.value : this.stintOutId,
    stintInId: stintInId.present ? stintInId.value : this.stintInId,
  );
  EventRow copyWithCompanion(MatchEventsCompanion data) {
    return EventRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      id: data.id.present ? data.id.value : this.id,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      type: data.type.present ? data.type.value : this.type,
      second: data.second.present ? data.second.value : this.second,
      period: data.period.present ? data.period.value : this.period,
      matchPlayer1Id: data.matchPlayer1Id.present
          ? data.matchPlayer1Id.value
          : this.matchPlayer1Id,
      matchPlayer2Id: data.matchPlayer2Id.present
          ? data.matchPlayer2Id.value
          : this.matchPlayer2Id,
      stintOutId: data.stintOutId.present
          ? data.stintOutId.value
          : this.stintOutId,
      stintInId: data.stintInId.present ? data.stintInId.value : this.stintInId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventRow(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('type: $type, ')
          ..write('second: $second, ')
          ..write('period: $period, ')
          ..write('matchPlayer1Id: $matchPlayer1Id, ')
          ..write('matchPlayer2Id: $matchPlayer2Id, ')
          ..write('stintOutId: $stintOutId, ')
          ..write('stintInId: $stintInId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    dirty,
    rev,
    id,
    matchId,
    type,
    second,
    period,
    matchPlayer1Id,
    matchPlayer2Id,
    stintOutId,
    stintInId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventRow &&
          other.uuid == this.uuid &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.id == this.id &&
          other.matchId == this.matchId &&
          other.type == this.type &&
          other.second == this.second &&
          other.period == this.period &&
          other.matchPlayer1Id == this.matchPlayer1Id &&
          other.matchPlayer2Id == this.matchPlayer2Id &&
          other.stintOutId == this.stintOutId &&
          other.stintInId == this.stintInId);
}

class MatchEventsCompanion extends UpdateCompanion<EventRow> {
  final Value<String?> uuid;
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<int> id;
  final Value<int> matchId;
  final Value<String> type;
  final Value<int> second;
  final Value<int> period;
  final Value<int?> matchPlayer1Id;
  final Value<int?> matchPlayer2Id;
  final Value<int?> stintOutId;
  final Value<int?> stintInId;
  const MatchEventsCompanion({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    this.matchId = const Value.absent(),
    this.type = const Value.absent(),
    this.second = const Value.absent(),
    this.period = const Value.absent(),
    this.matchPlayer1Id = const Value.absent(),
    this.matchPlayer2Id = const Value.absent(),
    this.stintOutId = const Value.absent(),
    this.stintInId = const Value.absent(),
  });
  MatchEventsCompanion.insert({
    this.uuid = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.id = const Value.absent(),
    required int matchId,
    required String type,
    required int second,
    this.period = const Value.absent(),
    this.matchPlayer1Id = const Value.absent(),
    this.matchPlayer2Id = const Value.absent(),
    this.stintOutId = const Value.absent(),
    this.stintInId = const Value.absent(),
  }) : matchId = Value(matchId),
       type = Value(type),
       second = Value(second);
  static Insertable<EventRow> custom({
    Expression<String>? uuid,
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<int>? id,
    Expression<int>? matchId,
    Expression<String>? type,
    Expression<int>? second,
    Expression<int>? period,
    Expression<int>? matchPlayer1Id,
    Expression<int>? matchPlayer2Id,
    Expression<int>? stintOutId,
    Expression<int>? stintInId,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (id != null) 'id': id,
      if (matchId != null) 'match_id': matchId,
      if (type != null) 'type': type,
      if (second != null) 'second': second,
      if (period != null) 'period': period,
      if (matchPlayer1Id != null) 'match_player1_id': matchPlayer1Id,
      if (matchPlayer2Id != null) 'match_player2_id': matchPlayer2Id,
      if (stintOutId != null) 'stint_out_id': stintOutId,
      if (stintInId != null) 'stint_in_id': stintInId,
    });
  }

  MatchEventsCompanion copyWith({
    Value<String?>? uuid,
    Value<bool>? dirty,
    Value<int>? rev,
    Value<int>? id,
    Value<int>? matchId,
    Value<String>? type,
    Value<int>? second,
    Value<int>? period,
    Value<int?>? matchPlayer1Id,
    Value<int?>? matchPlayer2Id,
    Value<int?>? stintOutId,
    Value<int?>? stintInId,
  }) {
    return MatchEventsCompanion(
      uuid: uuid ?? this.uuid,
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      type: type ?? this.type,
      second: second ?? this.second,
      period: period ?? this.period,
      matchPlayer1Id: matchPlayer1Id ?? this.matchPlayer1Id,
      matchPlayer2Id: matchPlayer2Id ?? this.matchPlayer2Id,
      stintOutId: stintOutId ?? this.stintOutId,
      stintInId: stintInId ?? this.stintInId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (second.present) {
      map['second'] = Variable<int>(second.value);
    }
    if (period.present) {
      map['period'] = Variable<int>(period.value);
    }
    if (matchPlayer1Id.present) {
      map['match_player1_id'] = Variable<int>(matchPlayer1Id.value);
    }
    if (matchPlayer2Id.present) {
      map['match_player2_id'] = Variable<int>(matchPlayer2Id.value);
    }
    if (stintOutId.present) {
      map['stint_out_id'] = Variable<int>(stintOutId.value);
    }
    if (stintInId.present) {
      map['stint_in_id'] = Variable<int>(stintInId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchEventsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('id: $id, ')
          ..write('matchId: $matchId, ')
          ..write('type: $type, ')
          ..write('second: $second, ')
          ..write('period: $period, ')
          ..write('matchPlayer1Id: $matchPlayer1Id, ')
          ..write('matchPlayer2Id: $matchPlayer2Id, ')
          ..write('stintOutId: $stintOutId, ')
          ..write('stintInId: $stintInId')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dirty, rev, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final bool dirty;
  final int rev;
  final String key;
  final String value;
  const SettingRow({
    required this.dirty,
    required this.rev,
    required this.key,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dirty'] = Variable<bool>(dirty);
    map['rev'] = Variable<int>(rev);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      dirty: Value(dirty),
      rev: Value(rev),
      key: Value(key),
      value: Value(value),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      dirty: serializer.fromJson<bool>(json['dirty']),
      rev: serializer.fromJson<int>(json['rev']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dirty': serializer.toJson<bool>(dirty),
      'rev': serializer.toJson<int>(rev),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({bool? dirty, int? rev, String? key, String? value}) =>
      SettingRow(
        dirty: dirty ?? this.dirty,
        rev: rev ?? this.rev,
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      rev: data.rev.present ? data.rev.value : this.rev,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dirty, rev, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.dirty == this.dirty &&
          other.rev == this.rev &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<bool> dirty;
  final Value<int> rev;
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.dirty = const Value.absent(),
    this.rev = const Value.absent(),
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<bool>? dirty,
    Expression<int>? rev,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dirty != null) 'dirty': dirty,
      if (rev != null) 'rev': rev,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<bool>? dirty,
    Value<int>? rev,
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      dirty: dirty ?? this.dirty,
      rev: rev ?? this.rev,
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('dirty: $dirty, ')
          ..write('rev: $rev, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TeamsTable teams = $TeamsTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $MatchPlayersTable matchPlayers = $MatchPlayersTable(this);
  late final $MatchPeriodsTable matchPeriods = $MatchPeriodsTable(this);
  late final $PeriodPausesTable periodPauses = $PeriodPausesTable(this);
  late final $PlayerStintsTable playerStints = $PlayerStintsTable(this);
  late final $MatchEventsTable matchEvents = $MatchEventsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    teams,
    players,
    matches,
    matchPlayers,
    matchPeriods,
    periodPauses,
    playerStints,
    matchEvents,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'teams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'teams',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('matches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_players', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_periods', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'match_periods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('period_pauses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'match_players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_stints', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'matches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('match_events', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TeamsTableCreateCompanionBuilder =
    TeamsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required String name,
      Value<String> category,
      Value<DateTime> createdAt,
    });
typedef $$TeamsTableUpdateCompanionBuilder =
    TeamsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<String> name,
      Value<String> category,
      Value<DateTime> createdAt,
    });

final class $$TeamsTableReferences
    extends BaseReferences<_$AppDatabase, $TeamsTable, TeamRow> {
  $$TeamsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlayersTable, List<PlayerRow>> _playersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.players,
    aliasName: 'teams__id__players__team_id',
  );

  $$PlayersTableProcessedTableManager get playersRefs {
    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.teamId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchesTable, List<MatchRow>> _matchesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.matches,
    aliasName: 'teams__id__matches__team_id',
  );

  $$MatchesTableProcessedTableManager get matchesRefs {
    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.teamId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TeamsTableFilterComposer extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playersRefs(
    Expression<bool> Function($$PlayersTableFilterComposer f) f,
  ) {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchesRefs(
    Expression<bool> Function($$MatchesTableFilterComposer f) f,
  ) {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TeamsTableOrderingComposer
    extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TeamsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeamsTable> {
  $$TeamsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> playersRefs<T extends Object>(
    Expression<T> Function($$PlayersTableAnnotationComposer a) f,
  ) {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchesRefs<T extends Object>(
    Expression<T> Function($$MatchesTableAnnotationComposer a) f,
  ) {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.teamId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TeamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeamsTable,
          TeamRow,
          $$TeamsTableFilterComposer,
          $$TeamsTableOrderingComposer,
          $$TeamsTableAnnotationComposer,
          $$TeamsTableCreateCompanionBuilder,
          $$TeamsTableUpdateCompanionBuilder,
          (TeamRow, $$TeamsTableReferences),
          TeamRow,
          PrefetchHooks Function({bool playersRefs, bool matchesRefs})
        > {
  $$TeamsTableTableManager(_$AppDatabase db, $TeamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TeamsCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                name: name,
                category: category,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> category = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TeamsCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                name: name,
                category: category,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeamsTable, TeamRow>(table),
                  $$TeamsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playersRefs = false, matchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (playersRefs) db.players,
                if (matchesRefs) db.matches,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (playersRefs)
                    await $_getPrefetchedDataByColumns<
                      TeamRow,
                      $TeamsTable,
                      PlayerRow,
                      $PlayersTable
                    >(
                      currentTable: table,
                      referencedTable: $$TeamsTableReferences._playersRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TeamsTableReferences(db, table, p0).playersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'team_id',
                      typedResults: items,
                    ),
                  if (matchesRefs)
                    await $_getPrefetchedDataByColumns<
                      TeamRow,
                      $TeamsTable,
                      MatchRow,
                      $MatchesTable
                    >(
                      currentTable: table,
                      referencedTable: $$TeamsTableReferences._matchesRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TeamsTableReferences(db, table, p0).matchesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'team_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TeamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeamsTable,
      TeamRow,
      $$TeamsTableFilterComposer,
      $$TeamsTableOrderingComposer,
      $$TeamsTableAnnotationComposer,
      $$TeamsTableCreateCompanionBuilder,
      $$TeamsTableUpdateCompanionBuilder,
      (TeamRow, $$TeamsTableReferences),
      TeamRow,
      PrefetchHooks Function({bool playersRefs, bool matchesRefs})
    >;
typedef $$PlayersTableCreateCompanionBuilder =
    PlayersCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int teamId,
      required String firstName,
      Value<String> lastName,
      required int defaultNumber,
      Value<String?> position,
      Value<Uint8List?> photo,
      Value<bool> active,
    });
typedef $$PlayersTableUpdateCompanionBuilder =
    PlayersCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> teamId,
      Value<String> firstName,
      Value<String> lastName,
      Value<int> defaultNumber,
      Value<String?> position,
      Value<Uint8List?> photo,
      Value<bool> active,
    });

final class $$PlayersTableReferences
    extends BaseReferences<_$AppDatabase, $PlayersTable, PlayerRow> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TeamsTable _teamIdTable(_$AppDatabase db) =>
      db.teams.createAlias('players__team_id__teams__id');

  $$TeamsTableProcessedTableManager get teamId {
    final $_column = $_itemColumn<int>('team_id')!;

    final manager = $$TeamsTableTableManager(
      $_db,
      $_db.teams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_teamIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MatchPlayersTable, List<MatchPlayerRow>>
  _matchPlayersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchPlayers,
    aliasName: 'players__id__match_players__player_id',
  );

  $$MatchPlayersTableProcessedTableManager get matchPlayersRefs {
    final manager = $$MatchPlayersTableTableManager(
      $_db,
      $_db.matchPlayers,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultNumber => $composableBuilder(
    column: $table.defaultNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  $$TeamsTableFilterComposer get teamId {
    final $$TeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableFilterComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> matchPlayersRefs(
    Expression<bool> Function($$MatchPlayersTableFilterComposer f) f,
  ) {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultNumber => $composableBuilder(
    column: $table.defaultNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  $$TeamsTableOrderingComposer get teamId {
    final $$TeamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableOrderingComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<int> get defaultNumber => $composableBuilder(
    column: $table.defaultNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  $$TeamsTableAnnotationComposer get teamId {
    final $$TeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> matchPlayersRefs<T extends Object>(
    Expression<T> Function($$MatchPlayersTableAnnotationComposer a) f,
  ) {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          PlayerRow,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (PlayerRow, $$PlayersTableReferences),
          PlayerRow,
          PrefetchHooks Function({bool teamId, bool matchPlayersRefs})
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> teamId = const Value.absent(),
                Value<String> firstName = const Value.absent(),
                Value<String> lastName = const Value.absent(),
                Value<int> defaultNumber = const Value.absent(),
                Value<String?> position = const Value.absent(),
                Value<Uint8List?> photo = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => PlayersCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                teamId: teamId,
                firstName: firstName,
                lastName: lastName,
                defaultNumber: defaultNumber,
                position: position,
                photo: photo,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int teamId,
                required String firstName,
                Value<String> lastName = const Value.absent(),
                required int defaultNumber,
                Value<String?> position = const Value.absent(),
                Value<Uint8List?> photo = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => PlayersCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                teamId: teamId,
                firstName: firstName,
                lastName: lastName,
                defaultNumber: defaultNumber,
                position: position,
                photo: photo,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, PlayerRow>(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({teamId = false, matchPlayersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (matchPlayersRefs) db.matchPlayers],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (teamId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.teamId,
                                referencedTable: $$PlayersTableReferences
                                    ._teamIdTable(db),
                                referencedColumn: $$PlayersTableReferences
                                    ._teamIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (matchPlayersRefs)
                    await $_getPrefetchedDataByColumns<
                      PlayerRow,
                      $PlayersTable,
                      MatchPlayerRow,
                      $MatchPlayersTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlayersTableReferences
                          ._matchPlayersRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlayersTableReferences(
                        db,
                        table,
                        p0,
                      ).matchPlayersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'player_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      PlayerRow,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (PlayerRow, $$PlayersTableReferences),
      PlayerRow,
      PrefetchHooks Function({bool teamId, bool matchPlayersRefs})
    >;
typedef $$MatchesTableCreateCompanionBuilder =
    MatchesCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int teamId,
      required String opponent,
      required DateTime date,
      Value<bool> isHome,
      Value<String?> competition,
      Value<String> status,
      Value<int> currentPeriod,
      Value<int> playersOnField,
      Value<int> numPeriods,
      Value<int> periodMinutes,
      Value<bool> unlimitedSubs,
      Value<int> breakMinutes,
      Value<String?> formation,
      Value<DateTime?> finishedAt,
      Value<int?> importedOurScore,
      Value<int?> importedRivalScore,
    });
typedef $$MatchesTableUpdateCompanionBuilder =
    MatchesCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> teamId,
      Value<String> opponent,
      Value<DateTime> date,
      Value<bool> isHome,
      Value<String?> competition,
      Value<String> status,
      Value<int> currentPeriod,
      Value<int> playersOnField,
      Value<int> numPeriods,
      Value<int> periodMinutes,
      Value<bool> unlimitedSubs,
      Value<int> breakMinutes,
      Value<String?> formation,
      Value<DateTime?> finishedAt,
      Value<int?> importedOurScore,
      Value<int?> importedRivalScore,
    });

final class $$MatchesTableReferences
    extends BaseReferences<_$AppDatabase, $MatchesTable, MatchRow> {
  $$MatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TeamsTable _teamIdTable(_$AppDatabase db) =>
      db.teams.createAlias('matches__team_id__teams__id');

  $$TeamsTableProcessedTableManager get teamId {
    final $_column = $_itemColumn<int>('team_id')!;

    final manager = $$TeamsTableTableManager(
      $_db,
      $_db.teams,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_teamIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MatchPlayersTable, List<MatchPlayerRow>>
  _matchPlayersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchPlayers,
    aliasName: 'matches__id__match_players__match_id',
  );

  $$MatchPlayersTableProcessedTableManager get matchPlayersRefs {
    final manager = $$MatchPlayersTableTableManager(
      $_db,
      $_db.matchPlayers,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchPlayersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchPeriodsTable, List<PeriodRow>>
  _matchPeriodsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchPeriods,
    aliasName: 'matches__id__match_periods__match_id',
  );

  $$MatchPeriodsTableProcessedTableManager get matchPeriodsRefs {
    final manager = $$MatchPeriodsTableTableManager(
      $_db,
      $_db.matchPeriods,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchPeriodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MatchEventsTable, List<EventRow>>
  _matchEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.matchEvents,
    aliasName: 'matches__id__match_events__match_id',
  );

  $$MatchEventsTableProcessedTableManager get matchEventsRefs {
    final manager = $$MatchEventsTableTableManager(
      $_db,
      $_db.matchEvents,
    ).filter((f) => f.matchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_matchEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opponent => $composableBuilder(
    column: $table.opponent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHome => $composableBuilder(
    column: $table.isHome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get competition => $composableBuilder(
    column: $table.competition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPeriod => $composableBuilder(
    column: $table.currentPeriod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playersOnField => $composableBuilder(
    column: $table.playersOnField,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numPeriods => $composableBuilder(
    column: $table.numPeriods,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodMinutes => $composableBuilder(
    column: $table.periodMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unlimitedSubs => $composableBuilder(
    column: $table.unlimitedSubs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get breakMinutes => $composableBuilder(
    column: $table.breakMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formation => $composableBuilder(
    column: $table.formation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedOurScore => $composableBuilder(
    column: $table.importedOurScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedRivalScore => $composableBuilder(
    column: $table.importedRivalScore,
    builder: (column) => ColumnFilters(column),
  );

  $$TeamsTableFilterComposer get teamId {
    final $$TeamsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableFilterComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> matchPlayersRefs(
    Expression<bool> Function($$MatchPlayersTableFilterComposer f) f,
  ) {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchPeriodsRefs(
    Expression<bool> Function($$MatchPeriodsTableFilterComposer f) f,
  ) {
    final $$MatchPeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPeriods,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPeriodsTableFilterComposer(
            $db: $db,
            $table: $db.matchPeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> matchEventsRefs(
    Expression<bool> Function($$MatchEventsTableFilterComposer f) f,
  ) {
    final $$MatchEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchEventsTableFilterComposer(
            $db: $db,
            $table: $db.matchEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opponent => $composableBuilder(
    column: $table.opponent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHome => $composableBuilder(
    column: $table.isHome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get competition => $composableBuilder(
    column: $table.competition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPeriod => $composableBuilder(
    column: $table.currentPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playersOnField => $composableBuilder(
    column: $table.playersOnField,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numPeriods => $composableBuilder(
    column: $table.numPeriods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodMinutes => $composableBuilder(
    column: $table.periodMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unlimitedSubs => $composableBuilder(
    column: $table.unlimitedSubs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get breakMinutes => $composableBuilder(
    column: $table.breakMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formation => $composableBuilder(
    column: $table.formation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedOurScore => $composableBuilder(
    column: $table.importedOurScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedRivalScore => $composableBuilder(
    column: $table.importedRivalScore,
    builder: (column) => ColumnOrderings(column),
  );

  $$TeamsTableOrderingComposer get teamId {
    final $$TeamsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableOrderingComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get opponent =>
      $composableBuilder(column: $table.opponent, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get isHome =>
      $composableBuilder(column: $table.isHome, builder: (column) => column);

  GeneratedColumn<String> get competition => $composableBuilder(
    column: $table.competition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get currentPeriod => $composableBuilder(
    column: $table.currentPeriod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playersOnField => $composableBuilder(
    column: $table.playersOnField,
    builder: (column) => column,
  );

  GeneratedColumn<int> get numPeriods => $composableBuilder(
    column: $table.numPeriods,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodMinutes => $composableBuilder(
    column: $table.periodMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unlimitedSubs => $composableBuilder(
    column: $table.unlimitedSubs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get breakMinutes => $composableBuilder(
    column: $table.breakMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formation =>
      $composableBuilder(column: $table.formation, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importedOurScore => $composableBuilder(
    column: $table.importedOurScore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importedRivalScore => $composableBuilder(
    column: $table.importedRivalScore,
    builder: (column) => column,
  );

  $$TeamsTableAnnotationComposer get teamId {
    final $$TeamsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.teamId,
      referencedTable: $db.teams,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeamsTableAnnotationComposer(
            $db: $db,
            $table: $db.teams,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> matchPlayersRefs<T extends Object>(
    Expression<T> Function($$MatchPlayersTableAnnotationComposer a) f,
  ) {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchPeriodsRefs<T extends Object>(
    Expression<T> Function($$MatchPeriodsTableAnnotationComposer a) f,
  ) {
    final $$MatchPeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchPeriods,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> matchEventsRefs<T extends Object>(
    Expression<T> Function($$MatchEventsTableAnnotationComposer a) f,
  ) {
    final $$MatchEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.matchEvents,
      getReferencedColumn: (t) => t.matchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          MatchRow,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (MatchRow, $$MatchesTableReferences),
          MatchRow,
          PrefetchHooks Function({
            bool teamId,
            bool matchPlayersRefs,
            bool matchPeriodsRefs,
            bool matchEventsRefs,
          })
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> teamId = const Value.absent(),
                Value<String> opponent = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> isHome = const Value.absent(),
                Value<String?> competition = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentPeriod = const Value.absent(),
                Value<int> playersOnField = const Value.absent(),
                Value<int> numPeriods = const Value.absent(),
                Value<int> periodMinutes = const Value.absent(),
                Value<bool> unlimitedSubs = const Value.absent(),
                Value<int> breakMinutes = const Value.absent(),
                Value<String?> formation = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int?> importedOurScore = const Value.absent(),
                Value<int?> importedRivalScore = const Value.absent(),
              }) => MatchesCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                teamId: teamId,
                opponent: opponent,
                date: date,
                isHome: isHome,
                competition: competition,
                status: status,
                currentPeriod: currentPeriod,
                playersOnField: playersOnField,
                numPeriods: numPeriods,
                periodMinutes: periodMinutes,
                unlimitedSubs: unlimitedSubs,
                breakMinutes: breakMinutes,
                formation: formation,
                finishedAt: finishedAt,
                importedOurScore: importedOurScore,
                importedRivalScore: importedRivalScore,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int teamId,
                required String opponent,
                required DateTime date,
                Value<bool> isHome = const Value.absent(),
                Value<String?> competition = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentPeriod = const Value.absent(),
                Value<int> playersOnField = const Value.absent(),
                Value<int> numPeriods = const Value.absent(),
                Value<int> periodMinutes = const Value.absent(),
                Value<bool> unlimitedSubs = const Value.absent(),
                Value<int> breakMinutes = const Value.absent(),
                Value<String?> formation = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int?> importedOurScore = const Value.absent(),
                Value<int?> importedRivalScore = const Value.absent(),
              }) => MatchesCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                teamId: teamId,
                opponent: opponent,
                date: date,
                isHome: isHome,
                competition: competition,
                status: status,
                currentPeriod: currentPeriod,
                playersOnField: playersOnField,
                numPeriods: numPeriods,
                periodMinutes: periodMinutes,
                unlimitedSubs: unlimitedSubs,
                breakMinutes: breakMinutes,
                formation: formation,
                finishedAt: finishedAt,
                importedOurScore: importedOurScore,
                importedRivalScore: importedRivalScore,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchesTable, MatchRow>(table),
                  $$MatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                teamId = false,
                matchPlayersRefs = false,
                matchPeriodsRefs = false,
                matchEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (matchPlayersRefs) db.matchPlayers,
                    if (matchPeriodsRefs) db.matchPeriods,
                    if (matchEventsRefs) db.matchEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (teamId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.teamId,
                                    referencedTable: $$MatchesTableReferences
                                        ._teamIdTable(db),
                                    referencedColumn: $$MatchesTableReferences
                                        ._teamIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (matchPlayersRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          MatchPlayerRow,
                          $MatchPlayersTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchPlayersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchPlayersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchPeriodsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          PeriodRow,
                          $MatchPeriodsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchPeriodsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchPeriodsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                      if (matchEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchRow,
                          $MatchesTable,
                          EventRow,
                          $MatchEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchesTableReferences
                              ._matchEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).matchEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      MatchRow,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (MatchRow, $$MatchesTableReferences),
      MatchRow,
      PrefetchHooks Function({
        bool teamId,
        bool matchPlayersRefs,
        bool matchPeriodsRefs,
        bool matchEventsRefs,
      })
    >;
typedef $$MatchPlayersTableCreateCompanionBuilder =
    MatchPlayersCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int matchId,
      required int playerId,
      Value<int?> matchNumber,
      Value<String> role,
      Value<bool> sentOff,
      Value<int> yellowCount,
      Value<int?> fieldSlot,
    });
typedef $$MatchPlayersTableUpdateCompanionBuilder =
    MatchPlayersCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> matchId,
      Value<int> playerId,
      Value<int?> matchNumber,
      Value<String> role,
      Value<bool> sentOff,
      Value<int> yellowCount,
      Value<int?> fieldSlot,
    });

final class $$MatchPlayersTableReferences
    extends BaseReferences<_$AppDatabase, $MatchPlayersTable, MatchPlayerRow> {
  $$MatchPlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_players__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias('match_players__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlayerStintsTable, List<StintRow>>
  _playerStintsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playerStints,
    aliasName: 'match_players__id__player_stints__match_player_id',
  );

  $$PlayerStintsTableProcessedTableManager get playerStintsRefs {
    final manager = $$PlayerStintsTableTableManager(
      $_db,
      $_db.playerStints,
    ).filter((f) => f.matchPlayerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playerStintsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchNumber => $composableBuilder(
    column: $table.matchNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sentOff => $composableBuilder(
    column: $table.sentOff,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yellowCount => $composableBuilder(
    column: $table.yellowCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fieldSlot => $composableBuilder(
    column: $table.fieldSlot,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> playerStintsRefs(
    Expression<bool> Function($$PlayerStintsTableFilterComposer f) f,
  ) {
    final $$PlayerStintsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerStints,
      getReferencedColumn: (t) => t.matchPlayerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerStintsTableFilterComposer(
            $db: $db,
            $table: $db.playerStints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchNumber => $composableBuilder(
    column: $table.matchNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sentOff => $composableBuilder(
    column: $table.sentOff,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yellowCount => $composableBuilder(
    column: $table.yellowCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fieldSlot => $composableBuilder(
    column: $table.fieldSlot,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchPlayersTable> {
  $$MatchPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get matchNumber => $composableBuilder(
    column: $table.matchNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get sentOff =>
      $composableBuilder(column: $table.sentOff, builder: (column) => column);

  GeneratedColumn<int> get yellowCount => $composableBuilder(
    column: $table.yellowCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fieldSlot =>
      $composableBuilder(column: $table.fieldSlot, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> playerStintsRefs<T extends Object>(
    Expression<T> Function($$PlayerStintsTableAnnotationComposer a) f,
  ) {
    final $$PlayerStintsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerStints,
      getReferencedColumn: (t) => t.matchPlayerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerStintsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerStints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchPlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchPlayersTable,
          MatchPlayerRow,
          $$MatchPlayersTableFilterComposer,
          $$MatchPlayersTableOrderingComposer,
          $$MatchPlayersTableAnnotationComposer,
          $$MatchPlayersTableCreateCompanionBuilder,
          $$MatchPlayersTableUpdateCompanionBuilder,
          (MatchPlayerRow, $$MatchPlayersTableReferences),
          MatchPlayerRow,
          PrefetchHooks Function({
            bool matchId,
            bool playerId,
            bool playerStintsRefs,
          })
        > {
  $$MatchPlayersTableTableManager(_$AppDatabase db, $MatchPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<int?> matchNumber = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> sentOff = const Value.absent(),
                Value<int> yellowCount = const Value.absent(),
                Value<int?> fieldSlot = const Value.absent(),
              }) => MatchPlayersCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                playerId: playerId,
                matchNumber: matchNumber,
                role: role,
                sentOff: sentOff,
                yellowCount: yellowCount,
                fieldSlot: fieldSlot,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int matchId,
                required int playerId,
                Value<int?> matchNumber = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> sentOff = const Value.absent(),
                Value<int> yellowCount = const Value.absent(),
                Value<int?> fieldSlot = const Value.absent(),
              }) => MatchPlayersCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                playerId: playerId,
                matchNumber: matchNumber,
                role: role,
                sentOff: sentOff,
                yellowCount: yellowCount,
                fieldSlot: fieldSlot,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchPlayersTable, MatchPlayerRow>(table),
                  $$MatchPlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({matchId = false, playerId = false, playerStintsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playerStintsRefs) db.playerStints,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (matchId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.matchId,
                                    referencedTable:
                                        $$MatchPlayersTableReferences
                                            ._matchIdTable(db),
                                    referencedColumn:
                                        $$MatchPlayersTableReferences
                                            ._matchIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (playerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.playerId,
                                    referencedTable:
                                        $$MatchPlayersTableReferences
                                            ._playerIdTable(db),
                                    referencedColumn:
                                        $$MatchPlayersTableReferences
                                            ._playerIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playerStintsRefs)
                        await $_getPrefetchedDataByColumns<
                          MatchPlayerRow,
                          $MatchPlayersTable,
                          StintRow,
                          $PlayerStintsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MatchPlayersTableReferences
                              ._playerStintsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MatchPlayersTableReferences(
                                db,
                                table,
                                p0,
                              ).playerStintsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'match_player_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MatchPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchPlayersTable,
      MatchPlayerRow,
      $$MatchPlayersTableFilterComposer,
      $$MatchPlayersTableOrderingComposer,
      $$MatchPlayersTableAnnotationComposer,
      $$MatchPlayersTableCreateCompanionBuilder,
      $$MatchPlayersTableUpdateCompanionBuilder,
      (MatchPlayerRow, $$MatchPlayersTableReferences),
      MatchPlayerRow,
      PrefetchHooks Function({
        bool matchId,
        bool playerId,
        bool playerStintsRefs,
      })
    >;
typedef $$MatchPeriodsTableCreateCompanionBuilder =
    MatchPeriodsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int matchId,
      required int index,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
    });
typedef $$MatchPeriodsTableUpdateCompanionBuilder =
    MatchPeriodsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> matchId,
      Value<int> index,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
    });

final class $$MatchPeriodsTableReferences
    extends BaseReferences<_$AppDatabase, $MatchPeriodsTable, PeriodRow> {
  $$MatchPeriodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_periods__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PeriodPausesTable, List<PauseRow>>
  _periodPausesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.periodPauses,
    aliasName: 'match_periods__id__period_pauses__period_id',
  );

  $$PeriodPausesTableProcessedTableManager get periodPausesRefs {
    final manager = $$PeriodPausesTableTableManager(
      $_db,
      $_db.periodPauses,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_periodPausesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MatchPeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchPeriodsTable> {
  $$MatchPeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> periodPausesRefs(
    Expression<bool> Function($$PeriodPausesTableFilterComposer f) f,
  ) {
    final $$PeriodPausesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periodPauses,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodPausesTableFilterComposer(
            $db: $db,
            $table: $db.periodPauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchPeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchPeriodsTable> {
  $$MatchPeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get index => $composableBuilder(
    column: $table.index,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchPeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchPeriodsTable> {
  $$MatchPeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get index =>
      $composableBuilder(column: $table.index, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> periodPausesRefs<T extends Object>(
    Expression<T> Function($$PeriodPausesTableAnnotationComposer a) f,
  ) {
    final $$PeriodPausesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.periodPauses,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodPausesTableAnnotationComposer(
            $db: $db,
            $table: $db.periodPauses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MatchPeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchPeriodsTable,
          PeriodRow,
          $$MatchPeriodsTableFilterComposer,
          $$MatchPeriodsTableOrderingComposer,
          $$MatchPeriodsTableAnnotationComposer,
          $$MatchPeriodsTableCreateCompanionBuilder,
          $$MatchPeriodsTableUpdateCompanionBuilder,
          (PeriodRow, $$MatchPeriodsTableReferences),
          PeriodRow,
          PrefetchHooks Function({bool matchId, bool periodPausesRefs})
        > {
  $$MatchPeriodsTableTableManager(_$AppDatabase db, $MatchPeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchPeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchPeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchPeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<int> index = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
              }) => MatchPeriodsCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                index: index,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int matchId,
                required int index,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
              }) => MatchPeriodsCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                index: index,
                startedAt: startedAt,
                endedAt: endedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchPeriodsTable, PeriodRow>(table),
                  $$MatchPeriodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false, periodPausesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (periodPausesRefs) db.periodPauses],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchId,
                                referencedTable: $$MatchPeriodsTableReferences
                                    ._matchIdTable(db),
                                referencedColumn: $$MatchPeriodsTableReferences
                                    ._matchIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (periodPausesRefs)
                    await $_getPrefetchedDataByColumns<
                      PeriodRow,
                      $MatchPeriodsTable,
                      PauseRow,
                      $PeriodPausesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MatchPeriodsTableReferences
                          ._periodPausesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MatchPeriodsTableReferences(
                            db,
                            table,
                            p0,
                          ).periodPausesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'period_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MatchPeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchPeriodsTable,
      PeriodRow,
      $$MatchPeriodsTableFilterComposer,
      $$MatchPeriodsTableOrderingComposer,
      $$MatchPeriodsTableAnnotationComposer,
      $$MatchPeriodsTableCreateCompanionBuilder,
      $$MatchPeriodsTableUpdateCompanionBuilder,
      (PeriodRow, $$MatchPeriodsTableReferences),
      PeriodRow,
      PrefetchHooks Function({bool matchId, bool periodPausesRefs})
    >;
typedef $$PeriodPausesTableCreateCompanionBuilder =
    PeriodPausesCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int periodId,
      required DateTime pausedAt,
      Value<DateTime?> resumedAt,
    });
typedef $$PeriodPausesTableUpdateCompanionBuilder =
    PeriodPausesCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> periodId,
      Value<DateTime> pausedAt,
      Value<DateTime?> resumedAt,
    });

final class $$PeriodPausesTableReferences
    extends BaseReferences<_$AppDatabase, $PeriodPausesTable, PauseRow> {
  $$PeriodPausesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchPeriodsTable _periodIdTable(_$AppDatabase db) => db.matchPeriods
      .createAlias('period_pauses__period_id__match_periods__id');

  $$MatchPeriodsTableProcessedTableManager get periodId {
    final $_column = $_itemColumn<int>('period_id')!;

    final manager = $$MatchPeriodsTableTableManager(
      $_db,
      $_db.matchPeriods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PeriodPausesTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodPausesTable> {
  $$PeriodPausesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchPeriodsTableFilterComposer get periodId {
    final $$MatchPeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.matchPeriods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPeriodsTableFilterComposer(
            $db: $db,
            $table: $db.matchPeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodPausesTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodPausesTable> {
  $$PeriodPausesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resumedAt => $composableBuilder(
    column: $table.resumedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchPeriodsTableOrderingComposer get periodId {
    final $$MatchPeriodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.matchPeriods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPeriodsTableOrderingComposer(
            $db: $db,
            $table: $db.matchPeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodPausesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodPausesTable> {
  $$PeriodPausesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get resumedAt =>
      $composableBuilder(column: $table.resumedAt, builder: (column) => column);

  $$MatchPeriodsTableAnnotationComposer get periodId {
    final $$MatchPeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.matchPeriods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PeriodPausesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodPausesTable,
          PauseRow,
          $$PeriodPausesTableFilterComposer,
          $$PeriodPausesTableOrderingComposer,
          $$PeriodPausesTableAnnotationComposer,
          $$PeriodPausesTableCreateCompanionBuilder,
          $$PeriodPausesTableUpdateCompanionBuilder,
          (PauseRow, $$PeriodPausesTableReferences),
          PauseRow,
          PrefetchHooks Function({bool periodId})
        > {
  $$PeriodPausesTableTableManager(_$AppDatabase db, $PeriodPausesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodPausesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodPausesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodPausesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                Value<DateTime> pausedAt = const Value.absent(),
                Value<DateTime?> resumedAt = const Value.absent(),
              }) => PeriodPausesCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                periodId: periodId,
                pausedAt: pausedAt,
                resumedAt: resumedAt,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int periodId,
                required DateTime pausedAt,
                Value<DateTime?> resumedAt = const Value.absent(),
              }) => PeriodPausesCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                periodId: periodId,
                pausedAt: pausedAt,
                resumedAt: resumedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeriodPausesTable, PauseRow>(table),
                  $$PeriodPausesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({periodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (periodId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.periodId,
                                referencedTable: $$PeriodPausesTableReferences
                                    ._periodIdTable(db),
                                referencedColumn: $$PeriodPausesTableReferences
                                    ._periodIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PeriodPausesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodPausesTable,
      PauseRow,
      $$PeriodPausesTableFilterComposer,
      $$PeriodPausesTableOrderingComposer,
      $$PeriodPausesTableAnnotationComposer,
      $$PeriodPausesTableCreateCompanionBuilder,
      $$PeriodPausesTableUpdateCompanionBuilder,
      (PauseRow, $$PeriodPausesTableReferences),
      PauseRow,
      PrefetchHooks Function({bool periodId})
    >;
typedef $$PlayerStintsTableCreateCompanionBuilder =
    PlayerStintsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int matchPlayerId,
      required int enterSecond,
      Value<int?> exitSecond,
      Value<int> period,
      Value<bool> closedByPeriod,
    });
typedef $$PlayerStintsTableUpdateCompanionBuilder =
    PlayerStintsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> matchPlayerId,
      Value<int> enterSecond,
      Value<int?> exitSecond,
      Value<int> period,
      Value<bool> closedByPeriod,
    });

final class $$PlayerStintsTableReferences
    extends BaseReferences<_$AppDatabase, $PlayerStintsTable, StintRow> {
  $$PlayerStintsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchPlayersTable _matchPlayerIdTable(_$AppDatabase db) => db
      .matchPlayers
      .createAlias('player_stints__match_player_id__match_players__id');

  $$MatchPlayersTableProcessedTableManager get matchPlayerId {
    final $_column = $_itemColumn<int>('match_player_id')!;

    final manager = $$MatchPlayersTableTableManager(
      $_db,
      $_db.matchPlayers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchPlayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlayerStintsTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerStintsTable> {
  $$PlayerStintsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enterSecond => $composableBuilder(
    column: $table.enterSecond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exitSecond => $composableBuilder(
    column: $table.exitSecond,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get closedByPeriod => $composableBuilder(
    column: $table.closedByPeriod,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchPlayersTableFilterComposer get matchPlayerId {
    final $$MatchPlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchPlayerId,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableFilterComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerStintsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerStintsTable> {
  $$PlayerStintsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enterSecond => $composableBuilder(
    column: $table.enterSecond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exitSecond => $composableBuilder(
    column: $table.exitSecond,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get closedByPeriod => $composableBuilder(
    column: $table.closedByPeriod,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchPlayersTableOrderingComposer get matchPlayerId {
    final $$MatchPlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchPlayerId,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableOrderingComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerStintsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerStintsTable> {
  $$PlayerStintsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get enterSecond => $composableBuilder(
    column: $table.enterSecond,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exitSecond => $composableBuilder(
    column: $table.exitSecond,
    builder: (column) => column,
  );

  GeneratedColumn<int> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<bool> get closedByPeriod => $composableBuilder(
    column: $table.closedByPeriod,
    builder: (column) => column,
  );

  $$MatchPlayersTableAnnotationComposer get matchPlayerId {
    final $$MatchPlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchPlayerId,
      referencedTable: $db.matchPlayers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchPlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.matchPlayers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerStintsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerStintsTable,
          StintRow,
          $$PlayerStintsTableFilterComposer,
          $$PlayerStintsTableOrderingComposer,
          $$PlayerStintsTableAnnotationComposer,
          $$PlayerStintsTableCreateCompanionBuilder,
          $$PlayerStintsTableUpdateCompanionBuilder,
          (StintRow, $$PlayerStintsTableReferences),
          StintRow,
          PrefetchHooks Function({bool matchPlayerId})
        > {
  $$PlayerStintsTableTableManager(_$AppDatabase db, $PlayerStintsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerStintsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerStintsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerStintsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> matchPlayerId = const Value.absent(),
                Value<int> enterSecond = const Value.absent(),
                Value<int?> exitSecond = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<bool> closedByPeriod = const Value.absent(),
              }) => PlayerStintsCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchPlayerId: matchPlayerId,
                enterSecond: enterSecond,
                exitSecond: exitSecond,
                period: period,
                closedByPeriod: closedByPeriod,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int matchPlayerId,
                required int enterSecond,
                Value<int?> exitSecond = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<bool> closedByPeriod = const Value.absent(),
              }) => PlayerStintsCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchPlayerId: matchPlayerId,
                enterSecond: enterSecond,
                exitSecond: exitSecond,
                period: period,
                closedByPeriod: closedByPeriod,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerStintsTable, StintRow>(table),
                  $$PlayerStintsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchPlayerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchPlayerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchPlayerId,
                                referencedTable: $$PlayerStintsTableReferences
                                    ._matchPlayerIdTable(db),
                                referencedColumn: $$PlayerStintsTableReferences
                                    ._matchPlayerIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlayerStintsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerStintsTable,
      StintRow,
      $$PlayerStintsTableFilterComposer,
      $$PlayerStintsTableOrderingComposer,
      $$PlayerStintsTableAnnotationComposer,
      $$PlayerStintsTableCreateCompanionBuilder,
      $$PlayerStintsTableUpdateCompanionBuilder,
      (StintRow, $$PlayerStintsTableReferences),
      StintRow,
      PrefetchHooks Function({bool matchPlayerId})
    >;
typedef $$MatchEventsTableCreateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      required int matchId,
      required String type,
      required int second,
      Value<int> period,
      Value<int?> matchPlayer1Id,
      Value<int?> matchPlayer2Id,
      Value<int?> stintOutId,
      Value<int?> stintInId,
    });
typedef $$MatchEventsTableUpdateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<String?> uuid,
      Value<bool> dirty,
      Value<int> rev,
      Value<int> id,
      Value<int> matchId,
      Value<String> type,
      Value<int> second,
      Value<int> period,
      Value<int?> matchPlayer1Id,
      Value<int?> matchPlayer2Id,
      Value<int?> stintOutId,
      Value<int?> stintInId,
    });

final class $$MatchEventsTableReferences
    extends BaseReferences<_$AppDatabase, $MatchEventsTable, EventRow> {
  $$MatchEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MatchesTable _matchIdTable(_$AppDatabase db) =>
      db.matches.createAlias('match_events__match_id__matches__id');

  $$MatchesTableProcessedTableManager get matchId {
    final $_column = $_itemColumn<int>('match_id')!;

    final manager = $$MatchesTableTableManager(
      $_db,
      $_db.matches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_matchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MatchEventsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get second => $composableBuilder(
    column: $table.second,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchPlayer1Id => $composableBuilder(
    column: $table.matchPlayer1Id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchPlayer2Id => $composableBuilder(
    column: $table.matchPlayer2Id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stintOutId => $composableBuilder(
    column: $table.stintOutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stintInId => $composableBuilder(
    column: $table.stintInId,
    builder: (column) => ColumnFilters(column),
  );

  $$MatchesTableFilterComposer get matchId {
    final $$MatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableFilterComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get second => $composableBuilder(
    column: $table.second,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchPlayer1Id => $composableBuilder(
    column: $table.matchPlayer1Id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchPlayer2Id => $composableBuilder(
    column: $table.matchPlayer2Id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stintOutId => $composableBuilder(
    column: $table.stintOutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stintInId => $composableBuilder(
    column: $table.stintInId,
    builder: (column) => ColumnOrderings(column),
  );

  $$MatchesTableOrderingComposer get matchId {
    final $$MatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableOrderingComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get second =>
      $composableBuilder(column: $table.second, builder: (column) => column);

  GeneratedColumn<int> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<int> get matchPlayer1Id => $composableBuilder(
    column: $table.matchPlayer1Id,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchPlayer2Id => $composableBuilder(
    column: $table.matchPlayer2Id,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stintOutId => $composableBuilder(
    column: $table.stintOutId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stintInId =>
      $composableBuilder(column: $table.stintInId, builder: (column) => column);

  $$MatchesTableAnnotationComposer get matchId {
    final $$MatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.matchId,
      referencedTable: $db.matches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.matches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MatchEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchEventsTable,
          EventRow,
          $$MatchEventsTableFilterComposer,
          $$MatchEventsTableOrderingComposer,
          $$MatchEventsTableAnnotationComposer,
          $$MatchEventsTableCreateCompanionBuilder,
          $$MatchEventsTableUpdateCompanionBuilder,
          (EventRow, $$MatchEventsTableReferences),
          EventRow,
          PrefetchHooks Function({bool matchId})
        > {
  $$MatchEventsTableTableManager(_$AppDatabase db, $MatchEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> matchId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> second = const Value.absent(),
                Value<int> period = const Value.absent(),
                Value<int?> matchPlayer1Id = const Value.absent(),
                Value<int?> matchPlayer2Id = const Value.absent(),
                Value<int?> stintOutId = const Value.absent(),
                Value<int?> stintInId = const Value.absent(),
              }) => MatchEventsCompanion(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                type: type,
                second: second,
                period: period,
                matchPlayer1Id: matchPlayer1Id,
                matchPlayer2Id: matchPlayer2Id,
                stintOutId: stintOutId,
                stintInId: stintInId,
              ),
          createCompanionCallback:
              ({
                Value<String?> uuid = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int matchId,
                required String type,
                required int second,
                Value<int> period = const Value.absent(),
                Value<int?> matchPlayer1Id = const Value.absent(),
                Value<int?> matchPlayer2Id = const Value.absent(),
                Value<int?> stintOutId = const Value.absent(),
                Value<int?> stintInId = const Value.absent(),
              }) => MatchEventsCompanion.insert(
                uuid: uuid,
                dirty: dirty,
                rev: rev,
                id: id,
                matchId: matchId,
                type: type,
                second: second,
                period: period,
                matchPlayer1Id: matchPlayer1Id,
                matchPlayer2Id: matchPlayer2Id,
                stintOutId: stintOutId,
                stintInId: stintInId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MatchEventsTable, EventRow>(table),
                  $$MatchEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({matchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (matchId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.matchId,
                                referencedTable: $$MatchEventsTableReferences
                                    ._matchIdTable(db),
                                referencedColumn: $$MatchEventsTableReferences
                                    ._matchIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MatchEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchEventsTable,
      EventRow,
      $$MatchEventsTableFilterComposer,
      $$MatchEventsTableOrderingComposer,
      $$MatchEventsTableAnnotationComposer,
      $$MatchEventsTableCreateCompanionBuilder,
      $$MatchEventsTableUpdateCompanionBuilder,
      (EventRow, $$MatchEventsTableReferences),
      EventRow,
      PrefetchHooks Function({bool matchId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<bool> dirty,
      Value<int> rev,
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<bool> dirty,
      Value<int> rev,
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                dirty: dirty,
                rev: rev,
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> dirty = const Value.absent(),
                Value<int> rev = const Value.absent(),
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                dirty: dirty,
                rev: rev,
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TeamsTableTableManager get teams =>
      $$TeamsTableTableManager(_db, _db.teams);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$MatchPlayersTableTableManager get matchPlayers =>
      $$MatchPlayersTableTableManager(_db, _db.matchPlayers);
  $$MatchPeriodsTableTableManager get matchPeriods =>
      $$MatchPeriodsTableTableManager(_db, _db.matchPeriods);
  $$PeriodPausesTableTableManager get periodPauses =>
      $$PeriodPausesTableTableManager(_db, _db.periodPauses);
  $$PlayerStintsTableTableManager get playerStints =>
      $$PlayerStintsTableTableManager(_db, _db.playerStints);
  $$MatchEventsTableTableManager get matchEvents =>
      $$MatchEventsTableTableManager(_db, _db.matchEvents);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
