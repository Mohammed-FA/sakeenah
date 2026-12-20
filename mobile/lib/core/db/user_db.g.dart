// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $RemoteRemindersTable extends RemoteReminders
    with TableInfo<$RemoteRemindersTable, RemoteReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemoteRemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleArMeta = const VerificationMeta(
    'titleAr',
  );
  @override
  late final GeneratedColumn<String> titleAr = GeneratedColumn<String>(
    'title_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyArMeta = const VerificationMeta('bodyAr');
  @override
  late final GeneratedColumn<String> bodyAr = GeneratedColumn<String>(
    'body_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleEnMeta = const VerificationMeta(
    'titleEn',
  );
  @override
  late final GeneratedColumn<String> titleEn = GeneratedColumn<String>(
    'title_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyEnMeta = const VerificationMeta('bodyEn');
  @override
  late final GeneratedColumn<String> bodyEn = GeneratedColumn<String>(
    'body_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bell'),
  );
  static const VerificationMeta _soundMeta = const VerificationMeta('sound');
  @override
  late final GeneratedColumn<String> sound = GeneratedColumn<String>(
    'sound',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('default'),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<DateTime> startAt = GeneratedColumn<DateTime>(
    'start_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expireAtMeta = const VerificationMeta(
    'expireAt',
  );
  @override
  late final GeneratedColumn<DateTime> expireAt = GeneratedColumn<DateTime>(
    'expire_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    titleAr,
    bodyAr,
    titleEn,
    bodyEn,
    icon,
    sound,
    priority,
    sortOrder,
    startAt,
    expireAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'remote_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<RemoteReminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title_ar')) {
      context.handle(
        _titleArMeta,
        titleAr.isAcceptableOrUnknown(data['title_ar']!, _titleArMeta),
      );
    } else if (isInserting) {
      context.missing(_titleArMeta);
    }
    if (data.containsKey('body_ar')) {
      context.handle(
        _bodyArMeta,
        bodyAr.isAcceptableOrUnknown(data['body_ar']!, _bodyArMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyArMeta);
    }
    if (data.containsKey('title_en')) {
      context.handle(
        _titleEnMeta,
        titleEn.isAcceptableOrUnknown(data['title_en']!, _titleEnMeta),
      );
    }
    if (data.containsKey('body_en')) {
      context.handle(
        _bodyEnMeta,
        bodyEn.isAcceptableOrUnknown(data['body_en']!, _bodyEnMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('sound')) {
      context.handle(
        _soundMeta,
        sound.isAcceptableOrUnknown(data['sound']!, _soundMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    }
    if (data.containsKey('expire_at')) {
      context.handle(
        _expireAtMeta,
        expireAt.isAcceptableOrUnknown(data['expire_at']!, _expireAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RemoteReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RemoteReminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      titleAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_ar'],
      )!,
      bodyAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_ar'],
      )!,
      titleEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_en'],
      ),
      bodyEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_en'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      sound: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sound'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at'],
      ),
      expireAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expire_at'],
      ),
    );
  }

  @override
  $RemoteRemindersTable createAlias(String alias) {
    return $RemoteRemindersTable(attachedDatabase, alias);
  }
}

class RemoteReminder extends DataClass implements Insertable<RemoteReminder> {
  final String id;
  final String category;
  final String titleAr;
  final String bodyAr;
  final String? titleEn;
  final String? bodyEn;
  final String icon;
  final String sound;
  final int priority;
  final int sortOrder;
  final DateTime? startAt;
  final DateTime? expireAt;
  const RemoteReminder({
    required this.id,
    required this.category,
    required this.titleAr,
    required this.bodyAr,
    this.titleEn,
    this.bodyEn,
    required this.icon,
    required this.sound,
    required this.priority,
    required this.sortOrder,
    this.startAt,
    this.expireAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['title_ar'] = Variable<String>(titleAr);
    map['body_ar'] = Variable<String>(bodyAr);
    if (!nullToAbsent || titleEn != null) {
      map['title_en'] = Variable<String>(titleEn);
    }
    if (!nullToAbsent || bodyEn != null) {
      map['body_en'] = Variable<String>(bodyEn);
    }
    map['icon'] = Variable<String>(icon);
    map['sound'] = Variable<String>(sound);
    map['priority'] = Variable<int>(priority);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || startAt != null) {
      map['start_at'] = Variable<DateTime>(startAt);
    }
    if (!nullToAbsent || expireAt != null) {
      map['expire_at'] = Variable<DateTime>(expireAt);
    }
    return map;
  }

  RemoteRemindersCompanion toCompanion(bool nullToAbsent) {
    return RemoteRemindersCompanion(
      id: Value(id),
      category: Value(category),
      titleAr: Value(titleAr),
      bodyAr: Value(bodyAr),
      titleEn: titleEn == null && nullToAbsent
          ? const Value.absent()
          : Value(titleEn),
      bodyEn: bodyEn == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyEn),
      icon: Value(icon),
      sound: Value(sound),
      priority: Value(priority),
      sortOrder: Value(sortOrder),
      startAt: startAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startAt),
      expireAt: expireAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expireAt),
    );
  }

  factory RemoteReminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RemoteReminder(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      titleAr: serializer.fromJson<String>(json['titleAr']),
      bodyAr: serializer.fromJson<String>(json['bodyAr']),
      titleEn: serializer.fromJson<String?>(json['titleEn']),
      bodyEn: serializer.fromJson<String?>(json['bodyEn']),
      icon: serializer.fromJson<String>(json['icon']),
      sound: serializer.fromJson<String>(json['sound']),
      priority: serializer.fromJson<int>(json['priority']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      startAt: serializer.fromJson<DateTime?>(json['startAt']),
      expireAt: serializer.fromJson<DateTime?>(json['expireAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'titleAr': serializer.toJson<String>(titleAr),
      'bodyAr': serializer.toJson<String>(bodyAr),
      'titleEn': serializer.toJson<String?>(titleEn),
      'bodyEn': serializer.toJson<String?>(bodyEn),
      'icon': serializer.toJson<String>(icon),
      'sound': serializer.toJson<String>(sound),
      'priority': serializer.toJson<int>(priority),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'startAt': serializer.toJson<DateTime?>(startAt),
      'expireAt': serializer.toJson<DateTime?>(expireAt),
    };
  }

  RemoteReminder copyWith({
    String? id,
    String? category,
    String? titleAr,
    String? bodyAr,
    Value<String?> titleEn = const Value.absent(),
    Value<String?> bodyEn = const Value.absent(),
    String? icon,
    String? sound,
    int? priority,
    int? sortOrder,
    Value<DateTime?> startAt = const Value.absent(),
    Value<DateTime?> expireAt = const Value.absent(),
  }) => RemoteReminder(
    id: id ?? this.id,
    category: category ?? this.category,
    titleAr: titleAr ?? this.titleAr,
    bodyAr: bodyAr ?? this.bodyAr,
    titleEn: titleEn.present ? titleEn.value : this.titleEn,
    bodyEn: bodyEn.present ? bodyEn.value : this.bodyEn,
    icon: icon ?? this.icon,
    sound: sound ?? this.sound,
    priority: priority ?? this.priority,
    sortOrder: sortOrder ?? this.sortOrder,
    startAt: startAt.present ? startAt.value : this.startAt,
    expireAt: expireAt.present ? expireAt.value : this.expireAt,
  );
  RemoteReminder copyWithCompanion(RemoteRemindersCompanion data) {
    return RemoteReminder(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      titleAr: data.titleAr.present ? data.titleAr.value : this.titleAr,
      bodyAr: data.bodyAr.present ? data.bodyAr.value : this.bodyAr,
      titleEn: data.titleEn.present ? data.titleEn.value : this.titleEn,
      bodyEn: data.bodyEn.present ? data.bodyEn.value : this.bodyEn,
      icon: data.icon.present ? data.icon.value : this.icon,
      sound: data.sound.present ? data.sound.value : this.sound,
      priority: data.priority.present ? data.priority.value : this.priority,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      expireAt: data.expireAt.present ? data.expireAt.value : this.expireAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RemoteReminder(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('titleAr: $titleAr, ')
          ..write('bodyAr: $bodyAr, ')
          ..write('titleEn: $titleEn, ')
          ..write('bodyEn: $bodyEn, ')
          ..write('icon: $icon, ')
          ..write('sound: $sound, ')
          ..write('priority: $priority, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startAt: $startAt, ')
          ..write('expireAt: $expireAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    category,
    titleAr,
    bodyAr,
    titleEn,
    bodyEn,
    icon,
    sound,
    priority,
    sortOrder,
    startAt,
    expireAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RemoteReminder &&
          other.id == this.id &&
          other.category == this.category &&
          other.titleAr == this.titleAr &&
          other.bodyAr == this.bodyAr &&
          other.titleEn == this.titleEn &&
          other.bodyEn == this.bodyEn &&
          other.icon == this.icon &&
          other.sound == this.sound &&
          other.priority == this.priority &&
          other.sortOrder == this.sortOrder &&
          other.startAt == this.startAt &&
          other.expireAt == this.expireAt);
}

class RemoteRemindersCompanion extends UpdateCompanion<RemoteReminder> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> titleAr;
  final Value<String> bodyAr;
  final Value<String?> titleEn;
  final Value<String?> bodyEn;
  final Value<String> icon;
  final Value<String> sound;
  final Value<int> priority;
  final Value<int> sortOrder;
  final Value<DateTime?> startAt;
  final Value<DateTime?> expireAt;
  final Value<int> rowid;
  const RemoteRemindersCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.titleAr = const Value.absent(),
    this.bodyAr = const Value.absent(),
    this.titleEn = const Value.absent(),
    this.bodyEn = const Value.absent(),
    this.icon = const Value.absent(),
    this.sound = const Value.absent(),
    this.priority = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.startAt = const Value.absent(),
    this.expireAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemoteRemindersCompanion.insert({
    required String id,
    required String category,
    required String titleAr,
    required String bodyAr,
    this.titleEn = const Value.absent(),
    this.bodyEn = const Value.absent(),
    this.icon = const Value.absent(),
    this.sound = const Value.absent(),
    this.priority = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.startAt = const Value.absent(),
    this.expireAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       category = Value(category),
       titleAr = Value(titleAr),
       bodyAr = Value(bodyAr);
  static Insertable<RemoteReminder> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? titleAr,
    Expression<String>? bodyAr,
    Expression<String>? titleEn,
    Expression<String>? bodyEn,
    Expression<String>? icon,
    Expression<String>? sound,
    Expression<int>? priority,
    Expression<int>? sortOrder,
    Expression<DateTime>? startAt,
    Expression<DateTime>? expireAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (titleAr != null) 'title_ar': titleAr,
      if (bodyAr != null) 'body_ar': bodyAr,
      if (titleEn != null) 'title_en': titleEn,
      if (bodyEn != null) 'body_en': bodyEn,
      if (icon != null) 'icon': icon,
      if (sound != null) 'sound': sound,
      if (priority != null) 'priority': priority,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (startAt != null) 'start_at': startAt,
      if (expireAt != null) 'expire_at': expireAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemoteRemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<String>? titleAr,
    Value<String>? bodyAr,
    Value<String?>? titleEn,
    Value<String?>? bodyEn,
    Value<String>? icon,
    Value<String>? sound,
    Value<int>? priority,
    Value<int>? sortOrder,
    Value<DateTime?>? startAt,
    Value<DateTime?>? expireAt,
    Value<int>? rowid,
  }) {
    return RemoteRemindersCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      titleAr: titleAr ?? this.titleAr,
      bodyAr: bodyAr ?? this.bodyAr,
      titleEn: titleEn ?? this.titleEn,
      bodyEn: bodyEn ?? this.bodyEn,
      icon: icon ?? this.icon,
      sound: sound ?? this.sound,
      priority: priority ?? this.priority,
      sortOrder: sortOrder ?? this.sortOrder,
      startAt: startAt ?? this.startAt,
      expireAt: expireAt ?? this.expireAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (titleAr.present) {
      map['title_ar'] = Variable<String>(titleAr.value);
    }
    if (bodyAr.present) {
      map['body_ar'] = Variable<String>(bodyAr.value);
    }
    if (titleEn.present) {
      map['title_en'] = Variable<String>(titleEn.value);
    }
    if (bodyEn.present) {
      map['body_en'] = Variable<String>(bodyEn.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sound.present) {
      map['sound'] = Variable<String>(sound.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<DateTime>(startAt.value);
    }
    if (expireAt.present) {
      map['expire_at'] = Variable<DateTime>(expireAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemoteRemindersCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('titleAr: $titleAr, ')
          ..write('bodyAr: $bodyAr, ')
          ..write('titleEn: $titleEn, ')
          ..write('bodyEn: $bodyEn, ')
          ..write('icon: $icon, ')
          ..write('sound: $sound, ')
          ..write('priority: $priority, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('startAt: $startAt, ')
          ..write('expireAt: $expireAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonalRemindersTable extends PersonalReminders
    with TableInfo<$PersonalRemindersTable, PersonalReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalRemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _daysMeta = const VerificationMeta('days');
  @override
  late final GeneratedColumn<int> days = GeneratedColumn<int>(
    'days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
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
  static const VerificationMeta _routeMeta = const VerificationMeta('route');
  @override
  late final GeneratedColumn<String> route = GeneratedColumn<String>(
    'route',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('/reminders'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bell'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    minute,
    days,
    enabled,
    route,
    icon,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('days')) {
      context.handle(
        _daysMeta,
        days.isAcceptableOrUnknown(data['days']!, _daysMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('route')) {
      context.handle(
        _routeMeta,
        route.isAcceptableOrUnknown(data['route']!, _routeMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      days: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      route: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
    );
  }

  @override
  $PersonalRemindersTable createAlias(String alias) {
    return $PersonalRemindersTable(attachedDatabase, alias);
  }
}

class PersonalReminderRow extends DataClass
    implements Insertable<PersonalReminderRow> {
  final int id;
  final String title;
  final String body;
  final int minute;
  final int days;
  final bool enabled;
  final String route;
  final String icon;
  const PersonalReminderRow({
    required this.id,
    required this.title,
    required this.body,
    required this.minute,
    required this.days,
    required this.enabled,
    required this.route,
    required this.icon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['minute'] = Variable<int>(minute);
    map['days'] = Variable<int>(days);
    map['enabled'] = Variable<bool>(enabled);
    map['route'] = Variable<String>(route);
    map['icon'] = Variable<String>(icon);
    return map;
  }

  PersonalRemindersCompanion toCompanion(bool nullToAbsent) {
    return PersonalRemindersCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      minute: Value(minute),
      days: Value(days),
      enabled: Value(enabled),
      route: Value(route),
      icon: Value(icon),
    );
  }

  factory PersonalReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalReminderRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      minute: serializer.fromJson<int>(json['minute']),
      days: serializer.fromJson<int>(json['days']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      route: serializer.fromJson<String>(json['route']),
      icon: serializer.fromJson<String>(json['icon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'minute': serializer.toJson<int>(minute),
      'days': serializer.toJson<int>(days),
      'enabled': serializer.toJson<bool>(enabled),
      'route': serializer.toJson<String>(route),
      'icon': serializer.toJson<String>(icon),
    };
  }

  PersonalReminderRow copyWith({
    int? id,
    String? title,
    String? body,
    int? minute,
    int? days,
    bool? enabled,
    String? route,
    String? icon,
  }) => PersonalReminderRow(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    minute: minute ?? this.minute,
    days: days ?? this.days,
    enabled: enabled ?? this.enabled,
    route: route ?? this.route,
    icon: icon ?? this.icon,
  );
  PersonalReminderRow copyWithCompanion(PersonalRemindersCompanion data) {
    return PersonalReminderRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      minute: data.minute.present ? data.minute.value : this.minute,
      days: data.days.present ? data.days.value : this.days,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      route: data.route.present ? data.route.value : this.route,
      icon: data.icon.present ? data.icon.value : this.icon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalReminderRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('minute: $minute, ')
          ..write('days: $days, ')
          ..write('enabled: $enabled, ')
          ..write('route: $route, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, body, minute, days, enabled, route, icon);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalReminderRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.minute == this.minute &&
          other.days == this.days &&
          other.enabled == this.enabled &&
          other.route == this.route &&
          other.icon == this.icon);
}

class PersonalRemindersCompanion extends UpdateCompanion<PersonalReminderRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> body;
  final Value<int> minute;
  final Value<int> days;
  final Value<bool> enabled;
  final Value<String> route;
  final Value<String> icon;
  const PersonalRemindersCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.minute = const Value.absent(),
    this.days = const Value.absent(),
    this.enabled = const Value.absent(),
    this.route = const Value.absent(),
    this.icon = const Value.absent(),
  });
  PersonalRemindersCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String body,
    required int minute,
    this.days = const Value.absent(),
    this.enabled = const Value.absent(),
    this.route = const Value.absent(),
    this.icon = const Value.absent(),
  }) : title = Value(title),
       body = Value(body),
       minute = Value(minute);
  static Insertable<PersonalReminderRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? minute,
    Expression<int>? days,
    Expression<bool>? enabled,
    Expression<String>? route,
    Expression<String>? icon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (minute != null) 'minute': minute,
      if (days != null) 'days': days,
      if (enabled != null) 'enabled': enabled,
      if (route != null) 'route': route,
      if (icon != null) 'icon': icon,
    });
  }

  PersonalRemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? body,
    Value<int>? minute,
    Value<int>? days,
    Value<bool>? enabled,
    Value<String>? route,
    Value<String>? icon,
  }) {
    return PersonalRemindersCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      minute: minute ?? this.minute,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
      route: route ?? this.route,
      icon: icon ?? this.icon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (days.present) {
      map['days'] = Variable<int>(days.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(route.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRemindersCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('minute: $minute, ')
          ..write('days: $days, ')
          ..write('enabled: $enabled, ')
          ..write('route: $route, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }
}

class $FavoritesTable extends Favorites
    with TableInfo<$FavoritesTable, Favorite> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoritesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<int> ref = GeneratedColumn<int>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, ref, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorites';
  @override
  VerificationContext validateIntegrity(
    Insertable<Favorite> instance, {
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
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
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
  Set<GeneratedColumn> get $primaryKey => {kind, ref};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoritesTable createAlias(String alias) {
    return $FavoritesTable(attachedDatabase, alias);
  }
}

class Favorite extends DataClass implements Insertable<Favorite> {
  final String kind;
  final int ref;
  final DateTime createdAt;
  const Favorite({
    required this.kind,
    required this.ref,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['ref'] = Variable<int>(ref);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      kind: Value(kind),
      ref: Value(ref),
      createdAt: Value(createdAt),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      kind: serializer.fromJson<String>(json['kind']),
      ref: serializer.fromJson<int>(json['ref']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'ref': serializer.toJson<int>(ref),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Favorite copyWith({String? kind, int? ref, DateTime? createdAt}) => Favorite(
    kind: kind ?? this.kind,
    ref: ref ?? this.ref,
    createdAt: createdAt ?? this.createdAt,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      kind: data.kind.present ? data.kind.value : this.kind,
      ref: data.ref.present ? data.ref.value : this.ref,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, ref, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.kind == this.kind &&
          other.ref == this.ref &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> kind;
  final Value<int> ref;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.kind = const Value.absent(),
    this.ref = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String kind,
    required int ref,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       ref = Value(ref);
  static Insertable<Favorite> custom({
    Expression<String>? kind,
    Expression<int>? ref,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (ref != null) 'ref': ref,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? kind,
    Value<int>? ref,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      kind: kind ?? this.kind,
      ref: ref ?? this.ref,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ref.present) {
      map['ref'] = Variable<int>(ref.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxTable extends Inbox with TableInfo<$InboxTable, InboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeMeta = const VerificationMeta('route');
  @override
  late final GeneratedColumn<String> route = GeneratedColumn<String>(
    'route',
    aliasedName,
    false,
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
  static const VerificationMeta _readMeta = const VerificationMeta('read');
  @override
  late final GeneratedColumn<bool> read = GeneratedColumn<bool>(
    'read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<bool> planned = GeneratedColumn<bool>(
    'planned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("planned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    title,
    body,
    route,
    category,
    read,
    planned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('route')) {
      context.handle(
        _routeMeta,
        route.isAcceptableOrUnknown(data['route']!, _routeMeta),
      );
    } else if (isInserting) {
      context.missing(_routeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('read')) {
      context.handle(
        _readMeta,
        read.isAcceptableOrUnknown(data['read']!, _readMeta),
      );
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      route: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      read: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}planned'],
      )!,
    );
  }

  @override
  $InboxTable createAlias(String alias) {
    return $InboxTable(attachedDatabase, alias);
  }
}

class InboxData extends DataClass implements Insertable<InboxData> {
  final String id;
  final DateTime at;
  final String title;
  final String body;
  final String route;
  final String category;
  final bool read;

  /// True for rows generated from the local schedule, which replanning may replace.
  final bool planned;
  const InboxData({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.route,
    required this.category,
    required this.read,
    required this.planned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<DateTime>(at);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['route'] = Variable<String>(route);
    map['category'] = Variable<String>(category);
    map['read'] = Variable<bool>(read);
    map['planned'] = Variable<bool>(planned);
    return map;
  }

  InboxCompanion toCompanion(bool nullToAbsent) {
    return InboxCompanion(
      id: Value(id),
      at: Value(at),
      title: Value(title),
      body: Value(body),
      route: Value(route),
      category: Value(category),
      read: Value(read),
      planned: Value(planned),
    );
  }

  factory InboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxData(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      route: serializer.fromJson<String>(json['route']),
      category: serializer.fromJson<String>(json['category']),
      read: serializer.fromJson<bool>(json['read']),
      planned: serializer.fromJson<bool>(json['planned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<DateTime>(at),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'route': serializer.toJson<String>(route),
      'category': serializer.toJson<String>(category),
      'read': serializer.toJson<bool>(read),
      'planned': serializer.toJson<bool>(planned),
    };
  }

  InboxData copyWith({
    String? id,
    DateTime? at,
    String? title,
    String? body,
    String? route,
    String? category,
    bool? read,
    bool? planned,
  }) => InboxData(
    id: id ?? this.id,
    at: at ?? this.at,
    title: title ?? this.title,
    body: body ?? this.body,
    route: route ?? this.route,
    category: category ?? this.category,
    read: read ?? this.read,
    planned: planned ?? this.planned,
  );
  InboxData copyWithCompanion(InboxCompanion data) {
    return InboxData(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      route: data.route.present ? data.route.value : this.route,
      category: data.category.present ? data.category.value : this.category,
      read: data.read.present ? data.read.value : this.read,
      planned: data.planned.present ? data.planned.value : this.planned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxData(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('route: $route, ')
          ..write('category: $category, ')
          ..write('read: $read, ')
          ..write('planned: $planned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, title, body, route, category, read, planned);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxData &&
          other.id == this.id &&
          other.at == this.at &&
          other.title == this.title &&
          other.body == this.body &&
          other.route == this.route &&
          other.category == this.category &&
          other.read == this.read &&
          other.planned == this.planned);
}

class InboxCompanion extends UpdateCompanion<InboxData> {
  final Value<String> id;
  final Value<DateTime> at;
  final Value<String> title;
  final Value<String> body;
  final Value<String> route;
  final Value<String> category;
  final Value<bool> read;
  final Value<bool> planned;
  final Value<int> rowid;
  const InboxCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.route = const Value.absent(),
    this.category = const Value.absent(),
    this.read = const Value.absent(),
    this.planned = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxCompanion.insert({
    required String id,
    required DateTime at,
    required String title,
    required String body,
    required String route,
    this.category = const Value.absent(),
    this.read = const Value.absent(),
    this.planned = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       title = Value(title),
       body = Value(body),
       route = Value(route);
  static Insertable<InboxData> custom({
    Expression<String>? id,
    Expression<DateTime>? at,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? route,
    Expression<String>? category,
    Expression<bool>? read,
    Expression<bool>? planned,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (route != null) 'route': route,
      if (category != null) 'category': category,
      if (read != null) 'read': read,
      if (planned != null) 'planned': planned,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? at,
    Value<String>? title,
    Value<String>? body,
    Value<String>? route,
    Value<String>? category,
    Value<bool>? read,
    Value<bool>? planned,
    Value<int>? rowid,
  }) {
    return InboxCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      title: title ?? this.title,
      body: body ?? this.body,
      route: route ?? this.route,
      category: category ?? this.category,
      read: read ?? this.read,
      planned: planned ?? this.planned,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(route.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (read.present) {
      map['read'] = Variable<bool>(read.value);
    }
    if (planned.present) {
      map['planned'] = Variable<bool>(planned.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('route: $route, ')
          ..write('category: $category, ')
          ..write('read: $read, ')
          ..write('planned: $planned, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasbeehSessionsTable extends TasbeehSessions
    with TableInfo<$TasbeehSessionsTable, TasbeehSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasbeehSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _phraseMeta = const VerificationMeta('phrase');
  @override
  late final GeneratedColumn<String> phrase = GeneratedColumn<String>(
    'phrase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, phrase, count, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasbeeh_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasbeehSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('phrase')) {
      context.handle(
        _phraseMeta,
        phrase.isAcceptableOrUnknown(data['phrase']!, _phraseMeta),
      );
    } else if (isInserting) {
      context.missing(_phraseMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TasbeehSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasbeehSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      phrase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $TasbeehSessionsTable createAlias(String alias) {
    return $TasbeehSessionsTable(attachedDatabase, alias);
  }
}

class TasbeehSession extends DataClass implements Insertable<TasbeehSession> {
  final int id;
  final String phrase;
  final int count;
  final DateTime at;
  const TasbeehSession({
    required this.id,
    required this.phrase,
    required this.count,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['phrase'] = Variable<String>(phrase);
    map['count'] = Variable<int>(count);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  TasbeehSessionsCompanion toCompanion(bool nullToAbsent) {
    return TasbeehSessionsCompanion(
      id: Value(id),
      phrase: Value(phrase),
      count: Value(count),
      at: Value(at),
    );
  }

  factory TasbeehSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasbeehSession(
      id: serializer.fromJson<int>(json['id']),
      phrase: serializer.fromJson<String>(json['phrase']),
      count: serializer.fromJson<int>(json['count']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'phrase': serializer.toJson<String>(phrase),
      'count': serializer.toJson<int>(count),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  TasbeehSession copyWith({
    int? id,
    String? phrase,
    int? count,
    DateTime? at,
  }) => TasbeehSession(
    id: id ?? this.id,
    phrase: phrase ?? this.phrase,
    count: count ?? this.count,
    at: at ?? this.at,
  );
  TasbeehSession copyWithCompanion(TasbeehSessionsCompanion data) {
    return TasbeehSession(
      id: data.id.present ? data.id.value : this.id,
      phrase: data.phrase.present ? data.phrase.value : this.phrase,
      count: data.count.present ? data.count.value : this.count,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasbeehSession(')
          ..write('id: $id, ')
          ..write('phrase: $phrase, ')
          ..write('count: $count, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, phrase, count, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasbeehSession &&
          other.id == this.id &&
          other.phrase == this.phrase &&
          other.count == this.count &&
          other.at == this.at);
}

class TasbeehSessionsCompanion extends UpdateCompanion<TasbeehSession> {
  final Value<int> id;
  final Value<String> phrase;
  final Value<int> count;
  final Value<DateTime> at;
  const TasbeehSessionsCompanion({
    this.id = const Value.absent(),
    this.phrase = const Value.absent(),
    this.count = const Value.absent(),
    this.at = const Value.absent(),
  });
  TasbeehSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String phrase,
    required int count,
    this.at = const Value.absent(),
  }) : phrase = Value(phrase),
       count = Value(count);
  static Insertable<TasbeehSession> custom({
    Expression<int>? id,
    Expression<String>? phrase,
    Expression<int>? count,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (phrase != null) 'phrase': phrase,
      if (count != null) 'count': count,
      if (at != null) 'at': at,
    });
  }

  TasbeehSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? phrase,
    Value<int>? count,
    Value<DateTime>? at,
  }) {
    return TasbeehSessionsCompanion(
      id: id ?? this.id,
      phrase: phrase ?? this.phrase,
      count: count ?? this.count,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (phrase.present) {
      map['phrase'] = Variable<String>(phrase.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasbeehSessionsCompanion(')
          ..write('id: $id, ')
          ..write('phrase: $phrase, ')
          ..write('count: $count, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $DhikrProgressTable extends DhikrProgress
    with TableInfo<$DhikrProgressTable, DhikrProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DhikrProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dhikrMeta = const VerificationMeta('dhikr');
  @override
  late final GeneratedColumn<int> dhikr = GeneratedColumn<int>(
    'dhikr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<int> done = GeneratedColumn<int>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dhikr, day, done];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dhikr_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<DhikrProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dhikr')) {
      context.handle(
        _dhikrMeta,
        dhikr.isAcceptableOrUnknown(data['dhikr']!, _dhikrMeta),
      );
    } else if (isInserting) {
      context.missing(_dhikrMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    } else if (isInserting) {
      context.missing(_doneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dhikr, day};
  @override
  DhikrProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DhikrProgressRow(
      dhikr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dhikr'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}done'],
      )!,
    );
  }

  @override
  $DhikrProgressTable createAlias(String alias) {
    return $DhikrProgressTable(attachedDatabase, alias);
  }
}

class DhikrProgressRow extends DataClass
    implements Insertable<DhikrProgressRow> {
  final int dhikr;
  final String day;
  final int done;
  const DhikrProgressRow({
    required this.dhikr,
    required this.day,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dhikr'] = Variable<int>(dhikr);
    map['day'] = Variable<String>(day);
    map['done'] = Variable<int>(done);
    return map;
  }

  DhikrProgressCompanion toCompanion(bool nullToAbsent) {
    return DhikrProgressCompanion(
      dhikr: Value(dhikr),
      day: Value(day),
      done: Value(done),
    );
  }

  factory DhikrProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DhikrProgressRow(
      dhikr: serializer.fromJson<int>(json['dhikr']),
      day: serializer.fromJson<String>(json['day']),
      done: serializer.fromJson<int>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dhikr': serializer.toJson<int>(dhikr),
      'day': serializer.toJson<String>(day),
      'done': serializer.toJson<int>(done),
    };
  }

  DhikrProgressRow copyWith({int? dhikr, String? day, int? done}) =>
      DhikrProgressRow(
        dhikr: dhikr ?? this.dhikr,
        day: day ?? this.day,
        done: done ?? this.done,
      );
  DhikrProgressRow copyWithCompanion(DhikrProgressCompanion data) {
    return DhikrProgressRow(
      dhikr: data.dhikr.present ? data.dhikr.value : this.dhikr,
      day: data.day.present ? data.day.value : this.day,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DhikrProgressRow(')
          ..write('dhikr: $dhikr, ')
          ..write('day: $day, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(dhikr, day, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DhikrProgressRow &&
          other.dhikr == this.dhikr &&
          other.day == this.day &&
          other.done == this.done);
}

class DhikrProgressCompanion extends UpdateCompanion<DhikrProgressRow> {
  final Value<int> dhikr;
  final Value<String> day;
  final Value<int> done;
  final Value<int> rowid;
  const DhikrProgressCompanion({
    this.dhikr = const Value.absent(),
    this.day = const Value.absent(),
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DhikrProgressCompanion.insert({
    required int dhikr,
    required String day,
    required int done,
    this.rowid = const Value.absent(),
  }) : dhikr = Value(dhikr),
       day = Value(day),
       done = Value(done);
  static Insertable<DhikrProgressRow> custom({
    Expression<int>? dhikr,
    Expression<String>? day,
    Expression<int>? done,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dhikr != null) 'dhikr': dhikr,
      if (day != null) 'day': day,
      if (done != null) 'done': done,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DhikrProgressCompanion copyWith({
    Value<int>? dhikr,
    Value<String>? day,
    Value<int>? done,
    Value<int>? rowid,
  }) {
    return DhikrProgressCompanion(
      dhikr: dhikr ?? this.dhikr,
      day: day ?? this.day,
      done: done ?? this.done,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dhikr.present) {
      map['dhikr'] = Variable<int>(dhikr.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (done.present) {
      map['done'] = Variable<int>(done.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DhikrProgressCompanion(')
          ..write('dhikr: $dhikr, ')
          ..write('day: $day, ')
          ..write('done: $done, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeyValuesTable extends KeyValues
    with TableInfo<$KeyValuesTable, KeyValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyValuesTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
  KeyValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyValue(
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
  $KeyValuesTable createAlias(String alias) {
    return $KeyValuesTable(attachedDatabase, alias);
  }
}

class KeyValue extends DataClass implements Insertable<KeyValue> {
  final String key;
  final String value;
  const KeyValue({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KeyValuesCompanion toCompanion(bool nullToAbsent) {
    return KeyValuesCompanion(key: Value(key), value: Value(value));
  }

  factory KeyValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyValue(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KeyValue copyWith({String? key, String? value}) =>
      KeyValue(key: key ?? this.key, value: value ?? this.value);
  KeyValue copyWithCompanion(KeyValuesCompanion data) {
    return KeyValue(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyValue(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyValue && other.key == this.key && other.value == this.value);
}

class KeyValuesCompanion extends UpdateCompanion<KeyValue> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KeyValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KeyValue> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyValuesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KeyValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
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
    return (StringBuffer('KeyValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDb extends GeneratedDatabase {
  _$UserDb(QueryExecutor e) : super(e);
  $UserDbManager get managers => $UserDbManager(this);
  late final $RemoteRemindersTable remoteReminders = $RemoteRemindersTable(
    this,
  );
  late final $PersonalRemindersTable personalReminders =
      $PersonalRemindersTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $InboxTable inbox = $InboxTable(this);
  late final $TasbeehSessionsTable tasbeehSessions = $TasbeehSessionsTable(
    this,
  );
  late final $DhikrProgressTable dhikrProgress = $DhikrProgressTable(this);
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    remoteReminders,
    personalReminders,
    favorites,
    inbox,
    tasbeehSessions,
    dhikrProgress,
    keyValues,
  ];
}

typedef $$RemoteRemindersTableCreateCompanionBuilder =
    RemoteRemindersCompanion Function({
      required String id,
      required String category,
      required String titleAr,
      required String bodyAr,
      Value<String?> titleEn,
      Value<String?> bodyEn,
      Value<String> icon,
      Value<String> sound,
      Value<int> priority,
      Value<int> sortOrder,
      Value<DateTime?> startAt,
      Value<DateTime?> expireAt,
      Value<int> rowid,
    });
typedef $$RemoteRemindersTableUpdateCompanionBuilder =
    RemoteRemindersCompanion Function({
      Value<String> id,
      Value<String> category,
      Value<String> titleAr,
      Value<String> bodyAr,
      Value<String?> titleEn,
      Value<String?> bodyEn,
      Value<String> icon,
      Value<String> sound,
      Value<int> priority,
      Value<int> sortOrder,
      Value<DateTime?> startAt,
      Value<DateTime?> expireAt,
      Value<int> rowid,
    });

class $$RemoteRemindersTableFilterComposer
    extends Composer<_$UserDb, $RemoteRemindersTable> {
  $$RemoteRemindersTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyAr => $composableBuilder(
    column: $table.bodyAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyEn => $composableBuilder(
    column: $table.bodyEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sound => $composableBuilder(
    column: $table.sound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemoteRemindersTableOrderingComposer
    extends Composer<_$UserDb, $RemoteRemindersTable> {
  $$RemoteRemindersTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleAr => $composableBuilder(
    column: $table.titleAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyAr => $composableBuilder(
    column: $table.bodyAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleEn => $composableBuilder(
    column: $table.titleEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyEn => $composableBuilder(
    column: $table.bodyEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sound => $composableBuilder(
    column: $table.sound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expireAt => $composableBuilder(
    column: $table.expireAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemoteRemindersTableAnnotationComposer
    extends Composer<_$UserDb, $RemoteRemindersTable> {
  $$RemoteRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get titleAr =>
      $composableBuilder(column: $table.titleAr, builder: (column) => column);

  GeneratedColumn<String> get bodyAr =>
      $composableBuilder(column: $table.bodyAr, builder: (column) => column);

  GeneratedColumn<String> get titleEn =>
      $composableBuilder(column: $table.titleEn, builder: (column) => column);

  GeneratedColumn<String> get bodyEn =>
      $composableBuilder(column: $table.bodyEn, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get sound =>
      $composableBuilder(column: $table.sound, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expireAt =>
      $composableBuilder(column: $table.expireAt, builder: (column) => column);
}

class $$RemoteRemindersTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $RemoteRemindersTable,
          RemoteReminder,
          $$RemoteRemindersTableFilterComposer,
          $$RemoteRemindersTableOrderingComposer,
          $$RemoteRemindersTableAnnotationComposer,
          $$RemoteRemindersTableCreateCompanionBuilder,
          $$RemoteRemindersTableUpdateCompanionBuilder,
          (
            RemoteReminder,
            BaseReferences<_$UserDb, $RemoteRemindersTable, RemoteReminder>,
          ),
          RemoteReminder,
          PrefetchHooks Function()
        > {
  $$RemoteRemindersTableTableManager(_$UserDb db, $RemoteRemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemoteRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemoteRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemoteRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> titleAr = const Value.absent(),
                Value<String> bodyAr = const Value.absent(),
                Value<String?> titleEn = const Value.absent(),
                Value<String?> bodyEn = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> sound = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime?> startAt = const Value.absent(),
                Value<DateTime?> expireAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemoteRemindersCompanion(
                id: id,
                category: category,
                titleAr: titleAr,
                bodyAr: bodyAr,
                titleEn: titleEn,
                bodyEn: bodyEn,
                icon: icon,
                sound: sound,
                priority: priority,
                sortOrder: sortOrder,
                startAt: startAt,
                expireAt: expireAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String category,
                required String titleAr,
                required String bodyAr,
                Value<String?> titleEn = const Value.absent(),
                Value<String?> bodyEn = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> sound = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime?> startAt = const Value.absent(),
                Value<DateTime?> expireAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemoteRemindersCompanion.insert(
                id: id,
                category: category,
                titleAr: titleAr,
                bodyAr: bodyAr,
                titleEn: titleEn,
                bodyEn: bodyEn,
                icon: icon,
                sound: sound,
                priority: priority,
                sortOrder: sortOrder,
                startAt: startAt,
                expireAt: expireAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemoteRemindersTable, RemoteReminder>(table),
                  BaseReferences<
                    _$UserDb,
                    $RemoteRemindersTable,
                    RemoteReminder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RemoteRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $RemoteRemindersTable,
      RemoteReminder,
      $$RemoteRemindersTableFilterComposer,
      $$RemoteRemindersTableOrderingComposer,
      $$RemoteRemindersTableAnnotationComposer,
      $$RemoteRemindersTableCreateCompanionBuilder,
      $$RemoteRemindersTableUpdateCompanionBuilder,
      (
        RemoteReminder,
        BaseReferences<_$UserDb, $RemoteRemindersTable, RemoteReminder>,
      ),
      RemoteReminder,
      PrefetchHooks Function()
    >;
typedef $$PersonalRemindersTableCreateCompanionBuilder =
    PersonalRemindersCompanion Function({
      Value<int> id,
      required String title,
      required String body,
      required int minute,
      Value<int> days,
      Value<bool> enabled,
      Value<String> route,
      Value<String> icon,
    });
typedef $$PersonalRemindersTableUpdateCompanionBuilder =
    PersonalRemindersCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> body,
      Value<int> minute,
      Value<int> days,
      Value<bool> enabled,
      Value<String> route,
      Value<String> icon,
    });

class $$PersonalRemindersTableFilterComposer
    extends Composer<_$UserDb, $PersonalRemindersTable> {
  $$PersonalRemindersTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalRemindersTableOrderingComposer
    extends Composer<_$UserDb, $PersonalRemindersTable> {
  $$PersonalRemindersTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get days => $composableBuilder(
    column: $table.days,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalRemindersTableAnnotationComposer
    extends Composer<_$UserDb, $PersonalRemindersTable> {
  $$PersonalRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<int> get days =>
      $composableBuilder(column: $table.days, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);
}

class $$PersonalRemindersTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $PersonalRemindersTable,
          PersonalReminderRow,
          $$PersonalRemindersTableFilterComposer,
          $$PersonalRemindersTableOrderingComposer,
          $$PersonalRemindersTableAnnotationComposer,
          $$PersonalRemindersTableCreateCompanionBuilder,
          $$PersonalRemindersTableUpdateCompanionBuilder,
          (
            PersonalReminderRow,
            BaseReferences<
              _$UserDb,
              $PersonalRemindersTable,
              PersonalReminderRow
            >,
          ),
          PersonalReminderRow,
          PrefetchHooks Function()
        > {
  $$PersonalRemindersTableTableManager(
    _$UserDb db,
    $PersonalRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalRemindersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<int> days = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<String> icon = const Value.absent(),
              }) => PersonalRemindersCompanion(
                id: id,
                title: title,
                body: body,
                minute: minute,
                days: days,
                enabled: enabled,
                route: route,
                icon: icon,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String body,
                required int minute,
                Value<int> days = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<String> icon = const Value.absent(),
              }) => PersonalRemindersCompanion.insert(
                id: id,
                title: title,
                body: body,
                minute: minute,
                days: days,
                enabled: enabled,
                route: route,
                icon: icon,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalRemindersTable, PersonalReminderRow>(
                    table,
                  ),
                  BaseReferences<
                    _$UserDb,
                    $PersonalRemindersTable,
                    PersonalReminderRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $PersonalRemindersTable,
      PersonalReminderRow,
      $$PersonalRemindersTableFilterComposer,
      $$PersonalRemindersTableOrderingComposer,
      $$PersonalRemindersTableAnnotationComposer,
      $$PersonalRemindersTableCreateCompanionBuilder,
      $$PersonalRemindersTableUpdateCompanionBuilder,
      (
        PersonalReminderRow,
        BaseReferences<_$UserDb, $PersonalRemindersTable, PersonalReminderRow>,
      ),
      PersonalReminderRow,
      PrefetchHooks Function()
    >;
typedef $$FavoritesTableCreateCompanionBuilder = FavoritesCompanion Function({
  required String kind,
  required int ref,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$FavoritesTableUpdateCompanionBuilder = FavoritesCompanion Function({
  Value<String> kind,
  Value<int> ref,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FavoritesTableFilterComposer
    extends Composer<_$UserDb, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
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

  ColumnFilters<int> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$UserDb, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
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

  ColumnOrderings<int> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$UserDb, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, BaseReferences<_$UserDb, $FavoritesTable, Favorite>),
          Favorite,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$UserDb db, $FavoritesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoritesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoritesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoritesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<int> ref = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                kind: kind,
                ref: ref,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required int ref,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                kind: kind,
                ref: ref,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FavoritesTable, Favorite>(table),
                  BaseReferences<_$UserDb, $FavoritesTable, Favorite>(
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

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, BaseReferences<_$UserDb, $FavoritesTable, Favorite>),
      Favorite,
      PrefetchHooks Function()
    >;
typedef $$InboxTableCreateCompanionBuilder = InboxCompanion Function({
  required String id,
  required DateTime at,
  required String title,
  required String body,
  required String route,
  Value<String> category,
  Value<bool> read,
  Value<bool> planned,
  Value<int> rowid,
});
typedef $$InboxTableUpdateCompanionBuilder = InboxCompanion Function({
  Value<String> id,
  Value<DateTime> at,
  Value<String> title,
  Value<String> body,
  Value<String> route,
  Value<String> category,
  Value<bool> read,
  Value<bool> planned,
  Value<int> rowid,
});

class $$InboxTableFilterComposer extends Composer<_$UserDb, $InboxTable> {
  $$InboxTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InboxTableOrderingComposer extends Composer<_$UserDb, $InboxTable> {
  $$InboxTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InboxTableAnnotationComposer extends Composer<_$UserDb, $InboxTable> {
  $$InboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<bool> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);
}

class $$InboxTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $InboxTable,
          InboxData,
          $$InboxTableFilterComposer,
          $$InboxTableOrderingComposer,
          $$InboxTableAnnotationComposer,
          $$InboxTableCreateCompanionBuilder,
          $$InboxTableUpdateCompanionBuilder,
          (InboxData, BaseReferences<_$UserDb, $InboxTable, InboxData>),
          InboxData,
          PrefetchHooks Function()
        > {
  $$InboxTableTableManager(_$UserDb db, $InboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<bool> planned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion(
                id: id,
                at: at,
                title: title,
                body: body,
                route: route,
                category: category,
                read: read,
                planned: planned,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime at,
                required String title,
                required String body,
                required String route,
                Value<String> category = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<bool> planned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxCompanion.insert(
                id: id,
                at: at,
                title: title,
                body: body,
                route: route,
                category: category,
                read: read,
                planned: planned,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InboxTable, InboxData>(table),
                  BaseReferences<_$UserDb, $InboxTable, InboxData>(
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

typedef $$InboxTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $InboxTable,
      InboxData,
      $$InboxTableFilterComposer,
      $$InboxTableOrderingComposer,
      $$InboxTableAnnotationComposer,
      $$InboxTableCreateCompanionBuilder,
      $$InboxTableUpdateCompanionBuilder,
      (InboxData, BaseReferences<_$UserDb, $InboxTable, InboxData>),
      InboxData,
      PrefetchHooks Function()
    >;
typedef $$TasbeehSessionsTableCreateCompanionBuilder =
    TasbeehSessionsCompanion Function({
      Value<int> id,
      required String phrase,
      required int count,
      Value<DateTime> at,
    });
typedef $$TasbeehSessionsTableUpdateCompanionBuilder =
    TasbeehSessionsCompanion Function({
      Value<int> id,
      Value<String> phrase,
      Value<int> count,
      Value<DateTime> at,
    });

class $$TasbeehSessionsTableFilterComposer
    extends Composer<_$UserDb, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableFilterComposer({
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

  ColumnFilters<String> get phrase => $composableBuilder(
    column: $table.phrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasbeehSessionsTableOrderingComposer
    extends Composer<_$UserDb, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get phrase => $composableBuilder(
    column: $table.phrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasbeehSessionsTableAnnotationComposer
    extends Composer<_$UserDb, $TasbeehSessionsTable> {
  $$TasbeehSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phrase =>
      $composableBuilder(column: $table.phrase, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$TasbeehSessionsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $TasbeehSessionsTable,
          TasbeehSession,
          $$TasbeehSessionsTableFilterComposer,
          $$TasbeehSessionsTableOrderingComposer,
          $$TasbeehSessionsTableAnnotationComposer,
          $$TasbeehSessionsTableCreateCompanionBuilder,
          $$TasbeehSessionsTableUpdateCompanionBuilder,
          (
            TasbeehSession,
            BaseReferences<_$UserDb, $TasbeehSessionsTable, TasbeehSession>,
          ),
          TasbeehSession,
          PrefetchHooks Function()
        > {
  $$TasbeehSessionsTableTableManager(_$UserDb db, $TasbeehSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasbeehSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasbeehSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasbeehSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> phrase = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => TasbeehSessionsCompanion(
                id: id,
                phrase: phrase,
                count: count,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String phrase,
                required int count,
                Value<DateTime> at = const Value.absent(),
              }) => TasbeehSessionsCompanion.insert(
                id: id,
                phrase: phrase,
                count: count,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasbeehSessionsTable, TasbeehSession>(table),
                  BaseReferences<
                    _$UserDb,
                    $TasbeehSessionsTable,
                    TasbeehSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasbeehSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $TasbeehSessionsTable,
      TasbeehSession,
      $$TasbeehSessionsTableFilterComposer,
      $$TasbeehSessionsTableOrderingComposer,
      $$TasbeehSessionsTableAnnotationComposer,
      $$TasbeehSessionsTableCreateCompanionBuilder,
      $$TasbeehSessionsTableUpdateCompanionBuilder,
      (
        TasbeehSession,
        BaseReferences<_$UserDb, $TasbeehSessionsTable, TasbeehSession>,
      ),
      TasbeehSession,
      PrefetchHooks Function()
    >;
typedef $$DhikrProgressTableCreateCompanionBuilder =
    DhikrProgressCompanion Function({
      required int dhikr,
      required String day,
      required int done,
      Value<int> rowid,
    });
typedef $$DhikrProgressTableUpdateCompanionBuilder =
    DhikrProgressCompanion Function({
      Value<int> dhikr,
      Value<String> day,
      Value<int> done,
      Value<int> rowid,
    });

class $$DhikrProgressTableFilterComposer
    extends Composer<_$UserDb, $DhikrProgressTable> {
  $$DhikrProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DhikrProgressTableOrderingComposer
    extends Composer<_$UserDb, $DhikrProgressTable> {
  $$DhikrProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dhikr => $composableBuilder(
    column: $table.dhikr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DhikrProgressTableAnnotationComposer
    extends Composer<_$UserDb, $DhikrProgressTable> {
  $$DhikrProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dhikr =>
      $composableBuilder(column: $table.dhikr, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);
}

class $$DhikrProgressTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $DhikrProgressTable,
          DhikrProgressRow,
          $$DhikrProgressTableFilterComposer,
          $$DhikrProgressTableOrderingComposer,
          $$DhikrProgressTableAnnotationComposer,
          $$DhikrProgressTableCreateCompanionBuilder,
          $$DhikrProgressTableUpdateCompanionBuilder,
          (
            DhikrProgressRow,
            BaseReferences<_$UserDb, $DhikrProgressTable, DhikrProgressRow>,
          ),
          DhikrProgressRow,
          PrefetchHooks Function()
        > {
  $$DhikrProgressTableTableManager(_$UserDb db, $DhikrProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DhikrProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DhikrProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DhikrProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dhikr = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DhikrProgressCompanion(
                dhikr: dhikr,
                day: day,
                done: done,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int dhikr,
                required String day,
                required int done,
                Value<int> rowid = const Value.absent(),
              }) => DhikrProgressCompanion.insert(
                dhikr: dhikr,
                day: day,
                done: done,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DhikrProgressTable, DhikrProgressRow>(table),
                  BaseReferences<
                    _$UserDb,
                    $DhikrProgressTable,
                    DhikrProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DhikrProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $DhikrProgressTable,
      DhikrProgressRow,
      $$DhikrProgressTableFilterComposer,
      $$DhikrProgressTableOrderingComposer,
      $$DhikrProgressTableAnnotationComposer,
      $$DhikrProgressTableCreateCompanionBuilder,
      $$DhikrProgressTableUpdateCompanionBuilder,
      (
        DhikrProgressRow,
        BaseReferences<_$UserDb, $DhikrProgressTable, DhikrProgressRow>,
      ),
      DhikrProgressRow,
      PrefetchHooks Function()
    >;
typedef $$KeyValuesTableCreateCompanionBuilder = KeyValuesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KeyValuesTableUpdateCompanionBuilder = KeyValuesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KeyValuesTableFilterComposer
    extends Composer<_$UserDb, $KeyValuesTable> {
  $$KeyValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyValuesTableOrderingComposer
    extends Composer<_$UserDb, $KeyValuesTable> {
  $$KeyValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyValuesTableAnnotationComposer
    extends Composer<_$UserDb, $KeyValuesTable> {
  $$KeyValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KeyValuesTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $KeyValuesTable,
          KeyValue,
          $$KeyValuesTableFilterComposer,
          $$KeyValuesTableOrderingComposer,
          $$KeyValuesTableAnnotationComposer,
          $$KeyValuesTableCreateCompanionBuilder,
          $$KeyValuesTableUpdateCompanionBuilder,
          (KeyValue, BaseReferences<_$UserDb, $KeyValuesTable, KeyValue>),
          KeyValue,
          PrefetchHooks Function()
        > {
  $$KeyValuesTableTableManager(_$UserDb db, $KeyValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeyValuesTable, KeyValue>(table),
                  BaseReferences<_$UserDb, $KeyValuesTable, KeyValue>(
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

typedef $$KeyValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $KeyValuesTable,
      KeyValue,
      $$KeyValuesTableFilterComposer,
      $$KeyValuesTableOrderingComposer,
      $$KeyValuesTableAnnotationComposer,
      $$KeyValuesTableCreateCompanionBuilder,
      $$KeyValuesTableUpdateCompanionBuilder,
      (KeyValue, BaseReferences<_$UserDb, $KeyValuesTable, KeyValue>),
      KeyValue,
      PrefetchHooks Function()
    >;

class $UserDbManager {
  final _$UserDb _db;
  $UserDbManager(this._db);
  $$RemoteRemindersTableTableManager get remoteReminders =>
      $$RemoteRemindersTableTableManager(_db, _db.remoteReminders);
  $$PersonalRemindersTableTableManager get personalReminders =>
      $$PersonalRemindersTableTableManager(_db, _db.personalReminders);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$InboxTableTableManager get inbox =>
      $$InboxTableTableManager(_db, _db.inbox);
  $$TasbeehSessionsTableTableManager get tasbeehSessions =>
      $$TasbeehSessionsTableTableManager(_db, _db.tasbeehSessions);
  $$DhikrProgressTableTableManager get dhikrProgress =>
      $$DhikrProgressTableTableManager(_db, _db.dhikrProgress);
  $$KeyValuesTableTableManager get keyValues =>
      $$KeyValuesTableTableManager(_db, _db.keyValues);
}
