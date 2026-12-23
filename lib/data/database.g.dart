// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $EventsTable extends Events with TableInfo<$EventsTable, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Repeat, int> repeat =
      GeneratedColumn<int>(
        'repeat',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Repeat>($EventsTable.$converterrepeat);
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _nagMinutesMeta = const VerificationMeta(
    'nagMinutes',
  );
  @override
  late final GeneratedColumn<int> nagMinutes = GeneratedColumn<int>(
    'nag_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _nagCountMeta = const VerificationMeta(
    'nagCount',
  );
  @override
  late final GeneratedColumn<int> nagCount = GeneratedColumn<int>(
    'nag_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    note,
    day,
    minute,
    repeat,
    weekdays,
    enabled,
    nagMinutes,
    nagCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(
    Insertable<Event> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('nag_minutes')) {
      context.handle(
        _nagMinutesMeta,
        nagMinutes.isAcceptableOrUnknown(data['nag_minutes']!, _nagMinutesMeta),
      );
    }
    if (data.containsKey('nag_count')) {
      context.handle(
        _nagCountMeta,
        nagCount.isAcceptableOrUnknown(data['nag_count']!, _nagCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      repeat: $EventsTable.$converterrepeat.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}repeat'],
        )!,
      ),
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      nagMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nag_minutes'],
      )!,
      nagCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nag_count'],
      ),
    );
  }

  @override
  $EventsTable createAlias(String alias) {
    return $EventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Repeat, int, int> $converterrepeat =
      const EnumIndexConverter<Repeat>(Repeat.values);
}

class Event extends DataClass implements Insertable<Event> {
  final int id;
  final String name;
  final String note;

  /// Tag des ersten Termins, zum Beispiel 20261223.
  final int day;

  /// Uhrzeit in Minuten seit Mitternacht.
  final int minute;
  final Repeat repeat;

  /// Wochentage bei wöchentlich, siehe [occurrenceOn].
  final int weekdays;
  final bool enabled;

  /// Erneutes Erinnern: Abstand in Minuten.
  final int nagMinutes;

  /// Wie oft. `null` heißt: bis zur Bestätigung, 0 heißt: aus.
  final int? nagCount;
  const Event({
    required this.id,
    required this.name,
    required this.note,
    required this.day,
    required this.minute,
    required this.repeat,
    required this.weekdays,
    required this.enabled,
    required this.nagMinutes,
    this.nagCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['note'] = Variable<String>(note);
    map['day'] = Variable<int>(day);
    map['minute'] = Variable<int>(minute);
    {
      map['repeat'] = Variable<int>(
        $EventsTable.$converterrepeat.toSql(repeat),
      );
    }
    map['weekdays'] = Variable<int>(weekdays);
    map['enabled'] = Variable<bool>(enabled);
    map['nag_minutes'] = Variable<int>(nagMinutes);
    if (!nullToAbsent || nagCount != null) {
      map['nag_count'] = Variable<int>(nagCount);
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      id: Value(id),
      name: Value(name),
      note: Value(note),
      day: Value(day),
      minute: Value(minute),
      repeat: Value(repeat),
      weekdays: Value(weekdays),
      enabled: Value(enabled),
      nagMinutes: Value(nagMinutes),
      nagCount: nagCount == null && nullToAbsent
          ? const Value.absent()
          : Value(nagCount),
    );
  }

  factory Event.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      note: serializer.fromJson<String>(json['note']),
      day: serializer.fromJson<int>(json['day']),
      minute: serializer.fromJson<int>(json['minute']),
      repeat: $EventsTable.$converterrepeat.fromJson(
        serializer.fromJson<int>(json['repeat']),
      ),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      nagMinutes: serializer.fromJson<int>(json['nagMinutes']),
      nagCount: serializer.fromJson<int?>(json['nagCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'note': serializer.toJson<String>(note),
      'day': serializer.toJson<int>(day),
      'minute': serializer.toJson<int>(minute),
      'repeat': serializer.toJson<int>(
        $EventsTable.$converterrepeat.toJson(repeat),
      ),
      'weekdays': serializer.toJson<int>(weekdays),
      'enabled': serializer.toJson<bool>(enabled),
      'nagMinutes': serializer.toJson<int>(nagMinutes),
      'nagCount': serializer.toJson<int?>(nagCount),
    };
  }

  Event copyWith({
    int? id,
    String? name,
    String? note,
    int? day,
    int? minute,
    Repeat? repeat,
    int? weekdays,
    bool? enabled,
    int? nagMinutes,
    Value<int?> nagCount = const Value.absent(),
  }) => Event(
    id: id ?? this.id,
    name: name ?? this.name,
    note: note ?? this.note,
    day: day ?? this.day,
    minute: minute ?? this.minute,
    repeat: repeat ?? this.repeat,
    weekdays: weekdays ?? this.weekdays,
    enabled: enabled ?? this.enabled,
    nagMinutes: nagMinutes ?? this.nagMinutes,
    nagCount: nagCount.present ? nagCount.value : this.nagCount,
  );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      note: data.note.present ? data.note.value : this.note,
      day: data.day.present ? data.day.value : this.day,
      minute: data.minute.present ? data.minute.value : this.minute,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      nagMinutes: data.nagMinutes.present
          ? data.nagMinutes.value
          : this.nagMinutes,
      nagCount: data.nagCount.present ? data.nagCount.value : this.nagCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('repeat: $repeat, ')
          ..write('weekdays: $weekdays, ')
          ..write('enabled: $enabled, ')
          ..write('nagMinutes: $nagMinutes, ')
          ..write('nagCount: $nagCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    note,
    day,
    minute,
    repeat,
    weekdays,
    enabled,
    nagMinutes,
    nagCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.id == this.id &&
          other.name == this.name &&
          other.note == this.note &&
          other.day == this.day &&
          other.minute == this.minute &&
          other.repeat == this.repeat &&
          other.weekdays == this.weekdays &&
          other.enabled == this.enabled &&
          other.nagMinutes == this.nagMinutes &&
          other.nagCount == this.nagCount);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> note;
  final Value<int> day;
  final Value<int> minute;
  final Value<Repeat> repeat;
  final Value<int> weekdays;
  final Value<bool> enabled;
  final Value<int> nagMinutes;
  final Value<int?> nagCount;
  const EventsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.note = const Value.absent(),
    this.day = const Value.absent(),
    this.minute = const Value.absent(),
    this.repeat = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.enabled = const Value.absent(),
    this.nagMinutes = const Value.absent(),
    this.nagCount = const Value.absent(),
  });
  EventsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.note = const Value.absent(),
    required int day,
    required int minute,
    required Repeat repeat,
    this.weekdays = const Value.absent(),
    this.enabled = const Value.absent(),
    this.nagMinutes = const Value.absent(),
    this.nagCount = const Value.absent(),
  }) : name = Value(name),
       day = Value(day),
       minute = Value(minute),
       repeat = Value(repeat);
  static Insertable<Event> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? note,
    Expression<int>? day,
    Expression<int>? minute,
    Expression<int>? repeat,
    Expression<int>? weekdays,
    Expression<bool>? enabled,
    Expression<int>? nagMinutes,
    Expression<int>? nagCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (note != null) 'note': note,
      if (day != null) 'day': day,
      if (minute != null) 'minute': minute,
      if (repeat != null) 'repeat': repeat,
      if (weekdays != null) 'weekdays': weekdays,
      if (enabled != null) 'enabled': enabled,
      if (nagMinutes != null) 'nag_minutes': nagMinutes,
      if (nagCount != null) 'nag_count': nagCount,
    });
  }

  EventsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? note,
    Value<int>? day,
    Value<int>? minute,
    Value<Repeat>? repeat,
    Value<int>? weekdays,
    Value<bool>? enabled,
    Value<int>? nagMinutes,
    Value<int?>? nagCount,
  }) {
    return EventsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      note: note ?? this.note,
      day: day ?? this.day,
      minute: minute ?? this.minute,
      repeat: repeat ?? this.repeat,
      weekdays: weekdays ?? this.weekdays,
      enabled: enabled ?? this.enabled,
      nagMinutes: nagMinutes ?? this.nagMinutes,
      nagCount: nagCount ?? this.nagCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<int>(
        $EventsTable.$converterrepeat.toSql(repeat.value),
      );
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (nagMinutes.present) {
      map['nag_minutes'] = Variable<int>(nagMinutes.value);
    }
    if (nagCount.present) {
      map['nag_count'] = Variable<int>(nagCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('day: $day, ')
          ..write('minute: $minute, ')
          ..write('repeat: $repeat, ')
          ..write('weekdays: $weekdays, ')
          ..write('enabled: $enabled, ')
          ..write('nagMinutes: $nagMinutes, ')
          ..write('nagCount: $nagCount')
          ..write(')'))
        .toString();
  }
}

class $CompletionsTable extends Completions
    with TableInfo<$CompletionsTable, Completion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<int> eventId = GeneratedColumn<int>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confirmedAtMeta = const VerificationMeta(
    'confirmedAt',
  );
  @override
  late final GeneratedColumn<DateTime> confirmedAt = GeneratedColumn<DateTime>(
    'confirmed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, day, confirmedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Completion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('confirmed_at')) {
      context.handle(
        _confirmedAtMeta,
        confirmedAt.isAcceptableOrUnknown(
          data['confirmed_at']!,
          _confirmedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_confirmedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, day};
  @override
  Completion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Completion(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      confirmedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}confirmed_at'],
      )!,
    );
  }

  @override
  $CompletionsTable createAlias(String alias) {
    return $CompletionsTable(attachedDatabase, alias);
  }
}

class Completion extends DataClass implements Insertable<Completion> {
  final int eventId;
  final int day;
  final DateTime confirmedAt;
  const Completion({
    required this.eventId,
    required this.day,
    required this.confirmedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<int>(eventId);
    map['day'] = Variable<int>(day);
    map['confirmed_at'] = Variable<DateTime>(confirmedAt);
    return map;
  }

  CompletionsCompanion toCompanion(bool nullToAbsent) {
    return CompletionsCompanion(
      eventId: Value(eventId),
      day: Value(day),
      confirmedAt: Value(confirmedAt),
    );
  }

  factory Completion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Completion(
      eventId: serializer.fromJson<int>(json['eventId']),
      day: serializer.fromJson<int>(json['day']),
      confirmedAt: serializer.fromJson<DateTime>(json['confirmedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<int>(eventId),
      'day': serializer.toJson<int>(day),
      'confirmedAt': serializer.toJson<DateTime>(confirmedAt),
    };
  }

  Completion copyWith({int? eventId, int? day, DateTime? confirmedAt}) =>
      Completion(
        eventId: eventId ?? this.eventId,
        day: day ?? this.day,
        confirmedAt: confirmedAt ?? this.confirmedAt,
      );
  Completion copyWithCompanion(CompletionsCompanion data) {
    return Completion(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      day: data.day.present ? data.day.value : this.day,
      confirmedAt: data.confirmedAt.present
          ? data.confirmedAt.value
          : this.confirmedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Completion(')
          ..write('eventId: $eventId, ')
          ..write('day: $day, ')
          ..write('confirmedAt: $confirmedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, day, confirmedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Completion &&
          other.eventId == this.eventId &&
          other.day == this.day &&
          other.confirmedAt == this.confirmedAt);
}

class CompletionsCompanion extends UpdateCompanion<Completion> {
  final Value<int> eventId;
  final Value<int> day;
  final Value<DateTime> confirmedAt;
  final Value<int> rowid;
  const CompletionsCompanion({
    this.eventId = const Value.absent(),
    this.day = const Value.absent(),
    this.confirmedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompletionsCompanion.insert({
    required int eventId,
    required int day,
    required DateTime confirmedAt,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       day = Value(day),
       confirmedAt = Value(confirmedAt);
  static Insertable<Completion> custom({
    Expression<int>? eventId,
    Expression<int>? day,
    Expression<DateTime>? confirmedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (day != null) 'day': day,
      if (confirmedAt != null) 'confirmed_at': confirmedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompletionsCompanion copyWith({
    Value<int>? eventId,
    Value<int>? day,
    Value<DateTime>? confirmedAt,
    Value<int>? rowid,
  }) {
    return CompletionsCompanion(
      eventId: eventId ?? this.eventId,
      day: day ?? this.day,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<int>(eventId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (confirmedAt.present) {
      map['confirmed_at'] = Variable<DateTime>(confirmedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletionsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('day: $day, ')
          ..write('confirmedAt: $confirmedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarRulesTable extends CalendarRules
    with TableInfo<$CalendarRulesTable, CalendarRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarRulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<int> calendarId = GeneratedColumn<int>(
    'calendar_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calendarNameMeta = const VerificationMeta(
    'calendarName',
  );
  @override
  late final GeneratedColumn<String> calendarName = GeneratedColumn<String>(
    'calendar_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pauseMeta = const VerificationMeta('pause');
  @override
  late final GeneratedColumn<bool> pause = GeneratedColumn<bool>(
    'pause',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pause" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _targetsMeta = const VerificationMeta(
    'targets',
  );
  @override
  late final GeneratedColumn<String> targets = GeneratedColumn<String>(
    'targets',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<int> unit = GeneratedColumn<int>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _beforeMeta = const VerificationMeta('before');
  @override
  late final GeneratedColumn<bool> before = GeneratedColumn<bool>(
    'before',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("before" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fromEndMeta = const VerificationMeta(
    'fromEnd',
  );
  @override
  late final GeneratedColumn<bool> fromEnd = GeneratedColumn<bool>(
    'from_end',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_end" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _atMinuteMeta = const VerificationMeta(
    'atMinute',
  );
  @override
  late final GeneratedColumn<int> atMinute = GeneratedColumn<int>(
    'at_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nagMinutesMeta = const VerificationMeta(
    'nagMinutes',
  );
  @override
  late final GeneratedColumn<int> nagMinutes = GeneratedColumn<int>(
    'nag_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _nagCountMeta = const VerificationMeta(
    'nagCount',
  );
  @override
  late final GeneratedColumn<int> nagCount = GeneratedColumn<int>(
    'nag_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    word,
    calendarId,
    calendarName,
    pause,
    targets,
    name,
    note,
    amount,
    unit,
    before,
    fromEnd,
    atMinute,
    nagMinutes,
    nagCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    }
    if (data.containsKey('calendar_name')) {
      context.handle(
        _calendarNameMeta,
        calendarName.isAcceptableOrUnknown(
          data['calendar_name']!,
          _calendarNameMeta,
        ),
      );
    }
    if (data.containsKey('pause')) {
      context.handle(
        _pauseMeta,
        pause.isAcceptableOrUnknown(data['pause']!, _pauseMeta),
      );
    }
    if (data.containsKey('targets')) {
      context.handle(
        _targetsMeta,
        targets.isAcceptableOrUnknown(data['targets']!, _targetsMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('before')) {
      context.handle(
        _beforeMeta,
        before.isAcceptableOrUnknown(data['before']!, _beforeMeta),
      );
    }
    if (data.containsKey('from_end')) {
      context.handle(
        _fromEndMeta,
        fromEnd.isAcceptableOrUnknown(data['from_end']!, _fromEndMeta),
      );
    }
    if (data.containsKey('at_minute')) {
      context.handle(
        _atMinuteMeta,
        atMinute.isAcceptableOrUnknown(data['at_minute']!, _atMinuteMeta),
      );
    }
    if (data.containsKey('nag_minutes')) {
      context.handle(
        _nagMinutesMeta,
        nagMinutes.isAcceptableOrUnknown(data['nag_minutes']!, _nagMinutesMeta),
      );
    }
    if (data.containsKey('nag_count')) {
      context.handle(
        _nagCountMeta,
        nagCount.isAcceptableOrUnknown(data['nag_count']!, _nagCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalendarRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calendar_id'],
      ),
      calendarName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_name'],
      )!,
      pause: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pause'],
      )!,
      targets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}targets'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit'],
      )!,
      before: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}before'],
      )!,
      fromEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_end'],
      )!,
      atMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_minute'],
      ),
      nagMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nag_minutes'],
      )!,
      nagCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nag_count'],
      ),
    );
  }

  @override
  $CalendarRulesTable createAlias(String alias) {
    return $CalendarRulesTable(attachedDatabase, alias);
  }
}

class CalendarRule extends DataClass implements Insertable<CalendarRule> {
  final int id;
  final String word;

  /// `null` heißt: alle Kalender.
  final int? calendarId;
  final String calendarName;

  /// Sonst wird erinnert.
  final bool pause;

  /// Nummern der Ereignisse, die pausieren, mit Komma. Leer heißt: alle.
  final String targets;
  final String name;
  final String note;
  final int amount;

  /// 0 Minuten, 1 Stunden, 2 Tage.
  final int unit;
  final bool before;
  final bool fromEnd;

  /// Nur bei Tagen: Uhrzeit in Minuten seit Mitternacht.
  final int? atMinute;
  final int nagMinutes;
  final int? nagCount;
  const CalendarRule({
    required this.id,
    required this.word,
    this.calendarId,
    required this.calendarName,
    required this.pause,
    required this.targets,
    required this.name,
    required this.note,
    required this.amount,
    required this.unit,
    required this.before,
    required this.fromEnd,
    this.atMinute,
    required this.nagMinutes,
    this.nagCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['word'] = Variable<String>(word);
    if (!nullToAbsent || calendarId != null) {
      map['calendar_id'] = Variable<int>(calendarId);
    }
    map['calendar_name'] = Variable<String>(calendarName);
    map['pause'] = Variable<bool>(pause);
    map['targets'] = Variable<String>(targets);
    map['name'] = Variable<String>(name);
    map['note'] = Variable<String>(note);
    map['amount'] = Variable<int>(amount);
    map['unit'] = Variable<int>(unit);
    map['before'] = Variable<bool>(before);
    map['from_end'] = Variable<bool>(fromEnd);
    if (!nullToAbsent || atMinute != null) {
      map['at_minute'] = Variable<int>(atMinute);
    }
    map['nag_minutes'] = Variable<int>(nagMinutes);
    if (!nullToAbsent || nagCount != null) {
      map['nag_count'] = Variable<int>(nagCount);
    }
    return map;
  }

  CalendarRulesCompanion toCompanion(bool nullToAbsent) {
    return CalendarRulesCompanion(
      id: Value(id),
      word: Value(word),
      calendarId: calendarId == null && nullToAbsent
          ? const Value.absent()
          : Value(calendarId),
      calendarName: Value(calendarName),
      pause: Value(pause),
      targets: Value(targets),
      name: Value(name),
      note: Value(note),
      amount: Value(amount),
      unit: Value(unit),
      before: Value(before),
      fromEnd: Value(fromEnd),
      atMinute: atMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(atMinute),
      nagMinutes: Value(nagMinutes),
      nagCount: nagCount == null && nullToAbsent
          ? const Value.absent()
          : Value(nagCount),
    );
  }

  factory CalendarRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarRule(
      id: serializer.fromJson<int>(json['id']),
      word: serializer.fromJson<String>(json['word']),
      calendarId: serializer.fromJson<int?>(json['calendarId']),
      calendarName: serializer.fromJson<String>(json['calendarName']),
      pause: serializer.fromJson<bool>(json['pause']),
      targets: serializer.fromJson<String>(json['targets']),
      name: serializer.fromJson<String>(json['name']),
      note: serializer.fromJson<String>(json['note']),
      amount: serializer.fromJson<int>(json['amount']),
      unit: serializer.fromJson<int>(json['unit']),
      before: serializer.fromJson<bool>(json['before']),
      fromEnd: serializer.fromJson<bool>(json['fromEnd']),
      atMinute: serializer.fromJson<int?>(json['atMinute']),
      nagMinutes: serializer.fromJson<int>(json['nagMinutes']),
      nagCount: serializer.fromJson<int?>(json['nagCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'word': serializer.toJson<String>(word),
      'calendarId': serializer.toJson<int?>(calendarId),
      'calendarName': serializer.toJson<String>(calendarName),
      'pause': serializer.toJson<bool>(pause),
      'targets': serializer.toJson<String>(targets),
      'name': serializer.toJson<String>(name),
      'note': serializer.toJson<String>(note),
      'amount': serializer.toJson<int>(amount),
      'unit': serializer.toJson<int>(unit),
      'before': serializer.toJson<bool>(before),
      'fromEnd': serializer.toJson<bool>(fromEnd),
      'atMinute': serializer.toJson<int?>(atMinute),
      'nagMinutes': serializer.toJson<int>(nagMinutes),
      'nagCount': serializer.toJson<int?>(nagCount),
    };
  }

  CalendarRule copyWith({
    int? id,
    String? word,
    Value<int?> calendarId = const Value.absent(),
    String? calendarName,
    bool? pause,
    String? targets,
    String? name,
    String? note,
    int? amount,
    int? unit,
    bool? before,
    bool? fromEnd,
    Value<int?> atMinute = const Value.absent(),
    int? nagMinutes,
    Value<int?> nagCount = const Value.absent(),
  }) => CalendarRule(
    id: id ?? this.id,
    word: word ?? this.word,
    calendarId: calendarId.present ? calendarId.value : this.calendarId,
    calendarName: calendarName ?? this.calendarName,
    pause: pause ?? this.pause,
    targets: targets ?? this.targets,
    name: name ?? this.name,
    note: note ?? this.note,
    amount: amount ?? this.amount,
    unit: unit ?? this.unit,
    before: before ?? this.before,
    fromEnd: fromEnd ?? this.fromEnd,
    atMinute: atMinute.present ? atMinute.value : this.atMinute,
    nagMinutes: nagMinutes ?? this.nagMinutes,
    nagCount: nagCount.present ? nagCount.value : this.nagCount,
  );
  CalendarRule copyWithCompanion(CalendarRulesCompanion data) {
    return CalendarRule(
      id: data.id.present ? data.id.value : this.id,
      word: data.word.present ? data.word.value : this.word,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      calendarName: data.calendarName.present
          ? data.calendarName.value
          : this.calendarName,
      pause: data.pause.present ? data.pause.value : this.pause,
      targets: data.targets.present ? data.targets.value : this.targets,
      name: data.name.present ? data.name.value : this.name,
      note: data.note.present ? data.note.value : this.note,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      before: data.before.present ? data.before.value : this.before,
      fromEnd: data.fromEnd.present ? data.fromEnd.value : this.fromEnd,
      atMinute: data.atMinute.present ? data.atMinute.value : this.atMinute,
      nagMinutes: data.nagMinutes.present
          ? data.nagMinutes.value
          : this.nagMinutes,
      nagCount: data.nagCount.present ? data.nagCount.value : this.nagCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarRule(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('calendarId: $calendarId, ')
          ..write('calendarName: $calendarName, ')
          ..write('pause: $pause, ')
          ..write('targets: $targets, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('before: $before, ')
          ..write('fromEnd: $fromEnd, ')
          ..write('atMinute: $atMinute, ')
          ..write('nagMinutes: $nagMinutes, ')
          ..write('nagCount: $nagCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    word,
    calendarId,
    calendarName,
    pause,
    targets,
    name,
    note,
    amount,
    unit,
    before,
    fromEnd,
    atMinute,
    nagMinutes,
    nagCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarRule &&
          other.id == this.id &&
          other.word == this.word &&
          other.calendarId == this.calendarId &&
          other.calendarName == this.calendarName &&
          other.pause == this.pause &&
          other.targets == this.targets &&
          other.name == this.name &&
          other.note == this.note &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.before == this.before &&
          other.fromEnd == this.fromEnd &&
          other.atMinute == this.atMinute &&
          other.nagMinutes == this.nagMinutes &&
          other.nagCount == this.nagCount);
}

class CalendarRulesCompanion extends UpdateCompanion<CalendarRule> {
  final Value<int> id;
  final Value<String> word;
  final Value<int?> calendarId;
  final Value<String> calendarName;
  final Value<bool> pause;
  final Value<String> targets;
  final Value<String> name;
  final Value<String> note;
  final Value<int> amount;
  final Value<int> unit;
  final Value<bool> before;
  final Value<bool> fromEnd;
  final Value<int?> atMinute;
  final Value<int> nagMinutes;
  final Value<int?> nagCount;
  const CalendarRulesCompanion({
    this.id = const Value.absent(),
    this.word = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.calendarName = const Value.absent(),
    this.pause = const Value.absent(),
    this.targets = const Value.absent(),
    this.name = const Value.absent(),
    this.note = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.before = const Value.absent(),
    this.fromEnd = const Value.absent(),
    this.atMinute = const Value.absent(),
    this.nagMinutes = const Value.absent(),
    this.nagCount = const Value.absent(),
  });
  CalendarRulesCompanion.insert({
    this.id = const Value.absent(),
    required String word,
    this.calendarId = const Value.absent(),
    this.calendarName = const Value.absent(),
    this.pause = const Value.absent(),
    this.targets = const Value.absent(),
    this.name = const Value.absent(),
    this.note = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.before = const Value.absent(),
    this.fromEnd = const Value.absent(),
    this.atMinute = const Value.absent(),
    this.nagMinutes = const Value.absent(),
    this.nagCount = const Value.absent(),
  }) : word = Value(word);
  static Insertable<CalendarRule> custom({
    Expression<int>? id,
    Expression<String>? word,
    Expression<int>? calendarId,
    Expression<String>? calendarName,
    Expression<bool>? pause,
    Expression<String>? targets,
    Expression<String>? name,
    Expression<String>? note,
    Expression<int>? amount,
    Expression<int>? unit,
    Expression<bool>? before,
    Expression<bool>? fromEnd,
    Expression<int>? atMinute,
    Expression<int>? nagMinutes,
    Expression<int>? nagCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (word != null) 'word': word,
      if (calendarId != null) 'calendar_id': calendarId,
      if (calendarName != null) 'calendar_name': calendarName,
      if (pause != null) 'pause': pause,
      if (targets != null) 'targets': targets,
      if (name != null) 'name': name,
      if (note != null) 'note': note,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (before != null) 'before': before,
      if (fromEnd != null) 'from_end': fromEnd,
      if (atMinute != null) 'at_minute': atMinute,
      if (nagMinutes != null) 'nag_minutes': nagMinutes,
      if (nagCount != null) 'nag_count': nagCount,
    });
  }

  CalendarRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? word,
    Value<int?>? calendarId,
    Value<String>? calendarName,
    Value<bool>? pause,
    Value<String>? targets,
    Value<String>? name,
    Value<String>? note,
    Value<int>? amount,
    Value<int>? unit,
    Value<bool>? before,
    Value<bool>? fromEnd,
    Value<int?>? atMinute,
    Value<int>? nagMinutes,
    Value<int?>? nagCount,
  }) {
    return CalendarRulesCompanion(
      id: id ?? this.id,
      word: word ?? this.word,
      calendarId: calendarId ?? this.calendarId,
      calendarName: calendarName ?? this.calendarName,
      pause: pause ?? this.pause,
      targets: targets ?? this.targets,
      name: name ?? this.name,
      note: note ?? this.note,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      before: before ?? this.before,
      fromEnd: fromEnd ?? this.fromEnd,
      atMinute: atMinute ?? this.atMinute,
      nagMinutes: nagMinutes ?? this.nagMinutes,
      nagCount: nagCount ?? this.nagCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<int>(calendarId.value);
    }
    if (calendarName.present) {
      map['calendar_name'] = Variable<String>(calendarName.value);
    }
    if (pause.present) {
      map['pause'] = Variable<bool>(pause.value);
    }
    if (targets.present) {
      map['targets'] = Variable<String>(targets.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<int>(unit.value);
    }
    if (before.present) {
      map['before'] = Variable<bool>(before.value);
    }
    if (fromEnd.present) {
      map['from_end'] = Variable<bool>(fromEnd.value);
    }
    if (atMinute.present) {
      map['at_minute'] = Variable<int>(atMinute.value);
    }
    if (nagMinutes.present) {
      map['nag_minutes'] = Variable<int>(nagMinutes.value);
    }
    if (nagCount.present) {
      map['nag_count'] = Variable<int>(nagCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarRulesCompanion(')
          ..write('id: $id, ')
          ..write('word: $word, ')
          ..write('calendarId: $calendarId, ')
          ..write('calendarName: $calendarName, ')
          ..write('pause: $pause, ')
          ..write('targets: $targets, ')
          ..write('name: $name, ')
          ..write('note: $note, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('before: $before, ')
          ..write('fromEnd: $fromEnd, ')
          ..write('atMinute: $atMinute, ')
          ..write('nagMinutes: $nagMinutes, ')
          ..write('nagCount: $nagCount')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final String json;
  const SettingsRow({required this.id, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(id: Value(id), json: Value(json));
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'json': serializer.toJson<String>(json),
    };
  }

  SettingsRow copyWith({int? id, String? json}) =>
      SettingsRow(id: id ?? this.id, json: json ?? this.json);
  SettingsRow copyWithCompanion(SettingsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow && other.id == this.id && other.json == this.json);
}

class SettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<String> json;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    required String json,
  }) : json = Value(json);
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
    });
  }

  SettingsCompanion copyWith({Value<int>? id, Value<String>? json}) {
    return SettingsCompanion(id: id ?? this.id, json: json ?? this.json);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EventsTable events = $EventsTable(this);
  late final $CompletionsTable completions = $CompletionsTable(this);
  late final $CalendarRulesTable calendarRules = $CalendarRulesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    events,
    completions,
    calendarRules,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('completions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$EventsTableCreateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> note,
  required int day,
  required int minute,
  required Repeat repeat,
  Value<int> weekdays,
  Value<bool> enabled,
  Value<int> nagMinutes,
  Value<int?> nagCount,
});
typedef $$EventsTableUpdateCompanionBuilder = EventsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> note,
  Value<int> day,
  Value<int> minute,
  Value<Repeat> repeat,
  Value<int> weekdays,
  Value<bool> enabled,
  Value<int> nagMinutes,
  Value<int?> nagCount,
});

final class $$EventsTableReferences
    extends BaseReferences<_$AppDatabase, $EventsTable, Event> {
  $$EventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CompletionsTable, List<Completion>>
  _completionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.completions,
    aliasName: 'events__id__completions__event_id',
  );

  $$CompletionsTableProcessedTableManager get completionsRefs {
    final manager = $$CompletionsTableTableManager(
      $_db,
      $_db.completions,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_completionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EventsTableFilterComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Repeat, Repeat, int> get repeat =>
      $composableBuilder(
        column: $table.repeat,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nagCount => $composableBuilder(
    column: $table.nagCount,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> completionsRefs(
    Expression<bool> Function($$CompletionsTableFilterComposer f) f,
  ) {
    final $$CompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.completions,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompletionsTableFilterComposer(
            $db: $db,
            $table: $db.completions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableOrderingComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nagCount => $composableBuilder(
    column: $table.nagCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventsTable> {
  $$EventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Repeat, int> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nagCount =>
      $composableBuilder(column: $table.nagCount, builder: (column) => column);

  Expression<T> completionsRefs<T extends Object>(
    Expression<T> Function($$CompletionsTableAnnotationComposer a) f,
  ) {
    final $$CompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.completions,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.completions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventsTable,
          Event,
          $$EventsTableFilterComposer,
          $$EventsTableOrderingComposer,
          $$EventsTableAnnotationComposer,
          $$EventsTableCreateCompanionBuilder,
          $$EventsTableUpdateCompanionBuilder,
          (Event, $$EventsTableReferences),
          Event,
          PrefetchHooks Function({bool completionsRefs})
        > {
  $$EventsTableTableManager(_$AppDatabase db, $EventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<Repeat> repeat = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> nagMinutes = const Value.absent(),
                Value<int?> nagCount = const Value.absent(),
              }) => EventsCompanion(
                id: id,
                name: name,
                note: note,
                day: day,
                minute: minute,
                repeat: repeat,
                weekdays: weekdays,
                enabled: enabled,
                nagMinutes: nagMinutes,
                nagCount: nagCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> note = const Value.absent(),
                required int day,
                required int minute,
                required Repeat repeat,
                Value<int> weekdays = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> nagMinutes = const Value.absent(),
                Value<int?> nagCount = const Value.absent(),
              }) => EventsCompanion.insert(
                id: id,
                name: name,
                note: note,
                day: day,
                minute: minute,
                repeat: repeat,
                weekdays: weekdays,
                enabled: enabled,
                nagMinutes: nagMinutes,
                nagCount: nagCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventsTable, Event>(table),
                  $$EventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({completionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (completionsRefs) db.completions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (completionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Event,
                      $EventsTable,
                      Completion,
                      $CompletionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$EventsTableReferences
                          ._completionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$EventsTableReferences(
                        db,
                        table,
                        p0,
                      ).completionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'event_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventsTable,
      Event,
      $$EventsTableFilterComposer,
      $$EventsTableOrderingComposer,
      $$EventsTableAnnotationComposer,
      $$EventsTableCreateCompanionBuilder,
      $$EventsTableUpdateCompanionBuilder,
      (Event, $$EventsTableReferences),
      Event,
      PrefetchHooks Function({bool completionsRefs})
    >;
typedef $$CompletionsTableCreateCompanionBuilder =
    CompletionsCompanion Function({
      required int eventId,
      required int day,
      required DateTime confirmedAt,
      Value<int> rowid,
    });
typedef $$CompletionsTableUpdateCompanionBuilder =
    CompletionsCompanion Function({
      Value<int> eventId,
      Value<int> day,
      Value<DateTime> confirmedAt,
      Value<int> rowid,
    });

final class $$CompletionsTableReferences
    extends BaseReferences<_$AppDatabase, $CompletionsTable, Completion> {
  $$CompletionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EventsTable _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('completions__event_id__events__id');

  $$EventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<int>('event_id')!;

    final manager = $$EventsTableTableManager(
      $_db,
      $_db.events,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$EventsTableFilterComposer get eventId {
    final $$EventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableFilterComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$EventsTableOrderingComposer get eventId {
    final $$EventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableOrderingComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<DateTime> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => column,
  );

  $$EventsTableAnnotationComposer get eventId {
    final $$EventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.events,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventsTableAnnotationComposer(
            $db: $db,
            $table: $db.events,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompletionsTable,
          Completion,
          $$CompletionsTableFilterComposer,
          $$CompletionsTableOrderingComposer,
          $$CompletionsTableAnnotationComposer,
          $$CompletionsTableCreateCompanionBuilder,
          $$CompletionsTableUpdateCompanionBuilder,
          (Completion, $$CompletionsTableReferences),
          Completion,
          PrefetchHooks Function({bool eventId})
        > {
  $$CompletionsTableTableManager(_$AppDatabase db, $CompletionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> eventId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<DateTime> confirmedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletionsCompanion(
                eventId: eventId,
                day: day,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int eventId,
                required int day,
                required DateTime confirmedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompletionsCompanion.insert(
                eventId: eventId,
                day: day,
                confirmedAt: confirmedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompletionsTable, Completion>(table),
                  $$CompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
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
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$CompletionsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$CompletionsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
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

typedef $$CompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompletionsTable,
      Completion,
      $$CompletionsTableFilterComposer,
      $$CompletionsTableOrderingComposer,
      $$CompletionsTableAnnotationComposer,
      $$CompletionsTableCreateCompanionBuilder,
      $$CompletionsTableUpdateCompanionBuilder,
      (Completion, $$CompletionsTableReferences),
      Completion,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$CalendarRulesTableCreateCompanionBuilder =
    CalendarRulesCompanion Function({
      Value<int> id,
      required String word,
      Value<int?> calendarId,
      Value<String> calendarName,
      Value<bool> pause,
      Value<String> targets,
      Value<String> name,
      Value<String> note,
      Value<int> amount,
      Value<int> unit,
      Value<bool> before,
      Value<bool> fromEnd,
      Value<int?> atMinute,
      Value<int> nagMinutes,
      Value<int?> nagCount,
    });
typedef $$CalendarRulesTableUpdateCompanionBuilder =
    CalendarRulesCompanion Function({
      Value<int> id,
      Value<String> word,
      Value<int?> calendarId,
      Value<String> calendarName,
      Value<bool> pause,
      Value<String> targets,
      Value<String> name,
      Value<String> note,
      Value<int> amount,
      Value<int> unit,
      Value<bool> before,
      Value<bool> fromEnd,
      Value<int?> atMinute,
      Value<int> nagMinutes,
      Value<int?> nagCount,
    });

class $$CalendarRulesTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarRulesTable> {
  $$CalendarRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarName => $composableBuilder(
    column: $table.calendarName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pause => $composableBuilder(
    column: $table.pause,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targets => $composableBuilder(
    column: $table.targets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromEnd => $composableBuilder(
    column: $table.fromEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atMinute => $composableBuilder(
    column: $table.atMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nagCount => $composableBuilder(
    column: $table.nagCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarRulesTable> {
  $$CalendarRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarName => $composableBuilder(
    column: $table.calendarName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pause => $composableBuilder(
    column: $table.pause,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targets => $composableBuilder(
    column: $table.targets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromEnd => $composableBuilder(
    column: $table.fromEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atMinute => $composableBuilder(
    column: $table.atMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nagCount => $composableBuilder(
    column: $table.nagCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarRulesTable> {
  $$CalendarRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<int> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calendarName => $composableBuilder(
    column: $table.calendarName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pause =>
      $composableBuilder(column: $table.pause, builder: (column) => column);

  GeneratedColumn<String> get targets =>
      $composableBuilder(column: $table.targets, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<bool> get before =>
      $composableBuilder(column: $table.before, builder: (column) => column);

  GeneratedColumn<bool> get fromEnd =>
      $composableBuilder(column: $table.fromEnd, builder: (column) => column);

  GeneratedColumn<int> get atMinute =>
      $composableBuilder(column: $table.atMinute, builder: (column) => column);

  GeneratedColumn<int> get nagMinutes => $composableBuilder(
    column: $table.nagMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nagCount =>
      $composableBuilder(column: $table.nagCount, builder: (column) => column);
}

class $$CalendarRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarRulesTable,
          CalendarRule,
          $$CalendarRulesTableFilterComposer,
          $$CalendarRulesTableOrderingComposer,
          $$CalendarRulesTableAnnotationComposer,
          $$CalendarRulesTableCreateCompanionBuilder,
          $$CalendarRulesTableUpdateCompanionBuilder,
          (
            CalendarRule,
            BaseReferences<_$AppDatabase, $CalendarRulesTable, CalendarRule>,
          ),
          CalendarRule,
          PrefetchHooks Function()
        > {
  $$CalendarRulesTableTableManager(_$AppDatabase db, $CalendarRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> word = const Value.absent(),
                Value<int?> calendarId = const Value.absent(),
                Value<String> calendarName = const Value.absent(),
                Value<bool> pause = const Value.absent(),
                Value<String> targets = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> unit = const Value.absent(),
                Value<bool> before = const Value.absent(),
                Value<bool> fromEnd = const Value.absent(),
                Value<int?> atMinute = const Value.absent(),
                Value<int> nagMinutes = const Value.absent(),
                Value<int?> nagCount = const Value.absent(),
              }) => CalendarRulesCompanion(
                id: id,
                word: word,
                calendarId: calendarId,
                calendarName: calendarName,
                pause: pause,
                targets: targets,
                name: name,
                note: note,
                amount: amount,
                unit: unit,
                before: before,
                fromEnd: fromEnd,
                atMinute: atMinute,
                nagMinutes: nagMinutes,
                nagCount: nagCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String word,
                Value<int?> calendarId = const Value.absent(),
                Value<String> calendarName = const Value.absent(),
                Value<bool> pause = const Value.absent(),
                Value<String> targets = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> unit = const Value.absent(),
                Value<bool> before = const Value.absent(),
                Value<bool> fromEnd = const Value.absent(),
                Value<int?> atMinute = const Value.absent(),
                Value<int> nagMinutes = const Value.absent(),
                Value<int?> nagCount = const Value.absent(),
              }) => CalendarRulesCompanion.insert(
                id: id,
                word: word,
                calendarId: calendarId,
                calendarName: calendarName,
                pause: pause,
                targets: targets,
                name: name,
                note: note,
                amount: amount,
                unit: unit,
                before: before,
                fromEnd: fromEnd,
                atMinute: atMinute,
                nagMinutes: nagMinutes,
                nagCount: nagCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarRulesTable, CalendarRule>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalendarRulesTable,
                    CalendarRule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarRulesTable,
      CalendarRule,
      $$CalendarRulesTableFilterComposer,
      $$CalendarRulesTableOrderingComposer,
      $$CalendarRulesTableAnnotationComposer,
      $$CalendarRulesTableCreateCompanionBuilder,
      $$CalendarRulesTableUpdateCompanionBuilder,
      (
        CalendarRule,
        BaseReferences<_$AppDatabase, $CalendarRulesTable, CalendarRule>,
      ),
      CalendarRule,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  required String json,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<String> json,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingsRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> json = const Value.absent(),
          }) => SettingsCompanion(id: id, json: json),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String json,
          }) => SettingsCompanion.insert(id: id, json: json),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingsRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingsRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingsRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingsRow>),
      SettingsRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db, _db.events);
  $$CompletionsTableTableManager get completions =>
      $$CompletionsTableTableManager(_db, _db.completions);
  $$CalendarRulesTableTableManager get calendarRules =>
      $$CalendarRulesTableTableManager(_db, _db.calendarRules);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
