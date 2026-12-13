// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountBooksTable extends AccountBooks
    with TableInfo<$AccountBooksTable, AccountBook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountBooksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverMeta = const VerificationMeta('cover');
  @override
  late final GeneratedColumn<String> cover = GeneratedColumn<String>(
    'cover',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ACTIVE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    cover,
    sort,
    isDefault,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountBook> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cover')) {
      context.handle(
        _coverMeta,
        cover.isAcceptableOrUnknown(data['cover']!, _coverMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountBook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountBook(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cover: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $AccountBooksTable createAlias(String alias) {
    return $AccountBooksTable(attachedDatabase, alias);
  }
}

class AccountBook extends DataClass implements Insertable<AccountBook> {
  final int id;
  final String code;
  final String name;
  final String? cover;
  final int sort;
  final bool isDefault;
  final String status;
  const AccountBook({
    required this.id,
    required this.code,
    required this.name,
    this.cover,
    required this.sort,
    required this.isDefault,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cover != null) {
      map['cover'] = Variable<String>(cover);
    }
    map['sort'] = Variable<int>(sort);
    map['is_default'] = Variable<bool>(isDefault);
    map['status'] = Variable<String>(status);
    return map;
  }

  AccountBooksCompanion toCompanion(bool nullToAbsent) {
    return AccountBooksCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      cover: cover == null && nullToAbsent
          ? const Value.absent()
          : Value(cover),
      sort: Value(sort),
      isDefault: Value(isDefault),
      status: Value(status),
    );
  }

  factory AccountBook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountBook(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      cover: serializer.fromJson<String?>(json['cover']),
      sort: serializer.fromJson<int>(json['sort']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'cover': serializer.toJson<String?>(cover),
      'sort': serializer.toJson<int>(sort),
      'isDefault': serializer.toJson<bool>(isDefault),
      'status': serializer.toJson<String>(status),
    };
  }

  AccountBook copyWith({
    int? id,
    String? code,
    String? name,
    Value<String?> cover = const Value.absent(),
    int? sort,
    bool? isDefault,
    String? status,
  }) => AccountBook(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    cover: cover.present ? cover.value : this.cover,
    sort: sort ?? this.sort,
    isDefault: isDefault ?? this.isDefault,
    status: status ?? this.status,
  );
  AccountBook copyWithCompanion(AccountBooksCompanion data) {
    return AccountBook(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      cover: data.cover.present ? data.cover.value : this.cover,
      sort: data.sort.present ? data.sort.value : this.sort,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountBook(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('cover: $cover, ')
          ..write('sort: $sort, ')
          ..write('isDefault: $isDefault, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, code, name, cover, sort, isDefault, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountBook &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.cover == this.cover &&
          other.sort == this.sort &&
          other.isDefault == this.isDefault &&
          other.status == this.status);
}

class AccountBooksCompanion extends UpdateCompanion<AccountBook> {
  final Value<int> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> cover;
  final Value<int> sort;
  final Value<bool> isDefault;
  final Value<String> status;
  const AccountBooksCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.cover = const Value.absent(),
    this.sort = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.status = const Value.absent(),
  });
  AccountBooksCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required String name,
    this.cover = const Value.absent(),
    this.sort = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.status = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<AccountBook> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? cover,
    Expression<int>? sort,
    Expression<bool>? isDefault,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (cover != null) 'cover': cover,
      if (sort != null) 'sort': sort,
      if (isDefault != null) 'is_default': isDefault,
      if (status != null) 'status': status,
    });
  }

  AccountBooksCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? cover,
    Value<int>? sort,
    Value<bool>? isDefault,
    Value<String>? status,
  }) {
    return AccountBooksCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      cover: cover ?? this.cover,
      sort: sort ?? this.sort,
      isDefault: isDefault ?? this.isDefault,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cover.present) {
      map['cover'] = Variable<String>(cover.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountBooksCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('cover: $cover, ')
          ..write('sort: $sort, ')
          ..write('isDefault: $isDefault, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconCodeMeta = const VerificationMeta(
    'iconCode',
  );
  @override
  late final GeneratedColumn<String> iconCode = GeneratedColumn<String>(
    'icon_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moneyFlowMeta = const VerificationMeta(
    'moneyFlow',
  );
  @override
  late final GeneratedColumn<String> moneyFlow = GeneratedColumn<String>(
    'money_flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('OUTFLOW'),
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _keepAliveMeta = const VerificationMeta(
    'keepAlive',
  );
  @override
  late final GeneratedColumn<bool> keepAlive = GeneratedColumn<bool>(
    'keep_alive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_alive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    bookId,
    name,
    icon,
    iconCode,
    moneyFlow,
    parentId,
    sort,
    keepAlive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('icon_code')) {
      context.handle(
        _iconCodeMeta,
        iconCode.isAcceptableOrUnknown(data['icon_code']!, _iconCodeMeta),
      );
    }
    if (data.containsKey('money_flow')) {
      context.handle(
        _moneyFlowMeta,
        moneyFlow.isAcceptableOrUnknown(data['money_flow']!, _moneyFlowMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('keep_alive')) {
      context.handle(
        _keepAliveMeta,
        keepAlive.isAcceptableOrUnknown(data['keep_alive']!, _keepAliveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      iconCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_code'],
      ),
      moneyFlow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}money_flow'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      keepAlive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_alive'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String code;
  final int? bookId;
  final String name;
  final String? icon;
  final String? iconCode;
  final String moneyFlow;
  final int? parentId;
  final int sort;
  final bool keepAlive;
  const Category({
    required this.id,
    required this.code,
    this.bookId,
    required this.name,
    this.icon,
    this.iconCode,
    required this.moneyFlow,
    this.parentId,
    required this.sort,
    required this.keepAlive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    if (!nullToAbsent || iconCode != null) {
      map['icon_code'] = Variable<String>(iconCode);
    }
    map['money_flow'] = Variable<String>(moneyFlow);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['sort'] = Variable<int>(sort);
    map['keep_alive'] = Variable<bool>(keepAlive);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      code: Value(code),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      iconCode: iconCode == null && nullToAbsent
          ? const Value.absent()
          : Value(iconCode),
      moneyFlow: Value(moneyFlow),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      sort: Value(sort),
      keepAlive: Value(keepAlive),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String?>(json['icon']),
      iconCode: serializer.fromJson<String?>(json['iconCode']),
      moneyFlow: serializer.fromJson<String>(json['moneyFlow']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      sort: serializer.fromJson<int>(json['sort']),
      keepAlive: serializer.fromJson<bool>(json['keepAlive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String?>(icon),
      'iconCode': serializer.toJson<String?>(iconCode),
      'moneyFlow': serializer.toJson<String>(moneyFlow),
      'parentId': serializer.toJson<int?>(parentId),
      'sort': serializer.toJson<int>(sort),
      'keepAlive': serializer.toJson<bool>(keepAlive),
    };
  }

  Category copyWith({
    int? id,
    String? code,
    Value<int?> bookId = const Value.absent(),
    String? name,
    Value<String?> icon = const Value.absent(),
    Value<String?> iconCode = const Value.absent(),
    String? moneyFlow,
    Value<int?> parentId = const Value.absent(),
    int? sort,
    bool? keepAlive,
  }) => Category(
    id: id ?? this.id,
    code: code ?? this.code,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    icon: icon.present ? icon.value : this.icon,
    iconCode: iconCode.present ? iconCode.value : this.iconCode,
    moneyFlow: moneyFlow ?? this.moneyFlow,
    parentId: parentId.present ? parentId.value : this.parentId,
    sort: sort ?? this.sort,
    keepAlive: keepAlive ?? this.keepAlive,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      iconCode: data.iconCode.present ? data.iconCode.value : this.iconCode,
      moneyFlow: data.moneyFlow.present ? data.moneyFlow.value : this.moneyFlow,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      sort: data.sort.present ? data.sort.value : this.sort,
      keepAlive: data.keepAlive.present ? data.keepAlive.value : this.keepAlive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('iconCode: $iconCode, ')
          ..write('moneyFlow: $moneyFlow, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('keepAlive: $keepAlive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    bookId,
    name,
    icon,
    iconCode,
    moneyFlow,
    parentId,
    sort,
    keepAlive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.code == this.code &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.iconCode == this.iconCode &&
          other.moneyFlow == this.moneyFlow &&
          other.parentId == this.parentId &&
          other.sort == this.sort &&
          other.keepAlive == this.keepAlive);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> code;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<String?> icon;
  final Value<String?> iconCode;
  final Value<String> moneyFlow;
  final Value<int?> parentId;
  final Value<int> sort;
  final Value<bool> keepAlive;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.iconCode = const Value.absent(),
    this.moneyFlow = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.keepAlive = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    this.bookId = const Value.absent(),
    required String name,
    this.icon = const Value.absent(),
    this.iconCode = const Value.absent(),
    this.moneyFlow = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sort = const Value.absent(),
    this.keepAlive = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? iconCode,
    Expression<String>? moneyFlow,
    Expression<int>? parentId,
    Expression<int>? sort,
    Expression<bool>? keepAlive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (iconCode != null) 'icon_code': iconCode,
      if (moneyFlow != null) 'money_flow': moneyFlow,
      if (parentId != null) 'parent_id': parentId,
      if (sort != null) 'sort': sort,
      if (keepAlive != null) 'keep_alive': keepAlive,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<int?>? bookId,
    Value<String>? name,
    Value<String?>? icon,
    Value<String?>? iconCode,
    Value<String>? moneyFlow,
    Value<int?>? parentId,
    Value<int>? sort,
    Value<bool>? keepAlive,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      iconCode: iconCode ?? this.iconCode,
      moneyFlow: moneyFlow ?? this.moneyFlow,
      parentId: parentId ?? this.parentId,
      sort: sort ?? this.sort,
      keepAlive: keepAlive ?? this.keepAlive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (iconCode.present) {
      map['icon_code'] = Variable<String>(iconCode.value);
    }
    if (moneyFlow.present) {
      map['money_flow'] = Variable<String>(moneyFlow.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (keepAlive.present) {
      map['keep_alive'] = Variable<bool>(keepAlive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('iconCode: $iconCode, ')
          ..write('moneyFlow: $moneyFlow, ')
          ..write('parentId: $parentId, ')
          ..write('sort: $sort, ')
          ..write('keepAlive: $keepAlive')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, Bill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moneyCentsMeta = const VerificationMeta(
    'moneyCents',
  );
  @override
  late final GeneratedColumn<int> moneyCents = GeneratedColumn<int>(
    'money_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moneyFlowMeta = const VerificationMeta(
    'moneyFlow',
  );
  @override
  late final GeneratedColumn<String> moneyFlow = GeneratedColumn<String>(
    'money_flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('OUTFLOW'),
  );
  static const VerificationMeta _billDateMeta = const VerificationMeta(
    'billDate',
  );
  @override
  late final GeneratedColumn<String> billDate = GeneratedColumn<String>(
    'bill_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remarkMeta = const VerificationMeta('remark');
  @override
  late final GeneratedColumn<String> remark = GeneratedColumn<String>(
    'remark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transferAssetIdMeta = const VerificationMeta(
    'transferAssetId',
  );
  @override
  late final GeneratedColumn<int> transferAssetId = GeneratedColumn<int>(
    'transfer_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _borrowAssetIdMeta = const VerificationMeta(
    'borrowAssetId',
  );
  @override
  late final GeneratedColumn<int> borrowAssetId = GeneratedColumn<int>(
    'borrow_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagIdsMeta = const VerificationMeta('tagIds');
  @override
  late final GeneratedColumn<String> tagIds = GeneratedColumn<String>(
    'tag_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagesMeta = const VerificationMeta('images');
  @override
  late final GeneratedColumn<String> images = GeneratedColumn<String>(
    'images',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _isIncludeBillMeta = const VerificationMeta(
    'isIncludeBill',
  );
  @override
  late final GeneratedColumn<bool> isIncludeBill = GeneratedColumn<bool>(
    'is_include_bill',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_include_bill" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isIncludeBudgetMeta = const VerificationMeta(
    'isIncludeBudget',
  );
  @override
  late final GeneratedColumn<bool> isIncludeBudget = GeneratedColumn<bool>(
    'is_include_budget',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_include_budget" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reimbursementStatusMeta =
      const VerificationMeta('reimbursementStatus');
  @override
  late final GeneratedColumn<int> reimbursementStatus = GeneratedColumn<int>(
    'reimbursement_status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    bookId,
    categoryId,
    moneyCents,
    moneyFlow,
    billDate,
    remark,
    assetId,
    transferAssetId,
    borrowAssetId,
    tagIds,
    images,
    source,
    isIncludeBill,
    isIncludeBudget,
    reimbursementStatus,
    deleted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('money_cents')) {
      context.handle(
        _moneyCentsMeta,
        moneyCents.isAcceptableOrUnknown(data['money_cents']!, _moneyCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_moneyCentsMeta);
    }
    if (data.containsKey('money_flow')) {
      context.handle(
        _moneyFlowMeta,
        moneyFlow.isAcceptableOrUnknown(data['money_flow']!, _moneyFlowMeta),
      );
    }
    if (data.containsKey('bill_date')) {
      context.handle(
        _billDateMeta,
        billDate.isAcceptableOrUnknown(data['bill_date']!, _billDateMeta),
      );
    } else if (isInserting) {
      context.missing(_billDateMeta);
    }
    if (data.containsKey('remark')) {
      context.handle(
        _remarkMeta,
        remark.isAcceptableOrUnknown(data['remark']!, _remarkMeta),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('transfer_asset_id')) {
      context.handle(
        _transferAssetIdMeta,
        transferAssetId.isAcceptableOrUnknown(
          data['transfer_asset_id']!,
          _transferAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('borrow_asset_id')) {
      context.handle(
        _borrowAssetIdMeta,
        borrowAssetId.isAcceptableOrUnknown(
          data['borrow_asset_id']!,
          _borrowAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('tag_ids')) {
      context.handle(
        _tagIdsMeta,
        tagIds.isAcceptableOrUnknown(data['tag_ids']!, _tagIdsMeta),
      );
    }
    if (data.containsKey('images')) {
      context.handle(
        _imagesMeta,
        images.isAcceptableOrUnknown(data['images']!, _imagesMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('is_include_bill')) {
      context.handle(
        _isIncludeBillMeta,
        isIncludeBill.isAcceptableOrUnknown(
          data['is_include_bill']!,
          _isIncludeBillMeta,
        ),
      );
    }
    if (data.containsKey('is_include_budget')) {
      context.handle(
        _isIncludeBudgetMeta,
        isIncludeBudget.isAcceptableOrUnknown(
          data['is_include_budget']!,
          _isIncludeBudgetMeta,
        ),
      );
    }
    if (data.containsKey('reimbursement_status')) {
      context.handle(
        _reimbursementStatusMeta,
        reimbursementStatus.isAcceptableOrUnknown(
          data['reimbursement_status']!,
          _reimbursementStatusMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      moneyCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}money_cents'],
      )!,
      moneyFlow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}money_flow'],
      )!,
      billDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_date'],
      )!,
      remark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      transferAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transfer_asset_id'],
      ),
      borrowAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borrow_asset_id'],
      ),
      tagIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_ids'],
      ),
      images: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}images'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      isIncludeBill: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_include_bill'],
      )!,
      isIncludeBudget: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_include_budget'],
      )!,
      reimbursementStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reimbursement_status'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class Bill extends DataClass implements Insertable<Bill> {
  final int id;
  final String code;
  final int bookId;
  final int? categoryId;
  final int moneyCents;
  final String moneyFlow;
  final String billDate;
  final String? remark;
  final int? assetId;
  final int? transferAssetId;
  final int? borrowAssetId;
  final String? tagIds;
  final String? images;
  final String source;
  final bool isIncludeBill;
  final bool isIncludeBudget;
  final int reimbursementStatus;
  final bool deleted;
  final String? createdAt;
  final String? updatedAt;
  const Bill({
    required this.id,
    required this.code,
    required this.bookId,
    this.categoryId,
    required this.moneyCents,
    required this.moneyFlow,
    required this.billDate,
    this.remark,
    this.assetId,
    this.transferAssetId,
    this.borrowAssetId,
    this.tagIds,
    this.images,
    required this.source,
    required this.isIncludeBill,
    required this.isIncludeBudget,
    required this.reimbursementStatus,
    required this.deleted,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['book_id'] = Variable<int>(bookId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['money_cents'] = Variable<int>(moneyCents);
    map['money_flow'] = Variable<String>(moneyFlow);
    map['bill_date'] = Variable<String>(billDate);
    if (!nullToAbsent || remark != null) {
      map['remark'] = Variable<String>(remark);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    if (!nullToAbsent || transferAssetId != null) {
      map['transfer_asset_id'] = Variable<int>(transferAssetId);
    }
    if (!nullToAbsent || borrowAssetId != null) {
      map['borrow_asset_id'] = Variable<int>(borrowAssetId);
    }
    if (!nullToAbsent || tagIds != null) {
      map['tag_ids'] = Variable<String>(tagIds);
    }
    if (!nullToAbsent || images != null) {
      map['images'] = Variable<String>(images);
    }
    map['source'] = Variable<String>(source);
    map['is_include_bill'] = Variable<bool>(isIncludeBill);
    map['is_include_budget'] = Variable<bool>(isIncludeBudget);
    map['reimbursement_status'] = Variable<int>(reimbursementStatus);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(updatedAt);
    }
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      code: Value(code),
      bookId: Value(bookId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      moneyCents: Value(moneyCents),
      moneyFlow: Value(moneyFlow),
      billDate: Value(billDate),
      remark: remark == null && nullToAbsent
          ? const Value.absent()
          : Value(remark),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      transferAssetId: transferAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferAssetId),
      borrowAssetId: borrowAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(borrowAssetId),
      tagIds: tagIds == null && nullToAbsent
          ? const Value.absent()
          : Value(tagIds),
      images: images == null && nullToAbsent
          ? const Value.absent()
          : Value(images),
      source: Value(source),
      isIncludeBill: Value(isIncludeBill),
      isIncludeBudget: Value(isIncludeBudget),
      reimbursementStatus: Value(reimbursementStatus),
      deleted: Value(deleted),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Bill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bill(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      bookId: serializer.fromJson<int>(json['bookId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      moneyCents: serializer.fromJson<int>(json['moneyCents']),
      moneyFlow: serializer.fromJson<String>(json['moneyFlow']),
      billDate: serializer.fromJson<String>(json['billDate']),
      remark: serializer.fromJson<String?>(json['remark']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      transferAssetId: serializer.fromJson<int?>(json['transferAssetId']),
      borrowAssetId: serializer.fromJson<int?>(json['borrowAssetId']),
      tagIds: serializer.fromJson<String?>(json['tagIds']),
      images: serializer.fromJson<String?>(json['images']),
      source: serializer.fromJson<String>(json['source']),
      isIncludeBill: serializer.fromJson<bool>(json['isIncludeBill']),
      isIncludeBudget: serializer.fromJson<bool>(json['isIncludeBudget']),
      reimbursementStatus: serializer.fromJson<int>(
        json['reimbursementStatus'],
      ),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'bookId': serializer.toJson<int>(bookId),
      'categoryId': serializer.toJson<int?>(categoryId),
      'moneyCents': serializer.toJson<int>(moneyCents),
      'moneyFlow': serializer.toJson<String>(moneyFlow),
      'billDate': serializer.toJson<String>(billDate),
      'remark': serializer.toJson<String?>(remark),
      'assetId': serializer.toJson<int?>(assetId),
      'transferAssetId': serializer.toJson<int?>(transferAssetId),
      'borrowAssetId': serializer.toJson<int?>(borrowAssetId),
      'tagIds': serializer.toJson<String?>(tagIds),
      'images': serializer.toJson<String?>(images),
      'source': serializer.toJson<String>(source),
      'isIncludeBill': serializer.toJson<bool>(isIncludeBill),
      'isIncludeBudget': serializer.toJson<bool>(isIncludeBudget),
      'reimbursementStatus': serializer.toJson<int>(reimbursementStatus),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<String?>(createdAt),
      'updatedAt': serializer.toJson<String?>(updatedAt),
    };
  }

  Bill copyWith({
    int? id,
    String? code,
    int? bookId,
    Value<int?> categoryId = const Value.absent(),
    int? moneyCents,
    String? moneyFlow,
    String? billDate,
    Value<String?> remark = const Value.absent(),
    Value<int?> assetId = const Value.absent(),
    Value<int?> transferAssetId = const Value.absent(),
    Value<int?> borrowAssetId = const Value.absent(),
    Value<String?> tagIds = const Value.absent(),
    Value<String?> images = const Value.absent(),
    String? source,
    bool? isIncludeBill,
    bool? isIncludeBudget,
    int? reimbursementStatus,
    bool? deleted,
    Value<String?> createdAt = const Value.absent(),
    Value<String?> updatedAt = const Value.absent(),
  }) => Bill(
    id: id ?? this.id,
    code: code ?? this.code,
    bookId: bookId ?? this.bookId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    moneyCents: moneyCents ?? this.moneyCents,
    moneyFlow: moneyFlow ?? this.moneyFlow,
    billDate: billDate ?? this.billDate,
    remark: remark.present ? remark.value : this.remark,
    assetId: assetId.present ? assetId.value : this.assetId,
    transferAssetId: transferAssetId.present
        ? transferAssetId.value
        : this.transferAssetId,
    borrowAssetId: borrowAssetId.present
        ? borrowAssetId.value
        : this.borrowAssetId,
    tagIds: tagIds.present ? tagIds.value : this.tagIds,
    images: images.present ? images.value : this.images,
    source: source ?? this.source,
    isIncludeBill: isIncludeBill ?? this.isIncludeBill,
    isIncludeBudget: isIncludeBudget ?? this.isIncludeBudget,
    reimbursementStatus: reimbursementStatus ?? this.reimbursementStatus,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Bill copyWithCompanion(BillsCompanion data) {
    return Bill(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      moneyCents: data.moneyCents.present
          ? data.moneyCents.value
          : this.moneyCents,
      moneyFlow: data.moneyFlow.present ? data.moneyFlow.value : this.moneyFlow,
      billDate: data.billDate.present ? data.billDate.value : this.billDate,
      remark: data.remark.present ? data.remark.value : this.remark,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      transferAssetId: data.transferAssetId.present
          ? data.transferAssetId.value
          : this.transferAssetId,
      borrowAssetId: data.borrowAssetId.present
          ? data.borrowAssetId.value
          : this.borrowAssetId,
      tagIds: data.tagIds.present ? data.tagIds.value : this.tagIds,
      images: data.images.present ? data.images.value : this.images,
      source: data.source.present ? data.source.value : this.source,
      isIncludeBill: data.isIncludeBill.present
          ? data.isIncludeBill.value
          : this.isIncludeBill,
      isIncludeBudget: data.isIncludeBudget.present
          ? data.isIncludeBudget.value
          : this.isIncludeBudget,
      reimbursementStatus: data.reimbursementStatus.present
          ? data.reimbursementStatus.value
          : this.reimbursementStatus,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bill(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('moneyCents: $moneyCents, ')
          ..write('moneyFlow: $moneyFlow, ')
          ..write('billDate: $billDate, ')
          ..write('remark: $remark, ')
          ..write('assetId: $assetId, ')
          ..write('transferAssetId: $transferAssetId, ')
          ..write('borrowAssetId: $borrowAssetId, ')
          ..write('tagIds: $tagIds, ')
          ..write('images: $images, ')
          ..write('source: $source, ')
          ..write('isIncludeBill: $isIncludeBill, ')
          ..write('isIncludeBudget: $isIncludeBudget, ')
          ..write('reimbursementStatus: $reimbursementStatus, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    bookId,
    categoryId,
    moneyCents,
    moneyFlow,
    billDate,
    remark,
    assetId,
    transferAssetId,
    borrowAssetId,
    tagIds,
    images,
    source,
    isIncludeBill,
    isIncludeBudget,
    reimbursementStatus,
    deleted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bill &&
          other.id == this.id &&
          other.code == this.code &&
          other.bookId == this.bookId &&
          other.categoryId == this.categoryId &&
          other.moneyCents == this.moneyCents &&
          other.moneyFlow == this.moneyFlow &&
          other.billDate == this.billDate &&
          other.remark == this.remark &&
          other.assetId == this.assetId &&
          other.transferAssetId == this.transferAssetId &&
          other.borrowAssetId == this.borrowAssetId &&
          other.tagIds == this.tagIds &&
          other.images == this.images &&
          other.source == this.source &&
          other.isIncludeBill == this.isIncludeBill &&
          other.isIncludeBudget == this.isIncludeBudget &&
          other.reimbursementStatus == this.reimbursementStatus &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BillsCompanion extends UpdateCompanion<Bill> {
  final Value<int> id;
  final Value<String> code;
  final Value<int> bookId;
  final Value<int?> categoryId;
  final Value<int> moneyCents;
  final Value<String> moneyFlow;
  final Value<String> billDate;
  final Value<String?> remark;
  final Value<int?> assetId;
  final Value<int?> transferAssetId;
  final Value<int?> borrowAssetId;
  final Value<String?> tagIds;
  final Value<String?> images;
  final Value<String> source;
  final Value<bool> isIncludeBill;
  final Value<bool> isIncludeBudget;
  final Value<int> reimbursementStatus;
  final Value<bool> deleted;
  final Value<String?> createdAt;
  final Value<String?> updatedAt;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.bookId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.moneyCents = const Value.absent(),
    this.moneyFlow = const Value.absent(),
    this.billDate = const Value.absent(),
    this.remark = const Value.absent(),
    this.assetId = const Value.absent(),
    this.transferAssetId = const Value.absent(),
    this.borrowAssetId = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.images = const Value.absent(),
    this.source = const Value.absent(),
    this.isIncludeBill = const Value.absent(),
    this.isIncludeBudget = const Value.absent(),
    this.reimbursementStatus = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required int bookId,
    this.categoryId = const Value.absent(),
    required int moneyCents,
    this.moneyFlow = const Value.absent(),
    required String billDate,
    this.remark = const Value.absent(),
    this.assetId = const Value.absent(),
    this.transferAssetId = const Value.absent(),
    this.borrowAssetId = const Value.absent(),
    this.tagIds = const Value.absent(),
    this.images = const Value.absent(),
    this.source = const Value.absent(),
    this.isIncludeBill = const Value.absent(),
    this.isIncludeBudget = const Value.absent(),
    this.reimbursementStatus = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : code = Value(code),
       bookId = Value(bookId),
       moneyCents = Value(moneyCents),
       billDate = Value(billDate);
  static Insertable<Bill> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<int>? bookId,
    Expression<int>? categoryId,
    Expression<int>? moneyCents,
    Expression<String>? moneyFlow,
    Expression<String>? billDate,
    Expression<String>? remark,
    Expression<int>? assetId,
    Expression<int>? transferAssetId,
    Expression<int>? borrowAssetId,
    Expression<String>? tagIds,
    Expression<String>? images,
    Expression<String>? source,
    Expression<bool>? isIncludeBill,
    Expression<bool>? isIncludeBudget,
    Expression<int>? reimbursementStatus,
    Expression<bool>? deleted,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (bookId != null) 'book_id': bookId,
      if (categoryId != null) 'category_id': categoryId,
      if (moneyCents != null) 'money_cents': moneyCents,
      if (moneyFlow != null) 'money_flow': moneyFlow,
      if (billDate != null) 'bill_date': billDate,
      if (remark != null) 'remark': remark,
      if (assetId != null) 'asset_id': assetId,
      if (transferAssetId != null) 'transfer_asset_id': transferAssetId,
      if (borrowAssetId != null) 'borrow_asset_id': borrowAssetId,
      if (tagIds != null) 'tag_ids': tagIds,
      if (images != null) 'images': images,
      if (source != null) 'source': source,
      if (isIncludeBill != null) 'is_include_bill': isIncludeBill,
      if (isIncludeBudget != null) 'is_include_budget': isIncludeBudget,
      if (reimbursementStatus != null)
        'reimbursement_status': reimbursementStatus,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<int>? bookId,
    Value<int?>? categoryId,
    Value<int>? moneyCents,
    Value<String>? moneyFlow,
    Value<String>? billDate,
    Value<String?>? remark,
    Value<int?>? assetId,
    Value<int?>? transferAssetId,
    Value<int?>? borrowAssetId,
    Value<String?>? tagIds,
    Value<String?>? images,
    Value<String>? source,
    Value<bool>? isIncludeBill,
    Value<bool>? isIncludeBudget,
    Value<int>? reimbursementStatus,
    Value<bool>? deleted,
    Value<String?>? createdAt,
    Value<String?>? updatedAt,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      bookId: bookId ?? this.bookId,
      categoryId: categoryId ?? this.categoryId,
      moneyCents: moneyCents ?? this.moneyCents,
      moneyFlow: moneyFlow ?? this.moneyFlow,
      billDate: billDate ?? this.billDate,
      remark: remark ?? this.remark,
      assetId: assetId ?? this.assetId,
      transferAssetId: transferAssetId ?? this.transferAssetId,
      borrowAssetId: borrowAssetId ?? this.borrowAssetId,
      tagIds: tagIds ?? this.tagIds,
      images: images ?? this.images,
      source: source ?? this.source,
      isIncludeBill: isIncludeBill ?? this.isIncludeBill,
      isIncludeBudget: isIncludeBudget ?? this.isIncludeBudget,
      reimbursementStatus: reimbursementStatus ?? this.reimbursementStatus,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (moneyCents.present) {
      map['money_cents'] = Variable<int>(moneyCents.value);
    }
    if (moneyFlow.present) {
      map['money_flow'] = Variable<String>(moneyFlow.value);
    }
    if (billDate.present) {
      map['bill_date'] = Variable<String>(billDate.value);
    }
    if (remark.present) {
      map['remark'] = Variable<String>(remark.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (transferAssetId.present) {
      map['transfer_asset_id'] = Variable<int>(transferAssetId.value);
    }
    if (borrowAssetId.present) {
      map['borrow_asset_id'] = Variable<int>(borrowAssetId.value);
    }
    if (tagIds.present) {
      map['tag_ids'] = Variable<String>(tagIds.value);
    }
    if (images.present) {
      map['images'] = Variable<String>(images.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (isIncludeBill.present) {
      map['is_include_bill'] = Variable<bool>(isIncludeBill.value);
    }
    if (isIncludeBudget.present) {
      map['is_include_budget'] = Variable<bool>(isIncludeBudget.value);
    }
    if (reimbursementStatus.present) {
      map['reimbursement_status'] = Variable<int>(reimbursementStatus.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('moneyCents: $moneyCents, ')
          ..write('moneyFlow: $moneyFlow, ')
          ..write('billDate: $billDate, ')
          ..write('remark: $remark, ')
          ..write('assetId: $assetId, ')
          ..write('transferAssetId: $transferAssetId, ')
          ..write('borrowAssetId: $borrowAssetId, ')
          ..write('tagIds: $tagIds, ')
          ..write('images: $images, ')
          ..write('source: $source, ')
          ..write('isIncludeBill: $isIncludeBill, ')
          ..write('isIncludeBudget: $isIncludeBudget, ')
          ..write('reimbursementStatus: $reimbursementStatus, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetTypeMeta = const VerificationMeta(
    'assetType',
  );
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
    'asset_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cash'),
  );
  static const VerificationMeta _balanceCentsMeta = const VerificationMeta(
    'balanceCents',
  );
  @override
  late final GeneratedColumn<int> balanceCents = GeneratedColumn<int>(
    'balance_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _creditCentsMeta = const VerificationMeta(
    'creditCents',
  );
  @override
  late final GeneratedColumn<int> creditCents = GeneratedColumn<int>(
    'credit_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('RMB'),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLiabilityMeta = const VerificationMeta(
    'isLiability',
  );
  @override
  late final GeneratedColumn<bool> isLiability = GeneratedColumn<bool>(
    'is_liability',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_liability" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reckonInMeta = const VerificationMeta(
    'reckonIn',
  );
  @override
  late final GeneratedColumn<bool> reckonIn = GeneratedColumn<bool>(
    'reckon_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reckon_in" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ACTIVE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    bookId,
    name,
    assetType,
    balanceCents,
    creditCents,
    currency,
    icon,
    isLiability,
    reckonIn,
    sort,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(
        _assetTypeMeta,
        assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta),
      );
    }
    if (data.containsKey('balance_cents')) {
      context.handle(
        _balanceCentsMeta,
        balanceCents.isAcceptableOrUnknown(
          data['balance_cents']!,
          _balanceCentsMeta,
        ),
      );
    }
    if (data.containsKey('credit_cents')) {
      context.handle(
        _creditCentsMeta,
        creditCents.isAcceptableOrUnknown(
          data['credit_cents']!,
          _creditCentsMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('is_liability')) {
      context.handle(
        _isLiabilityMeta,
        isLiability.isAcceptableOrUnknown(
          data['is_liability']!,
          _isLiabilityMeta,
        ),
      );
    }
    if (data.containsKey('reckon_in')) {
      context.handle(
        _reckonInMeta,
        reckonIn.isAcceptableOrUnknown(data['reckon_in']!, _reckonInMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      assetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_type'],
      )!,
      balanceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_cents'],
      )!,
      creditCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_cents'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      isLiability: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_liability'],
      )!,
      reckonIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reckon_in'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }
}

class Asset extends DataClass implements Insertable<Asset> {
  final int id;
  final String code;
  final int? bookId;
  final String name;
  final String assetType;
  final int balanceCents;
  final int creditCents;
  final String currency;
  final String? icon;
  final bool isLiability;
  final bool reckonIn;
  final int sort;
  final String status;
  const Asset({
    required this.id,
    required this.code,
    this.bookId,
    required this.name,
    required this.assetType,
    required this.balanceCents,
    required this.creditCents,
    required this.currency,
    this.icon,
    required this.isLiability,
    required this.reckonIn,
    required this.sort,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    map['asset_type'] = Variable<String>(assetType);
    map['balance_cents'] = Variable<int>(balanceCents);
    map['credit_cents'] = Variable<int>(creditCents);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['is_liability'] = Variable<bool>(isLiability);
    map['reckon_in'] = Variable<bool>(reckonIn);
    map['sort'] = Variable<int>(sort);
    map['status'] = Variable<String>(status);
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      code: Value(code),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      assetType: Value(assetType),
      balanceCents: Value(balanceCents),
      creditCents: Value(creditCents),
      currency: Value(currency),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      isLiability: Value(isLiability),
      reckonIn: Value(reckonIn),
      sort: Value(sort),
      status: Value(status),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      assetType: serializer.fromJson<String>(json['assetType']),
      balanceCents: serializer.fromJson<int>(json['balanceCents']),
      creditCents: serializer.fromJson<int>(json['creditCents']),
      currency: serializer.fromJson<String>(json['currency']),
      icon: serializer.fromJson<String?>(json['icon']),
      isLiability: serializer.fromJson<bool>(json['isLiability']),
      reckonIn: serializer.fromJson<bool>(json['reckonIn']),
      sort: serializer.fromJson<int>(json['sort']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'assetType': serializer.toJson<String>(assetType),
      'balanceCents': serializer.toJson<int>(balanceCents),
      'creditCents': serializer.toJson<int>(creditCents),
      'currency': serializer.toJson<String>(currency),
      'icon': serializer.toJson<String?>(icon),
      'isLiability': serializer.toJson<bool>(isLiability),
      'reckonIn': serializer.toJson<bool>(reckonIn),
      'sort': serializer.toJson<int>(sort),
      'status': serializer.toJson<String>(status),
    };
  }

  Asset copyWith({
    int? id,
    String? code,
    Value<int?> bookId = const Value.absent(),
    String? name,
    String? assetType,
    int? balanceCents,
    int? creditCents,
    String? currency,
    Value<String?> icon = const Value.absent(),
    bool? isLiability,
    bool? reckonIn,
    int? sort,
    String? status,
  }) => Asset(
    id: id ?? this.id,
    code: code ?? this.code,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    assetType: assetType ?? this.assetType,
    balanceCents: balanceCents ?? this.balanceCents,
    creditCents: creditCents ?? this.creditCents,
    currency: currency ?? this.currency,
    icon: icon.present ? icon.value : this.icon,
    isLiability: isLiability ?? this.isLiability,
    reckonIn: reckonIn ?? this.reckonIn,
    sort: sort ?? this.sort,
    status: status ?? this.status,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      balanceCents: data.balanceCents.present
          ? data.balanceCents.value
          : this.balanceCents,
      creditCents: data.creditCents.present
          ? data.creditCents.value
          : this.creditCents,
      currency: data.currency.present ? data.currency.value : this.currency,
      icon: data.icon.present ? data.icon.value : this.icon,
      isLiability: data.isLiability.present
          ? data.isLiability.value
          : this.isLiability,
      reckonIn: data.reckonIn.present ? data.reckonIn.value : this.reckonIn,
      sort: data.sort.present ? data.sort.value : this.sort,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('balanceCents: $balanceCents, ')
          ..write('creditCents: $creditCents, ')
          ..write('currency: $currency, ')
          ..write('icon: $icon, ')
          ..write('isLiability: $isLiability, ')
          ..write('reckonIn: $reckonIn, ')
          ..write('sort: $sort, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    bookId,
    name,
    assetType,
    balanceCents,
    creditCents,
    currency,
    icon,
    isLiability,
    reckonIn,
    sort,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.code == this.code &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.assetType == this.assetType &&
          other.balanceCents == this.balanceCents &&
          other.creditCents == this.creditCents &&
          other.currency == this.currency &&
          other.icon == this.icon &&
          other.isLiability == this.isLiability &&
          other.reckonIn == this.reckonIn &&
          other.sort == this.sort &&
          other.status == this.status);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<int> id;
  final Value<String> code;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<String> assetType;
  final Value<int> balanceCents;
  final Value<int> creditCents;
  final Value<String> currency;
  final Value<String?> icon;
  final Value<bool> isLiability;
  final Value<bool> reckonIn;
  final Value<int> sort;
  final Value<String> status;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.assetType = const Value.absent(),
    this.balanceCents = const Value.absent(),
    this.creditCents = const Value.absent(),
    this.currency = const Value.absent(),
    this.icon = const Value.absent(),
    this.isLiability = const Value.absent(),
    this.reckonIn = const Value.absent(),
    this.sort = const Value.absent(),
    this.status = const Value.absent(),
  });
  AssetsCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    this.bookId = const Value.absent(),
    required String name,
    this.assetType = const Value.absent(),
    this.balanceCents = const Value.absent(),
    this.creditCents = const Value.absent(),
    this.currency = const Value.absent(),
    this.icon = const Value.absent(),
    this.isLiability = const Value.absent(),
    this.reckonIn = const Value.absent(),
    this.sort = const Value.absent(),
    this.status = const Value.absent(),
  }) : code = Value(code),
       name = Value(name);
  static Insertable<Asset> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? assetType,
    Expression<int>? balanceCents,
    Expression<int>? creditCents,
    Expression<String>? currency,
    Expression<String>? icon,
    Expression<bool>? isLiability,
    Expression<bool>? reckonIn,
    Expression<int>? sort,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (assetType != null) 'asset_type': assetType,
      if (balanceCents != null) 'balance_cents': balanceCents,
      if (creditCents != null) 'credit_cents': creditCents,
      if (currency != null) 'currency': currency,
      if (icon != null) 'icon': icon,
      if (isLiability != null) 'is_liability': isLiability,
      if (reckonIn != null) 'reckon_in': reckonIn,
      if (sort != null) 'sort': sort,
      if (status != null) 'status': status,
    });
  }

  AssetsCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<int?>? bookId,
    Value<String>? name,
    Value<String>? assetType,
    Value<int>? balanceCents,
    Value<int>? creditCents,
    Value<String>? currency,
    Value<String?>? icon,
    Value<bool>? isLiability,
    Value<bool>? reckonIn,
    Value<int>? sort,
    Value<String>? status,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      assetType: assetType ?? this.assetType,
      balanceCents: balanceCents ?? this.balanceCents,
      creditCents: creditCents ?? this.creditCents,
      currency: currency ?? this.currency,
      icon: icon ?? this.icon,
      isLiability: isLiability ?? this.isLiability,
      reckonIn: reckonIn ?? this.reckonIn,
      sort: sort ?? this.sort,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (balanceCents.present) {
      map['balance_cents'] = Variable<int>(balanceCents.value);
    }
    if (creditCents.present) {
      map['credit_cents'] = Variable<int>(creditCents.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isLiability.present) {
      map['is_liability'] = Variable<bool>(isLiability.value);
    }
    if (reckonIn.present) {
      map['reckon_in'] = Variable<bool>(reckonIn.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('balanceCents: $balanceCents, ')
          ..write('creditCents: $creditCents, ')
          ..write('currency: $currency, ')
          ..write('icon: $icon, ')
          ..write('isLiability: $isLiability, ')
          ..write('reckonIn: $reckonIn, ')
          ..write('sort: $sort, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _budgetTimeMeta = const VerificationMeta(
    'budgetTime',
  );
  @override
  late final GeneratedColumn<String> budgetTime = GeneratedColumn<String>(
    'budget_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    categoryId,
    amountCents,
    budgetTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('budget_time')) {
      context.handle(
        _budgetTimeMeta,
        budgetTime.isAcceptableOrUnknown(data['budget_time']!, _budgetTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_budgetTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      budgetTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}budget_time'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final int id;
  final int? bookId;
  final int? categoryId;
  final int amountCents;
  final String budgetTime;
  const Budget({
    required this.id,
    this.bookId,
    this.categoryId,
    required this.amountCents,
    required this.budgetTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['amount_cents'] = Variable<int>(amountCents);
    map['budget_time'] = Variable<String>(budgetTime);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      amountCents: Value(amountCents),
      budgetTime: Value(budgetTime),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      budgetTime: serializer.fromJson<String>(json['budgetTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'categoryId': serializer.toJson<int?>(categoryId),
      'amountCents': serializer.toJson<int>(amountCents),
      'budgetTime': serializer.toJson<String>(budgetTime),
    };
  }

  Budget copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    int? amountCents,
    String? budgetTime,
  }) => Budget(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    amountCents: amountCents ?? this.amountCents,
    budgetTime: budgetTime ?? this.budgetTime,
  );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      budgetTime: data.budgetTime.present
          ? data.budgetTime.value
          : this.budgetTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountCents: $amountCents, ')
          ..write('budgetTime: $budgetTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, categoryId, amountCents, budgetTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.categoryId == this.categoryId &&
          other.amountCents == this.amountCents &&
          other.budgetTime == this.budgetTime);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<int?> categoryId;
  final Value<int> amountCents;
  final Value<String> budgetTime;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.budgetTime = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.categoryId = const Value.absent(),
    required int amountCents,
    required String budgetTime,
  }) : amountCents = Value(amountCents),
       budgetTime = Value(budgetTime);
  static Insertable<Budget> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? categoryId,
    Expression<int>? amountCents,
    Expression<String>? budgetTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (categoryId != null) 'category_id': categoryId,
      if (amountCents != null) 'amount_cents': amountCents,
      if (budgetTime != null) 'budget_time': budgetTime,
    });
  }

  BudgetsCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<int?>? categoryId,
    Value<int>? amountCents,
    Value<String>? budgetTime,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      categoryId: categoryId ?? this.categoryId,
      amountCents: amountCents ?? this.amountCents,
      budgetTime: budgetTime ?? this.budgetTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (budgetTime.present) {
      map['budget_time'] = Variable<String>(budgetTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountCents: $amountCents, ')
          ..write('budgetTime: $budgetTime')
          ..write(')'))
        .toString();
  }
}

class $BillTagsTable extends BillTags with TableInfo<$BillTagsTable, BillTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillTagsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, bookId, name, color];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillTag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
    );
  }

  @override
  $BillTagsTable createAlias(String alias) {
    return $BillTagsTable(attachedDatabase, alias);
  }
}

class BillTag extends DataClass implements Insertable<BillTag> {
  final int id;
  final int? bookId;
  final String name;
  final String? color;
  const BillTag({
    required this.id,
    this.bookId,
    required this.name,
    this.color,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    return map;
  }

  BillTagsCompanion toCompanion(bool nullToAbsent) {
    return BillTagsCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
    );
  }

  factory BillTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillTag(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
    };
  }

  BillTag copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? name,
    Value<String?> color = const Value.absent(),
  }) => BillTag(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    color: color.present ? color.value : this.color,
  );
  BillTag copyWithCompanion(BillTagsCompanion data) {
    return BillTag(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillTag(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bookId, name, color);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillTag &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.color == this.color);
}

class BillTagsCompanion extends UpdateCompanion<BillTag> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<String?> color;
  const BillTagsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
  });
  BillTagsCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
  }) : name = Value(name);
  static Insertable<BillTag> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? color,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
    });
  }

  BillTagsCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? name,
    Value<String?>? color,
  }) {
    return BillTagsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillTagsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }
}

class $SyncSnapshotsTable extends SyncSnapshots
    with TableInfo<$SyncSnapshotsTable, SyncSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncSnapshotsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    version,
    createdAt,
    filePath,
    hash,
    device,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      ),
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      ),
    );
  }

  @override
  $SyncSnapshotsTable createAlias(String alias) {
    return $SyncSnapshotsTable(attachedDatabase, alias);
  }
}

class SyncSnapshot extends DataClass implements Insertable<SyncSnapshot> {
  final int id;
  final String? version;
  final String? createdAt;
  final String? filePath;
  final String? hash;
  final String? device;
  const SyncSnapshot({
    required this.id,
    this.version,
    this.createdAt,
    this.filePath,
    this.hash,
    this.device,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<String>(version);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || hash != null) {
      map['hash'] = Variable<String>(hash);
    }
    if (!nullToAbsent || device != null) {
      map['device'] = Variable<String>(device);
    }
    return map;
  }

  SyncSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return SyncSnapshotsCompanion(
      id: Value(id),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      hash: hash == null && nullToAbsent ? const Value.absent() : Value(hash),
      device: device == null && nullToAbsent
          ? const Value.absent()
          : Value(device),
    );
  }

  factory SyncSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncSnapshot(
      id: serializer.fromJson<int>(json['id']),
      version: serializer.fromJson<String?>(json['version']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      hash: serializer.fromJson<String?>(json['hash']),
      device: serializer.fromJson<String?>(json['device']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'version': serializer.toJson<String?>(version),
      'createdAt': serializer.toJson<String?>(createdAt),
      'filePath': serializer.toJson<String?>(filePath),
      'hash': serializer.toJson<String?>(hash),
      'device': serializer.toJson<String?>(device),
    };
  }

  SyncSnapshot copyWith({
    int? id,
    Value<String?> version = const Value.absent(),
    Value<String?> createdAt = const Value.absent(),
    Value<String?> filePath = const Value.absent(),
    Value<String?> hash = const Value.absent(),
    Value<String?> device = const Value.absent(),
  }) => SyncSnapshot(
    id: id ?? this.id,
    version: version.present ? version.value : this.version,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    filePath: filePath.present ? filePath.value : this.filePath,
    hash: hash.present ? hash.value : this.hash,
    device: device.present ? device.value : this.device,
  );
  SyncSnapshot copyWithCompanion(SyncSnapshotsCompanion data) {
    return SyncSnapshot(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      hash: data.hash.present ? data.hash.value : this.hash,
      device: data.device.present ? data.device.value : this.device,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncSnapshot(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('filePath: $filePath, ')
          ..write('hash: $hash, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, version, createdAt, filePath, hash, device);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncSnapshot &&
          other.id == this.id &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.filePath == this.filePath &&
          other.hash == this.hash &&
          other.device == this.device);
}

class SyncSnapshotsCompanion extends UpdateCompanion<SyncSnapshot> {
  final Value<int> id;
  final Value<String?> version;
  final Value<String?> createdAt;
  final Value<String?> filePath;
  final Value<String?> hash;
  final Value<String?> device;
  const SyncSnapshotsCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.filePath = const Value.absent(),
    this.hash = const Value.absent(),
    this.device = const Value.absent(),
  });
  SyncSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.filePath = const Value.absent(),
    this.hash = const Value.absent(),
    this.device = const Value.absent(),
  });
  static Insertable<SyncSnapshot> custom({
    Expression<int>? id,
    Expression<String>? version,
    Expression<String>? createdAt,
    Expression<String>? filePath,
    Expression<String>? hash,
    Expression<String>? device,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (filePath != null) 'file_path': filePath,
      if (hash != null) 'hash': hash,
      if (device != null) 'device': device,
    });
  }

  SyncSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<String?>? version,
    Value<String?>? createdAt,
    Value<String?>? filePath,
    Value<String?>? hash,
    Value<String?>? device,
  }) {
    return SyncSnapshotsCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      filePath: filePath ?? this.filePath,
      hash: hash ?? this.hash,
      device: device ?? this.device,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('filePath: $filePath, ')
          ..write('hash: $hash, ')
          ..write('device: $device')
          ..write(')'))
        .toString();
  }
}

class $SavingPlansTable extends SavingPlans
    with TableInfo<$SavingPlansTable, SavingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingPlansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetCentsMeta = const VerificationMeta(
    'targetCents',
  );
  @override
  late final GeneratedColumn<int> targetCents = GeneratedColumn<int>(
    'target_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<String> deadline = GeneratedColumn<String>(
    'deadline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ACTIVE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    name,
    targetCents,
    startDate,
    deadline,
    status,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saving_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_cents')) {
      context.handle(
        _targetCentsMeta,
        targetCents.isAcceptableOrUnknown(
          data['target_cents']!,
          _targetCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetCentsMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    } else if (isInserting) {
      context.missing(_deadlineMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_cents'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deadline'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $SavingPlansTable createAlias(String alias) {
    return $SavingPlansTable(attachedDatabase, alias);
  }
}

class SavingPlan extends DataClass implements Insertable<SavingPlan> {
  final int id;
  final int? bookId;
  final String name;
  final int targetCents;
  final String startDate;
  final String deadline;
  final String status;
  final String? createdAt;
  final String? updatedAt;
  const SavingPlan({
    required this.id,
    this.bookId,
    required this.name,
    required this.targetCents,
    required this.startDate,
    required this.deadline,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    map['target_cents'] = Variable<int>(targetCents);
    map['start_date'] = Variable<String>(startDate);
    map['deadline'] = Variable<String>(deadline);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(updatedAt);
    }
    return map;
  }

  SavingPlansCompanion toCompanion(bool nullToAbsent) {
    return SavingPlansCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      targetCents: Value(targetCents),
      startDate: Value(startDate),
      deadline: Value(deadline),
      status: Value(status),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory SavingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingPlan(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      targetCents: serializer.fromJson<int>(json['targetCents']),
      startDate: serializer.fromJson<String>(json['startDate']),
      deadline: serializer.fromJson<String>(json['deadline']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'targetCents': serializer.toJson<int>(targetCents),
      'startDate': serializer.toJson<String>(startDate),
      'deadline': serializer.toJson<String>(deadline),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<String?>(createdAt),
      'updatedAt': serializer.toJson<String?>(updatedAt),
    };
  }

  SavingPlan copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? name,
    int? targetCents,
    String? startDate,
    String? deadline,
    String? status,
    Value<String?> createdAt = const Value.absent(),
    Value<String?> updatedAt = const Value.absent(),
  }) => SavingPlan(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    targetCents: targetCents ?? this.targetCents,
    startDate: startDate ?? this.startDate,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  SavingPlan copyWithCompanion(SavingPlansCompanion data) {
    return SavingPlan(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      targetCents: data.targetCents.present
          ? data.targetCents.value
          : this.targetCents,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingPlan(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('targetCents: $targetCents, ')
          ..write('startDate: $startDate, ')
          ..write('deadline: $deadline, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    name,
    targetCents,
    startDate,
    deadline,
    status,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingPlan &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.targetCents == this.targetCents &&
          other.startDate == this.startDate &&
          other.deadline == this.deadline &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavingPlansCompanion extends UpdateCompanion<SavingPlan> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<int> targetCents;
  final Value<String> startDate;
  final Value<String> deadline;
  final Value<String> status;
  final Value<String?> createdAt;
  final Value<String?> updatedAt;
  const SavingPlansCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.targetCents = const Value.absent(),
    this.startDate = const Value.absent(),
    this.deadline = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavingPlansCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String name,
    required int targetCents,
    required String startDate,
    required String deadline,
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       targetCents = Value(targetCents),
       startDate = Value(startDate),
       deadline = Value(deadline);
  static Insertable<SavingPlan> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<int>? targetCents,
    Expression<String>? startDate,
    Expression<String>? deadline,
    Expression<String>? status,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (targetCents != null) 'target_cents': targetCents,
      if (startDate != null) 'start_date': startDate,
      if (deadline != null) 'deadline': deadline,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavingPlansCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? name,
    Value<int>? targetCents,
    Value<String>? startDate,
    Value<String>? deadline,
    Value<String>? status,
    Value<String?>? createdAt,
    Value<String?>? updatedAt,
  }) {
    return SavingPlansCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      targetCents: targetCents ?? this.targetCents,
      startDate: startDate ?? this.startDate,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetCents.present) {
      map['target_cents'] = Variable<int>(targetCents.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<String>(deadline.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingPlansCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('targetCents: $targetCents, ')
          ..write('startDate: $startDate, ')
          ..write('deadline: $deadline, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SavingDepositsTable extends SavingDeposits
    with TableInfo<$SavingDepositsTable, SavingDeposit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingDepositsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centsMeta = const VerificationMeta('cents');
  @override
  late final GeneratedColumn<int> cents = GeneratedColumn<int>(
    'cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depositDateMeta = const VerificationMeta(
    'depositDate',
  );
  @override
  late final GeneratedColumn<String> depositDate = GeneratedColumn<String>(
    'deposit_date',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    cents,
    depositDate,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saving_deposits';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingDeposit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('cents')) {
      context.handle(
        _centsMeta,
        cents.isAcceptableOrUnknown(data['cents']!, _centsMeta),
      );
    } else if (isInserting) {
      context.missing(_centsMeta);
    }
    if (data.containsKey('deposit_date')) {
      context.handle(
        _depositDateMeta,
        depositDate.isAcceptableOrUnknown(
          data['deposit_date']!,
          _depositDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_depositDateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
  SavingDeposit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingDeposit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      )!,
      cents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cents'],
      )!,
      depositDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deposit_date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $SavingDepositsTable createAlias(String alias) {
    return $SavingDepositsTable(attachedDatabase, alias);
  }
}

class SavingDeposit extends DataClass implements Insertable<SavingDeposit> {
  final int id;
  final int planId;
  final int cents;
  final String depositDate;
  final String? note;
  final String? createdAt;
  const SavingDeposit({
    required this.id,
    required this.planId,
    required this.cents,
    required this.depositDate,
    this.note,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_id'] = Variable<int>(planId);
    map['cents'] = Variable<int>(cents);
    map['deposit_date'] = Variable<String>(depositDate);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    return map;
  }

  SavingDepositsCompanion toCompanion(bool nullToAbsent) {
    return SavingDepositsCompanion(
      id: Value(id),
      planId: Value(planId),
      cents: Value(cents),
      depositDate: Value(depositDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory SavingDeposit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingDeposit(
      id: serializer.fromJson<int>(json['id']),
      planId: serializer.fromJson<int>(json['planId']),
      cents: serializer.fromJson<int>(json['cents']),
      depositDate: serializer.fromJson<String>(json['depositDate']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planId': serializer.toJson<int>(planId),
      'cents': serializer.toJson<int>(cents),
      'depositDate': serializer.toJson<String>(depositDate),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<String?>(createdAt),
    };
  }

  SavingDeposit copyWith({
    int? id,
    int? planId,
    int? cents,
    String? depositDate,
    Value<String?> note = const Value.absent(),
    Value<String?> createdAt = const Value.absent(),
  }) => SavingDeposit(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    cents: cents ?? this.cents,
    depositDate: depositDate ?? this.depositDate,
    note: note.present ? note.value : this.note,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  SavingDeposit copyWithCompanion(SavingDepositsCompanion data) {
    return SavingDeposit(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      cents: data.cents.present ? data.cents.value : this.cents,
      depositDate: data.depositDate.present
          ? data.depositDate.value
          : this.depositDate,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingDeposit(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('cents: $cents, ')
          ..write('depositDate: $depositDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, planId, cents, depositDate, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingDeposit &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.cents == this.cents &&
          other.depositDate == this.depositDate &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class SavingDepositsCompanion extends UpdateCompanion<SavingDeposit> {
  final Value<int> id;
  final Value<int> planId;
  final Value<int> cents;
  final Value<String> depositDate;
  final Value<String?> note;
  final Value<String?> createdAt;
  const SavingDepositsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.cents = const Value.absent(),
    this.depositDate = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SavingDepositsCompanion.insert({
    this.id = const Value.absent(),
    required int planId,
    required int cents,
    required String depositDate,
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : planId = Value(planId),
       cents = Value(cents),
       depositDate = Value(depositDate);
  static Insertable<SavingDeposit> custom({
    Expression<int>? id,
    Expression<int>? planId,
    Expression<int>? cents,
    Expression<String>? depositDate,
    Expression<String>? note,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (cents != null) 'cents': cents,
      if (depositDate != null) 'deposit_date': depositDate,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SavingDepositsCompanion copyWith({
    Value<int>? id,
    Value<int>? planId,
    Value<int>? cents,
    Value<String>? depositDate,
    Value<String?>? note,
    Value<String?>? createdAt,
  }) {
    return SavingDepositsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      cents: cents ?? this.cents,
      depositDate: depositDate ?? this.depositDate,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    if (cents.present) {
      map['cents'] = Variable<int>(cents.value);
    }
    if (depositDate.present) {
      map['deposit_date'] = Variable<String>(depositDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingDepositsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('cents: $cents, ')
          ..write('depositDate: $depositDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PayRulesTable extends PayRules with TableInfo<$PayRulesTable, PayRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayRulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keywordMeta = const VerificationMeta(
    'keyword',
  );
  @override
  late final GeneratedColumn<String> keyword = GeneratedColumn<String>(
    'keyword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('static'),
  );
  static const VerificationMeta _hitCountMeta = const VerificationMeta(
    'hitCount',
  );
  @override
  late final GeneratedColumn<int> hitCount = GeneratedColumn<int>(
    'hit_count',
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
  late final GeneratedColumn<int> enabled = GeneratedColumn<int>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    keyword,
    categoryId,
    source,
    hitCount,
    enabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pay_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('keyword')) {
      context.handle(
        _keywordMeta,
        keyword.isAcceptableOrUnknown(data['keyword']!, _keywordMeta),
      );
    } else if (isInserting) {
      context.missing(_keywordMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('hit_count')) {
      context.handle(
        _hitCountMeta,
        hitCount.isAcceptableOrUnknown(data['hit_count']!, _hitCountMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      keyword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keyword'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      hitCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hit_count'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $PayRulesTable createAlias(String alias) {
    return $PayRulesTable(attachedDatabase, alias);
  }
}

class PayRule extends DataClass implements Insertable<PayRule> {
  final int id;
  final int? bookId;
  final String keyword;
  final int categoryId;
  final String source;
  final int hitCount;
  final int enabled;
  final String? createdAt;
  final String? updatedAt;
  const PayRule({
    required this.id,
    this.bookId,
    required this.keyword,
    required this.categoryId,
    required this.source,
    required this.hitCount,
    required this.enabled,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['keyword'] = Variable<String>(keyword);
    map['category_id'] = Variable<int>(categoryId);
    map['source'] = Variable<String>(source);
    map['hit_count'] = Variable<int>(hitCount);
    map['enabled'] = Variable<int>(enabled);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(updatedAt);
    }
    return map;
  }

  PayRulesCompanion toCompanion(bool nullToAbsent) {
    return PayRulesCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      keyword: Value(keyword),
      categoryId: Value(categoryId),
      source: Value(source),
      hitCount: Value(hitCount),
      enabled: Value(enabled),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory PayRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayRule(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      keyword: serializer.fromJson<String>(json['keyword']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      source: serializer.fromJson<String>(json['source']),
      hitCount: serializer.fromJson<int>(json['hitCount']),
      enabled: serializer.fromJson<int>(json['enabled']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'keyword': serializer.toJson<String>(keyword),
      'categoryId': serializer.toJson<int>(categoryId),
      'source': serializer.toJson<String>(source),
      'hitCount': serializer.toJson<int>(hitCount),
      'enabled': serializer.toJson<int>(enabled),
      'createdAt': serializer.toJson<String?>(createdAt),
      'updatedAt': serializer.toJson<String?>(updatedAt),
    };
  }

  PayRule copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? keyword,
    int? categoryId,
    String? source,
    int? hitCount,
    int? enabled,
    Value<String?> createdAt = const Value.absent(),
    Value<String?> updatedAt = const Value.absent(),
  }) => PayRule(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    keyword: keyword ?? this.keyword,
    categoryId: categoryId ?? this.categoryId,
    source: source ?? this.source,
    hitCount: hitCount ?? this.hitCount,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  PayRule copyWithCompanion(PayRulesCompanion data) {
    return PayRule(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      keyword: data.keyword.present ? data.keyword.value : this.keyword,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      source: data.source.present ? data.source.value : this.source,
      hitCount: data.hitCount.present ? data.hitCount.value : this.hitCount,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayRule(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('keyword: $keyword, ')
          ..write('categoryId: $categoryId, ')
          ..write('source: $source, ')
          ..write('hitCount: $hitCount, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    keyword,
    categoryId,
    source,
    hitCount,
    enabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayRule &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.keyword == this.keyword &&
          other.categoryId == this.categoryId &&
          other.source == this.source &&
          other.hitCount == this.hitCount &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PayRulesCompanion extends UpdateCompanion<PayRule> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> keyword;
  final Value<int> categoryId;
  final Value<String> source;
  final Value<int> hitCount;
  final Value<int> enabled;
  final Value<String?> createdAt;
  final Value<String?> updatedAt;
  const PayRulesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.keyword = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.source = const Value.absent(),
    this.hitCount = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PayRulesCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String keyword,
    required int categoryId,
    this.source = const Value.absent(),
    this.hitCount = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : keyword = Value(keyword),
       categoryId = Value(categoryId);
  static Insertable<PayRule> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? keyword,
    Expression<int>? categoryId,
    Expression<String>? source,
    Expression<int>? hitCount,
    Expression<int>? enabled,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (keyword != null) 'keyword': keyword,
      if (categoryId != null) 'category_id': categoryId,
      if (source != null) 'source': source,
      if (hitCount != null) 'hit_count': hitCount,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PayRulesCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? keyword,
    Value<int>? categoryId,
    Value<String>? source,
    Value<int>? hitCount,
    Value<int>? enabled,
    Value<String?>? createdAt,
    Value<String?>? updatedAt,
  }) {
    return PayRulesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      keyword: keyword ?? this.keyword,
      categoryId: categoryId ?? this.categoryId,
      source: source ?? this.source,
      hitCount: hitCount ?? this.hitCount,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (keyword.present) {
      map['keyword'] = Variable<String>(keyword.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (hitCount.present) {
      map['hit_count'] = Variable<int>(hitCount.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<int>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayRulesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('keyword: $keyword, ')
          ..write('categoryId: $categoryId, ')
          ..write('source: $source, ')
          ..write('hitCount: $hitCount, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BillTemplatesTable extends BillTemplates
    with TableInfo<$BillTemplatesTable, BillTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remarkMeta = const VerificationMeta('remark');
  @override
  late final GeneratedColumn<String> remark = GeneratedColumn<String>(
    'remark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<int> active = GeneratedColumn<int>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastGeneratedMeta = const VerificationMeta(
    'lastGenerated',
  );
  @override
  late final GeneratedColumn<String> lastGenerated = GeneratedColumn<String>(
    'last_generated',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    name,
    flow,
    categoryId,
    assetId,
    amountCents,
    remark,
    frequency,
    dayOfMonth,
    active,
    lastGenerated,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    } else if (isInserting) {
      context.missing(_flowMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('remark')) {
      context.handle(
        _remarkMeta,
        remark.isAcceptableOrUnknown(data['remark']!, _remarkMeta),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('last_generated')) {
      context.handle(
        _lastGeneratedMeta,
        lastGenerated.isAcceptableOrUnknown(
          data['last_generated']!,
          _lastGeneratedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BillTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      remark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark'],
      ),
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active'],
      )!,
      lastGenerated: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_generated'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $BillTemplatesTable createAlias(String alias) {
    return $BillTemplatesTable(attachedDatabase, alias);
  }
}

class BillTemplate extends DataClass implements Insertable<BillTemplate> {
  final int id;
  final int? bookId;
  final String name;
  final String flow;
  final int? categoryId;
  final int? assetId;
  final int amountCents;
  final String? remark;
  final String frequency;
  final int? dayOfMonth;
  final int active;
  final String? lastGenerated;
  final String? createdAt;
  final String? updatedAt;
  const BillTemplate({
    required this.id,
    this.bookId,
    required this.name,
    required this.flow,
    this.categoryId,
    this.assetId,
    required this.amountCents,
    this.remark,
    required this.frequency,
    this.dayOfMonth,
    required this.active,
    this.lastGenerated,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    map['flow'] = Variable<String>(flow);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    map['amount_cents'] = Variable<int>(amountCents);
    if (!nullToAbsent || remark != null) {
      map['remark'] = Variable<String>(remark);
    }
    map['frequency'] = Variable<String>(frequency);
    if (!nullToAbsent || dayOfMonth != null) {
      map['day_of_month'] = Variable<int>(dayOfMonth);
    }
    map['active'] = Variable<int>(active);
    if (!nullToAbsent || lastGenerated != null) {
      map['last_generated'] = Variable<String>(lastGenerated);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(updatedAt);
    }
    return map;
  }

  BillTemplatesCompanion toCompanion(bool nullToAbsent) {
    return BillTemplatesCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      flow: Value(flow),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      amountCents: Value(amountCents),
      remark: remark == null && nullToAbsent
          ? const Value.absent()
          : Value(remark),
      frequency: Value(frequency),
      dayOfMonth: dayOfMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(dayOfMonth),
      active: Value(active),
      lastGenerated: lastGenerated == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGenerated),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory BillTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillTemplate(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      flow: serializer.fromJson<String>(json['flow']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      remark: serializer.fromJson<String?>(json['remark']),
      frequency: serializer.fromJson<String>(json['frequency']),
      dayOfMonth: serializer.fromJson<int?>(json['dayOfMonth']),
      active: serializer.fromJson<int>(json['active']),
      lastGenerated: serializer.fromJson<String?>(json['lastGenerated']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'flow': serializer.toJson<String>(flow),
      'categoryId': serializer.toJson<int?>(categoryId),
      'assetId': serializer.toJson<int?>(assetId),
      'amountCents': serializer.toJson<int>(amountCents),
      'remark': serializer.toJson<String?>(remark),
      'frequency': serializer.toJson<String>(frequency),
      'dayOfMonth': serializer.toJson<int?>(dayOfMonth),
      'active': serializer.toJson<int>(active),
      'lastGenerated': serializer.toJson<String?>(lastGenerated),
      'createdAt': serializer.toJson<String?>(createdAt),
      'updatedAt': serializer.toJson<String?>(updatedAt),
    };
  }

  BillTemplate copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? name,
    String? flow,
    Value<int?> categoryId = const Value.absent(),
    Value<int?> assetId = const Value.absent(),
    int? amountCents,
    Value<String?> remark = const Value.absent(),
    String? frequency,
    Value<int?> dayOfMonth = const Value.absent(),
    int? active,
    Value<String?> lastGenerated = const Value.absent(),
    Value<String?> createdAt = const Value.absent(),
    Value<String?> updatedAt = const Value.absent(),
  }) => BillTemplate(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    flow: flow ?? this.flow,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    assetId: assetId.present ? assetId.value : this.assetId,
    amountCents: amountCents ?? this.amountCents,
    remark: remark.present ? remark.value : this.remark,
    frequency: frequency ?? this.frequency,
    dayOfMonth: dayOfMonth.present ? dayOfMonth.value : this.dayOfMonth,
    active: active ?? this.active,
    lastGenerated: lastGenerated.present
        ? lastGenerated.value
        : this.lastGenerated,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  BillTemplate copyWithCompanion(BillTemplatesCompanion data) {
    return BillTemplate(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      flow: data.flow.present ? data.flow.value : this.flow,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      remark: data.remark.present ? data.remark.value : this.remark,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      active: data.active.present ? data.active.value : this.active,
      lastGenerated: data.lastGenerated.present
          ? data.lastGenerated.value
          : this.lastGenerated,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillTemplate(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('flow: $flow, ')
          ..write('categoryId: $categoryId, ')
          ..write('assetId: $assetId, ')
          ..write('amountCents: $amountCents, ')
          ..write('remark: $remark, ')
          ..write('frequency: $frequency, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('active: $active, ')
          ..write('lastGenerated: $lastGenerated, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    name,
    flow,
    categoryId,
    assetId,
    amountCents,
    remark,
    frequency,
    dayOfMonth,
    active,
    lastGenerated,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillTemplate &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.flow == this.flow &&
          other.categoryId == this.categoryId &&
          other.assetId == this.assetId &&
          other.amountCents == this.amountCents &&
          other.remark == this.remark &&
          other.frequency == this.frequency &&
          other.dayOfMonth == this.dayOfMonth &&
          other.active == this.active &&
          other.lastGenerated == this.lastGenerated &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BillTemplatesCompanion extends UpdateCompanion<BillTemplate> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<String> flow;
  final Value<int?> categoryId;
  final Value<int?> assetId;
  final Value<int> amountCents;
  final Value<String?> remark;
  final Value<String> frequency;
  final Value<int?> dayOfMonth;
  final Value<int> active;
  final Value<String?> lastGenerated;
  final Value<String?> createdAt;
  final Value<String?> updatedAt;
  const BillTemplatesCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.flow = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.remark = const Value.absent(),
    this.frequency = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.active = const Value.absent(),
    this.lastGenerated = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BillTemplatesCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String name,
    required String flow,
    this.categoryId = const Value.absent(),
    this.assetId = const Value.absent(),
    required int amountCents,
    this.remark = const Value.absent(),
    this.frequency = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.active = const Value.absent(),
    this.lastGenerated = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       flow = Value(flow),
       amountCents = Value(amountCents);
  static Insertable<BillTemplate> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? flow,
    Expression<int>? categoryId,
    Expression<int>? assetId,
    Expression<int>? amountCents,
    Expression<String>? remark,
    Expression<String>? frequency,
    Expression<int>? dayOfMonth,
    Expression<int>? active,
    Expression<String>? lastGenerated,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (flow != null) 'flow': flow,
      if (categoryId != null) 'category_id': categoryId,
      if (assetId != null) 'asset_id': assetId,
      if (amountCents != null) 'amount_cents': amountCents,
      if (remark != null) 'remark': remark,
      if (frequency != null) 'frequency': frequency,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (active != null) 'active': active,
      if (lastGenerated != null) 'last_generated': lastGenerated,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BillTemplatesCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? name,
    Value<String>? flow,
    Value<int?>? categoryId,
    Value<int?>? assetId,
    Value<int>? amountCents,
    Value<String?>? remark,
    Value<String>? frequency,
    Value<int?>? dayOfMonth,
    Value<int>? active,
    Value<String?>? lastGenerated,
    Value<String?>? createdAt,
    Value<String?>? updatedAt,
  }) {
    return BillTemplatesCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      flow: flow ?? this.flow,
      categoryId: categoryId ?? this.categoryId,
      assetId: assetId ?? this.assetId,
      amountCents: amountCents ?? this.amountCents,
      remark: remark ?? this.remark,
      frequency: frequency ?? this.frequency,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      active: active ?? this.active,
      lastGenerated: lastGenerated ?? this.lastGenerated,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (remark.present) {
      map['remark'] = Variable<String>(remark.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (active.present) {
      map['active'] = Variable<int>(active.value);
    }
    if (lastGenerated.present) {
      map['last_generated'] = Variable<String>(lastGenerated.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('flow: $flow, ')
          ..write('categoryId: $categoryId, ')
          ..write('assetId: $assetId, ')
          ..write('amountCents: $amountCents, ')
          ..write('remark: $remark, ')
          ..write('frequency: $frequency, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('active: $active, ')
          ..write('lastGenerated: $lastGenerated, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $HoldingsTable extends Holdings with TableInfo<$HoldingsTable, Holding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HoldingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('fund'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgCostCentsMeta = const VerificationMeta(
    'avgCostCents',
  );
  @override
  late final GeneratedColumn<int> avgCostCents = GeneratedColumn<int>(
    'avg_cost_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPriceCentsMeta = const VerificationMeta(
    'currentPriceCents',
  );
  @override
  late final GeneratedColumn<int> currentPriceCents = GeneratedColumn<int>(
    'current_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    name,
    code,
    kind,
    quantity,
    avgCostCents,
    currentPriceCents,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'holdings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Holding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('avg_cost_cents')) {
      context.handle(
        _avgCostCentsMeta,
        avgCostCents.isAcceptableOrUnknown(
          data['avg_cost_cents']!,
          _avgCostCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avgCostCentsMeta);
    }
    if (data.containsKey('current_price_cents')) {
      context.handle(
        _currentPriceCentsMeta,
        currentPriceCents.isAcceptableOrUnknown(
          data['current_price_cents']!,
          _currentPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Holding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Holding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      avgCostCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avg_cost_cents'],
      )!,
      currentPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_price_cents'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $HoldingsTable createAlias(String alias) {
    return $HoldingsTable(attachedDatabase, alias);
  }
}

class Holding extends DataClass implements Insertable<Holding> {
  final int id;
  final int? bookId;
  final String name;
  final String? code;
  final String kind;
  final double quantity;
  final int avgCostCents;
  final int? currentPriceCents;
  final String? note;
  final String? createdAt;
  final String? updatedAt;
  const Holding({
    required this.id,
    this.bookId,
    required this.name,
    this.code,
    required this.kind,
    required this.quantity,
    required this.avgCostCents,
    this.currentPriceCents,
    this.note,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['kind'] = Variable<String>(kind);
    map['quantity'] = Variable<double>(quantity);
    map['avg_cost_cents'] = Variable<int>(avgCostCents);
    if (!nullToAbsent || currentPriceCents != null) {
      map['current_price_cents'] = Variable<int>(currentPriceCents);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<String>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(updatedAt);
    }
    return map;
  }

  HoldingsCompanion toCompanion(bool nullToAbsent) {
    return HoldingsCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      name: Value(name),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      kind: Value(kind),
      quantity: Value(quantity),
      avgCostCents: Value(avgCostCents),
      currentPriceCents: currentPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPriceCents),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory Holding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Holding(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
      code: serializer.fromJson<String?>(json['code']),
      kind: serializer.fromJson<String>(json['kind']),
      quantity: serializer.fromJson<double>(json['quantity']),
      avgCostCents: serializer.fromJson<int>(json['avgCostCents']),
      currentPriceCents: serializer.fromJson<int?>(json['currentPriceCents']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<String?>(json['createdAt']),
      updatedAt: serializer.fromJson<String?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'name': serializer.toJson<String>(name),
      'code': serializer.toJson<String?>(code),
      'kind': serializer.toJson<String>(kind),
      'quantity': serializer.toJson<double>(quantity),
      'avgCostCents': serializer.toJson<int>(avgCostCents),
      'currentPriceCents': serializer.toJson<int?>(currentPriceCents),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<String?>(createdAt),
      'updatedAt': serializer.toJson<String?>(updatedAt),
    };
  }

  Holding copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? name,
    Value<String?> code = const Value.absent(),
    String? kind,
    double? quantity,
    int? avgCostCents,
    Value<int?> currentPriceCents = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> createdAt = const Value.absent(),
    Value<String?> updatedAt = const Value.absent(),
  }) => Holding(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    name: name ?? this.name,
    code: code.present ? code.value : this.code,
    kind: kind ?? this.kind,
    quantity: quantity ?? this.quantity,
    avgCostCents: avgCostCents ?? this.avgCostCents,
    currentPriceCents: currentPriceCents.present
        ? currentPriceCents.value
        : this.currentPriceCents,
    note: note.present ? note.value : this.note,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Holding copyWithCompanion(HoldingsCompanion data) {
    return Holding(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
      code: data.code.present ? data.code.value : this.code,
      kind: data.kind.present ? data.kind.value : this.kind,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      avgCostCents: data.avgCostCents.present
          ? data.avgCostCents.value
          : this.avgCostCents,
      currentPriceCents: data.currentPriceCents.present
          ? data.currentPriceCents.value
          : this.currentPriceCents,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Holding(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('avgCostCents: $avgCostCents, ')
          ..write('currentPriceCents: $currentPriceCents, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    name,
    code,
    kind,
    quantity,
    avgCostCents,
    currentPriceCents,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Holding &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.name == this.name &&
          other.code == this.code &&
          other.kind == this.kind &&
          other.quantity == this.quantity &&
          other.avgCostCents == this.avgCostCents &&
          other.currentPriceCents == this.currentPriceCents &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class HoldingsCompanion extends UpdateCompanion<Holding> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> name;
  final Value<String?> code;
  final Value<String> kind;
  final Value<double> quantity;
  final Value<int> avgCostCents;
  final Value<int?> currentPriceCents;
  final Value<String?> note;
  final Value<String?> createdAt;
  final Value<String?> updatedAt;
  const HoldingsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.code = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.avgCostCents = const Value.absent(),
    this.currentPriceCents = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  HoldingsCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String name,
    this.code = const Value.absent(),
    this.kind = const Value.absent(),
    required double quantity,
    required int avgCostCents,
    this.currentPriceCents = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       quantity = Value(quantity),
       avgCostCents = Value(avgCostCents);
  static Insertable<Holding> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<String>? code,
    Expression<String>? kind,
    Expression<double>? quantity,
    Expression<int>? avgCostCents,
    Expression<int>? currentPriceCents,
    Expression<String>? note,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (code != null) 'code': code,
      if (kind != null) 'kind': kind,
      if (quantity != null) 'quantity': quantity,
      if (avgCostCents != null) 'avg_cost_cents': avgCostCents,
      if (currentPriceCents != null) 'current_price_cents': currentPriceCents,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  HoldingsCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? name,
    Value<String?>? code,
    Value<String>? kind,
    Value<double>? quantity,
    Value<int>? avgCostCents,
    Value<int?>? currentPriceCents,
    Value<String?>? note,
    Value<String?>? createdAt,
    Value<String?>? updatedAt,
  }) {
    return HoldingsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      code: code ?? this.code,
      kind: kind ?? this.kind,
      quantity: quantity ?? this.quantity,
      avgCostCents: avgCostCents ?? this.avgCostCents,
      currentPriceCents: currentPriceCents ?? this.currentPriceCents,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (avgCostCents.present) {
      map['avg_cost_cents'] = Variable<int>(avgCostCents.value);
    }
    if (currentPriceCents.present) {
      map['current_price_cents'] = Variable<int>(currentPriceCents.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HoldingsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('avgCostCents: $avgCostCents, ')
          ..write('currentPriceCents: $currentPriceCents, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountBooksTable accountBooks = $AccountBooksTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $BillTagsTable billTags = $BillTagsTable(this);
  late final $SyncSnapshotsTable syncSnapshots = $SyncSnapshotsTable(this);
  late final $SavingPlansTable savingPlans = $SavingPlansTable(this);
  late final $SavingDepositsTable savingDeposits = $SavingDepositsTable(this);
  late final $PayRulesTable payRules = $PayRulesTable(this);
  late final $BillTemplatesTable billTemplates = $BillTemplatesTable(this);
  late final $HoldingsTable holdings = $HoldingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accountBooks,
    categories,
    bills,
    assets,
    budgets,
    billTags,
    syncSnapshots,
    savingPlans,
    savingDeposits,
    payRules,
    billTemplates,
    holdings,
  ];
}

typedef $$AccountBooksTableCreateCompanionBuilder =
    AccountBooksCompanion Function({
      Value<int> id,
      required String code,
      required String name,
      Value<String?> cover,
      Value<int> sort,
      Value<bool> isDefault,
      Value<String> status,
    });
typedef $$AccountBooksTableUpdateCompanionBuilder =
    AccountBooksCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<String> name,
      Value<String?> cover,
      Value<int> sort,
      Value<bool> isDefault,
      Value<String> status,
    });

class $$AccountBooksTableFilterComposer
    extends Composer<_$AppDatabase, $AccountBooksTable> {
  $$AccountBooksTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountBooksTable> {
  $$AccountBooksTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cover => $composableBuilder(
    column: $table.cover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountBooksTable> {
  $$AccountBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get cover =>
      $composableBuilder(column: $table.cover, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$AccountBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountBooksTable,
          AccountBook,
          $$AccountBooksTableFilterComposer,
          $$AccountBooksTableOrderingComposer,
          $$AccountBooksTableAnnotationComposer,
          $$AccountBooksTableCreateCompanionBuilder,
          $$AccountBooksTableUpdateCompanionBuilder,
          (
            AccountBook,
            BaseReferences<_$AppDatabase, $AccountBooksTable, AccountBook>,
          ),
          AccountBook,
          PrefetchHooks Function()
        > {
  $$AccountBooksTableTableManager(_$AppDatabase db, $AccountBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> cover = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => AccountBooksCompanion(
                id: id,
                code: code,
                name: name,
                cover: cover,
                sort: sort,
                isDefault: isDefault,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required String name,
                Value<String?> cover = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => AccountBooksCompanion.insert(
                id: id,
                code: code,
                name: name,
                cover: cover,
                sort: sort,
                isDefault: isDefault,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountBooksTable, AccountBook>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AccountBooksTable,
                    AccountBook
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountBooksTable,
      AccountBook,
      $$AccountBooksTableFilterComposer,
      $$AccountBooksTableOrderingComposer,
      $$AccountBooksTableAnnotationComposer,
      $$AccountBooksTableCreateCompanionBuilder,
      $$AccountBooksTableUpdateCompanionBuilder,
      (
        AccountBook,
        BaseReferences<_$AppDatabase, $AccountBooksTable, AccountBook>,
      ),
      AccountBook,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String code,
  Value<int?> bookId,
  required String name,
  Value<String?> icon,
  Value<String?> iconCode,
  Value<String> moneyFlow,
  Value<int?> parentId,
  Value<int> sort,
  Value<bool> keepAlive,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<int?> bookId,
  Value<String> name,
  Value<String?> icon,
  Value<String?> iconCode,
  Value<String> moneyFlow,
  Value<int?> parentId,
  Value<int> sort,
  Value<bool> keepAlive,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconCode => $composableBuilder(
    column: $table.iconCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneyFlow => $composableBuilder(
    column: $table.moneyFlow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepAlive => $composableBuilder(
    column: $table.keepAlive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconCode => $composableBuilder(
    column: $table.iconCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneyFlow => $composableBuilder(
    column: $table.moneyFlow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepAlive => $composableBuilder(
    column: $table.keepAlive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get iconCode =>
      $composableBuilder(column: $table.iconCode, builder: (column) => column);

  GeneratedColumn<String> get moneyFlow =>
      $composableBuilder(column: $table.moneyFlow, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get keepAlive =>
      $composableBuilder(column: $table.keepAlive, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String?> iconCode = const Value.absent(),
                Value<String> moneyFlow = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> keepAlive = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                code: code,
                bookId: bookId,
                name: name,
                icon: icon,
                iconCode: iconCode,
                moneyFlow: moneyFlow,
                parentId: parentId,
                sort: sort,
                keepAlive: keepAlive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                Value<int?> bookId = const Value.absent(),
                required String name,
                Value<String?> icon = const Value.absent(),
                Value<String?> iconCode = const Value.absent(),
                Value<String> moneyFlow = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> keepAlive = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                code: code,
                bookId: bookId,
                name: name,
                icon: icon,
                iconCode: iconCode,
                moneyFlow: moneyFlow,
                parentId: parentId,
                sort: sort,
                keepAlive: keepAlive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  BaseReferences<_$AppDatabase, $CategoriesTable, Category>(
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

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$BillsTableCreateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  required String code,
  required int bookId,
  Value<int?> categoryId,
  required int moneyCents,
  Value<String> moneyFlow,
  required String billDate,
  Value<String?> remark,
  Value<int?> assetId,
  Value<int?> transferAssetId,
  Value<int?> borrowAssetId,
  Value<String?> tagIds,
  Value<String?> images,
  Value<String> source,
  Value<bool> isIncludeBill,
  Value<bool> isIncludeBudget,
  Value<int> reimbursementStatus,
  Value<bool> deleted,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});
typedef $$BillsTableUpdateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<int> bookId,
  Value<int?> categoryId,
  Value<int> moneyCents,
  Value<String> moneyFlow,
  Value<String> billDate,
  Value<String?> remark,
  Value<int?> assetId,
  Value<int?> transferAssetId,
  Value<int?> borrowAssetId,
  Value<String?> tagIds,
  Value<String?> images,
  Value<String> source,
  Value<bool> isIncludeBill,
  Value<bool> isIncludeBudget,
  Value<int> reimbursementStatus,
  Value<bool> deleted,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moneyCents => $composableBuilder(
    column: $table.moneyCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneyFlow => $composableBuilder(
    column: $table.moneyFlow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transferAssetId => $composableBuilder(
    column: $table.transferAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borrowAssetId => $composableBuilder(
    column: $table.borrowAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagIds => $composableBuilder(
    column: $table.tagIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isIncludeBill => $composableBuilder(
    column: $table.isIncludeBill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isIncludeBudget => $composableBuilder(
    column: $table.isIncludeBudget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reimbursementStatus => $composableBuilder(
    column: $table.reimbursementStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moneyCents => $composableBuilder(
    column: $table.moneyCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneyFlow => $composableBuilder(
    column: $table.moneyFlow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transferAssetId => $composableBuilder(
    column: $table.transferAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borrowAssetId => $composableBuilder(
    column: $table.borrowAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagIds => $composableBuilder(
    column: $table.tagIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isIncludeBill => $composableBuilder(
    column: $table.isIncludeBill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isIncludeBudget => $composableBuilder(
    column: $table.isIncludeBudget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reimbursementStatus => $composableBuilder(
    column: $table.reimbursementStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get moneyCents => $composableBuilder(
    column: $table.moneyCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moneyFlow =>
      $composableBuilder(column: $table.moneyFlow, builder: (column) => column);

  GeneratedColumn<String> get billDate =>
      $composableBuilder(column: $table.billDate, builder: (column) => column);

  GeneratedColumn<String> get remark =>
      $composableBuilder(column: $table.remark, builder: (column) => column);

  GeneratedColumn<int> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<int> get transferAssetId => $composableBuilder(
    column: $table.transferAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get borrowAssetId => $composableBuilder(
    column: $table.borrowAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagIds =>
      $composableBuilder(column: $table.tagIds, builder: (column) => column);

  GeneratedColumn<String> get images =>
      $composableBuilder(column: $table.images, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<bool> get isIncludeBill => $composableBuilder(
    column: $table.isIncludeBill,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isIncludeBudget => $composableBuilder(
    column: $table.isIncludeBudget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reimbursementStatus => $composableBuilder(
    column: $table.reimbursementStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          Bill,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (Bill, BaseReferences<_$AppDatabase, $BillsTable, Bill>),
          Bill,
          PrefetchHooks Function()
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int> bookId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int> moneyCents = const Value.absent(),
                Value<String> moneyFlow = const Value.absent(),
                Value<String> billDate = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<int?> transferAssetId = const Value.absent(),
                Value<int?> borrowAssetId = const Value.absent(),
                Value<String?> tagIds = const Value.absent(),
                Value<String?> images = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isIncludeBill = const Value.absent(),
                Value<bool> isIncludeBudget = const Value.absent(),
                Value<int> reimbursementStatus = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                code: code,
                bookId: bookId,
                categoryId: categoryId,
                moneyCents: moneyCents,
                moneyFlow: moneyFlow,
                billDate: billDate,
                remark: remark,
                assetId: assetId,
                transferAssetId: transferAssetId,
                borrowAssetId: borrowAssetId,
                tagIds: tagIds,
                images: images,
                source: source,
                isIncludeBill: isIncludeBill,
                isIncludeBudget: isIncludeBudget,
                reimbursementStatus: reimbursementStatus,
                deleted: deleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required int bookId,
                Value<int?> categoryId = const Value.absent(),
                required int moneyCents,
                Value<String> moneyFlow = const Value.absent(),
                required String billDate,
                Value<String?> remark = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<int?> transferAssetId = const Value.absent(),
                Value<int?> borrowAssetId = const Value.absent(),
                Value<String?> tagIds = const Value.absent(),
                Value<String?> images = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<bool> isIncludeBill = const Value.absent(),
                Value<bool> isIncludeBudget = const Value.absent(),
                Value<int> reimbursementStatus = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => BillsCompanion.insert(
                id: id,
                code: code,
                bookId: bookId,
                categoryId: categoryId,
                moneyCents: moneyCents,
                moneyFlow: moneyFlow,
                billDate: billDate,
                remark: remark,
                assetId: assetId,
                transferAssetId: transferAssetId,
                borrowAssetId: borrowAssetId,
                tagIds: tagIds,
                images: images,
                source: source,
                isIncludeBill: isIncludeBill,
                isIncludeBudget: isIncludeBudget,
                reimbursementStatus: reimbursementStatus,
                deleted: deleted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, Bill>(table),
                  BaseReferences<_$AppDatabase, $BillsTable, Bill>(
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

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      Bill,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (Bill, BaseReferences<_$AppDatabase, $BillsTable, Bill>),
      Bill,
      PrefetchHooks Function()
    >;
typedef $$AssetsTableCreateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  required String code,
  Value<int?> bookId,
  required String name,
  Value<String> assetType,
  Value<int> balanceCents,
  Value<int> creditCents,
  Value<String> currency,
  Value<String?> icon,
  Value<bool> isLiability,
  Value<bool> reckonIn,
  Value<int> sort,
  Value<String> status,
});
typedef $$AssetsTableUpdateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  Value<String> code,
  Value<int?> bookId,
  Value<String> name,
  Value<String> assetType,
  Value<int> balanceCents,
  Value<int> creditCents,
  Value<String> currency,
  Value<String?> icon,
  Value<bool> isLiability,
  Value<bool> reckonIn,
  Value<int> sort,
  Value<String> status,
});

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceCents => $composableBuilder(
    column: $table.balanceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditCents => $composableBuilder(
    column: $table.creditCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLiability => $composableBuilder(
    column: $table.isLiability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reckonIn => $composableBuilder(
    column: $table.reckonIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceCents => $composableBuilder(
    column: $table.balanceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditCents => $composableBuilder(
    column: $table.creditCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLiability => $composableBuilder(
    column: $table.isLiability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reckonIn => $composableBuilder(
    column: $table.reckonIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<int> get balanceCents => $composableBuilder(
    column: $table.balanceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditCents => $composableBuilder(
    column: $table.creditCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isLiability => $composableBuilder(
    column: $table.isLiability,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reckonIn =>
      $composableBuilder(column: $table.reckonIn, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
          Asset,
          PrefetchHooks Function()
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> assetType = const Value.absent(),
                Value<int> balanceCents = const Value.absent(),
                Value<int> creditCents = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> isLiability = const Value.absent(),
                Value<bool> reckonIn = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                code: code,
                bookId: bookId,
                name: name,
                assetType: assetType,
                balanceCents: balanceCents,
                creditCents: creditCents,
                currency: currency,
                icon: icon,
                isLiability: isLiability,
                reckonIn: reckonIn,
                sort: sort,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                Value<int?> bookId = const Value.absent(),
                required String name,
                Value<String> assetType = const Value.absent(),
                Value<int> balanceCents = const Value.absent(),
                Value<int> creditCents = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<bool> isLiability = const Value.absent(),
                Value<bool> reckonIn = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                code: code,
                bookId: bookId,
                name: name,
                assetType: assetType,
                balanceCents: balanceCents,
                creditCents: creditCents,
                currency: currency,
                icon: icon,
                isLiability: isLiability,
                reckonIn: reckonIn,
                sort: sort,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetsTable, Asset>(table),
                  BaseReferences<_$AppDatabase, $AssetsTable, Asset>(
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

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
      Asset,
      PrefetchHooks Function()
    >;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  Value<int?> categoryId,
  required int amountCents,
  required String budgetTime,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  Value<int?> categoryId,
  Value<int> amountCents,
  Value<String> budgetTime,
});

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get budgetTime => $composableBuilder(
    column: $table.budgetTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get budgetTime => $composableBuilder(
    column: $table.budgetTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get budgetTime => $composableBuilder(
    column: $table.budgetTime,
    builder: (column) => column,
  );
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          Budget,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
          Budget,
          PrefetchHooks Function()
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String> budgetTime = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                bookId: bookId,
                categoryId: categoryId,
                amountCents: amountCents,
                budgetTime: budgetTime,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                required int amountCents,
                required String budgetTime,
              }) => BudgetsCompanion.insert(
                id: id,
                bookId: bookId,
                categoryId: categoryId,
                amountCents: amountCents,
                budgetTime: budgetTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetsTable, Budget>(table),
                  BaseReferences<_$AppDatabase, $BudgetsTable, Budget>(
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

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      Budget,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
      Budget,
      PrefetchHooks Function()
    >;
typedef $$BillTagsTableCreateCompanionBuilder = BillTagsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  required String name,
  Value<String?> color,
});
typedef $$BillTagsTableUpdateCompanionBuilder = BillTagsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  Value<String> name,
  Value<String?> color,
});

class $$BillTagsTableFilterComposer
    extends Composer<_$AppDatabase, $BillTagsTable> {
  $$BillTagsTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillTagsTable> {
  $$BillTagsTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillTagsTable> {
  $$BillTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$BillTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillTagsTable,
          BillTag,
          $$BillTagsTableFilterComposer,
          $$BillTagsTableOrderingComposer,
          $$BillTagsTableAnnotationComposer,
          $$BillTagsTableCreateCompanionBuilder,
          $$BillTagsTableUpdateCompanionBuilder,
          (BillTag, BaseReferences<_$AppDatabase, $BillTagsTable, BillTag>),
          BillTag,
          PrefetchHooks Function()
        > {
  $$BillTagsTableTableManager(_$AppDatabase db, $BillTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> color = const Value.absent(),
              }) => BillTagsCompanion(
                id: id,
                bookId: bookId,
                name: name,
                color: color,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String name,
                Value<String?> color = const Value.absent(),
              }) => BillTagsCompanion.insert(
                id: id,
                bookId: bookId,
                name: name,
                color: color,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillTagsTable, BillTag>(table),
                  BaseReferences<_$AppDatabase, $BillTagsTable, BillTag>(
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

typedef $$BillTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillTagsTable,
      BillTag,
      $$BillTagsTableFilterComposer,
      $$BillTagsTableOrderingComposer,
      $$BillTagsTableAnnotationComposer,
      $$BillTagsTableCreateCompanionBuilder,
      $$BillTagsTableUpdateCompanionBuilder,
      (BillTag, BaseReferences<_$AppDatabase, $BillTagsTable, BillTag>),
      BillTag,
      PrefetchHooks Function()
    >;
typedef $$SyncSnapshotsTableCreateCompanionBuilder =
    SyncSnapshotsCompanion Function({
      Value<int> id,
      Value<String?> version,
      Value<String?> createdAt,
      Value<String?> filePath,
      Value<String?> hash,
      Value<String?> device,
    });
typedef $$SyncSnapshotsTableUpdateCompanionBuilder =
    SyncSnapshotsCompanion Function({
      Value<int> id,
      Value<String?> version,
      Value<String?> createdAt,
      Value<String?> filePath,
      Value<String?> hash,
      Value<String?> device,
    });

class $$SyncSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncSnapshotsTable> {
  $$SyncSnapshotsTableFilterComposer({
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

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncSnapshotsTable> {
  $$SyncSnapshotsTableOrderingComposer({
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

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncSnapshotsTable> {
  $$SyncSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);
}

class $$SyncSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncSnapshotsTable,
          SyncSnapshot,
          $$SyncSnapshotsTableFilterComposer,
          $$SyncSnapshotsTableOrderingComposer,
          $$SyncSnapshotsTableAnnotationComposer,
          $$SyncSnapshotsTableCreateCompanionBuilder,
          $$SyncSnapshotsTableUpdateCompanionBuilder,
          (
            SyncSnapshot,
            BaseReferences<_$AppDatabase, $SyncSnapshotsTable, SyncSnapshot>,
          ),
          SyncSnapshot,
          PrefetchHooks Function()
        > {
  $$SyncSnapshotsTableTableManager(_$AppDatabase db, $SyncSnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> hash = const Value.absent(),
                Value<String?> device = const Value.absent(),
              }) => SyncSnapshotsCompanion(
                id: id,
                version: version,
                createdAt: createdAt,
                filePath: filePath,
                hash: hash,
                device: device,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> hash = const Value.absent(),
                Value<String?> device = const Value.absent(),
              }) => SyncSnapshotsCompanion.insert(
                id: id,
                version: version,
                createdAt: createdAt,
                filePath: filePath,
                hash: hash,
                device: device,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncSnapshotsTable, SyncSnapshot>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncSnapshotsTable,
                    SyncSnapshot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncSnapshotsTable,
      SyncSnapshot,
      $$SyncSnapshotsTableFilterComposer,
      $$SyncSnapshotsTableOrderingComposer,
      $$SyncSnapshotsTableAnnotationComposer,
      $$SyncSnapshotsTableCreateCompanionBuilder,
      $$SyncSnapshotsTableUpdateCompanionBuilder,
      (
        SyncSnapshot,
        BaseReferences<_$AppDatabase, $SyncSnapshotsTable, SyncSnapshot>,
      ),
      SyncSnapshot,
      PrefetchHooks Function()
    >;
typedef $$SavingPlansTableCreateCompanionBuilder =
    SavingPlansCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      required String name,
      required int targetCents,
      required String startDate,
      required String deadline,
      Value<String> status,
      Value<String?> createdAt,
      Value<String?> updatedAt,
    });
typedef $$SavingPlansTableUpdateCompanionBuilder =
    SavingPlansCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      Value<String> name,
      Value<int> targetCents,
      Value<String> startDate,
      Value<String> deadline,
      Value<String> status,
      Value<String?> createdAt,
      Value<String?> updatedAt,
    });

class $$SavingPlansTableFilterComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavingPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavingPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingPlansTable,
          SavingPlan,
          $$SavingPlansTableFilterComposer,
          $$SavingPlansTableOrderingComposer,
          $$SavingPlansTableAnnotationComposer,
          $$SavingPlansTableCreateCompanionBuilder,
          $$SavingPlansTableUpdateCompanionBuilder,
          (
            SavingPlan,
            BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>,
          ),
          SavingPlan,
          PrefetchHooks Function()
        > {
  $$SavingPlansTableTableManager(_$AppDatabase db, $SavingPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetCents = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String> deadline = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => SavingPlansCompanion(
                id: id,
                bookId: bookId,
                name: name,
                targetCents: targetCents,
                startDate: startDate,
                deadline: deadline,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String name,
                required int targetCents,
                required String startDate,
                required String deadline,
                Value<String> status = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => SavingPlansCompanion.insert(
                id: id,
                bookId: bookId,
                name: name,
                targetCents: targetCents,
                startDate: startDate,
                deadline: deadline,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingPlansTable, SavingPlan>(table),
                  BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>(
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

typedef $$SavingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingPlansTable,
      SavingPlan,
      $$SavingPlansTableFilterComposer,
      $$SavingPlansTableOrderingComposer,
      $$SavingPlansTableAnnotationComposer,
      $$SavingPlansTableCreateCompanionBuilder,
      $$SavingPlansTableUpdateCompanionBuilder,
      (
        SavingPlan,
        BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>,
      ),
      SavingPlan,
      PrefetchHooks Function()
    >;
typedef $$SavingDepositsTableCreateCompanionBuilder =
    SavingDepositsCompanion Function({
      Value<int> id,
      required int planId,
      required int cents,
      required String depositDate,
      Value<String?> note,
      Value<String?> createdAt,
    });
typedef $$SavingDepositsTableUpdateCompanionBuilder =
    SavingDepositsCompanion Function({
      Value<int> id,
      Value<int> planId,
      Value<int> cents,
      Value<String> depositDate,
      Value<String?> note,
      Value<String?> createdAt,
    });

class $$SavingDepositsTableFilterComposer
    extends Composer<_$AppDatabase, $SavingDepositsTable> {
  $$SavingDepositsTableFilterComposer({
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

  ColumnFilters<int> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get depositDate => $composableBuilder(
    column: $table.depositDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavingDepositsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingDepositsTable> {
  $$SavingDepositsTableOrderingComposer({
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

  ColumnOrderings<int> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get depositDate => $composableBuilder(
    column: $table.depositDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingDepositsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingDepositsTable> {
  $$SavingDepositsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<int> get cents =>
      $composableBuilder(column: $table.cents, builder: (column) => column);

  GeneratedColumn<String> get depositDate => $composableBuilder(
    column: $table.depositDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavingDepositsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingDepositsTable,
          SavingDeposit,
          $$SavingDepositsTableFilterComposer,
          $$SavingDepositsTableOrderingComposer,
          $$SavingDepositsTableAnnotationComposer,
          $$SavingDepositsTableCreateCompanionBuilder,
          $$SavingDepositsTableUpdateCompanionBuilder,
          (
            SavingDeposit,
            BaseReferences<_$AppDatabase, $SavingDepositsTable, SavingDeposit>,
          ),
          SavingDeposit,
          PrefetchHooks Function()
        > {
  $$SavingDepositsTableTableManager(
    _$AppDatabase db,
    $SavingDepositsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingDepositsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingDepositsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingDepositsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> planId = const Value.absent(),
                Value<int> cents = const Value.absent(),
                Value<String> depositDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
              }) => SavingDepositsCompanion(
                id: id,
                planId: planId,
                cents: cents,
                depositDate: depositDate,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int planId,
                required int cents,
                required String depositDate,
                Value<String?> note = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
              }) => SavingDepositsCompanion.insert(
                id: id,
                planId: planId,
                cents: cents,
                depositDate: depositDate,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingDepositsTable, SavingDeposit>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavingDepositsTable,
                    SavingDeposit
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavingDepositsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingDepositsTable,
      SavingDeposit,
      $$SavingDepositsTableFilterComposer,
      $$SavingDepositsTableOrderingComposer,
      $$SavingDepositsTableAnnotationComposer,
      $$SavingDepositsTableCreateCompanionBuilder,
      $$SavingDepositsTableUpdateCompanionBuilder,
      (
        SavingDeposit,
        BaseReferences<_$AppDatabase, $SavingDepositsTable, SavingDeposit>,
      ),
      SavingDeposit,
      PrefetchHooks Function()
    >;
typedef $$PayRulesTableCreateCompanionBuilder = PayRulesCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  required String keyword,
  required int categoryId,
  Value<String> source,
  Value<int> hitCount,
  Value<int> enabled,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});
typedef $$PayRulesTableUpdateCompanionBuilder = PayRulesCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  Value<String> keyword,
  Value<int> categoryId,
  Value<String> source,
  Value<int> hitCount,
  Value<int> enabled,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});

class $$PayRulesTableFilterComposer
    extends Composer<_$AppDatabase, $PayRulesTable> {
  $$PayRulesTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hitCount => $composableBuilder(
    column: $table.hitCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $PayRulesTable> {
  $$PayRulesTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyword => $composableBuilder(
    column: $table.keyword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hitCount => $composableBuilder(
    column: $table.hitCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayRulesTable> {
  $$PayRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get keyword =>
      $composableBuilder(column: $table.keyword, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get hitCount =>
      $composableBuilder(column: $table.hitCount, builder: (column) => column);

  GeneratedColumn<int> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PayRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PayRulesTable,
          PayRule,
          $$PayRulesTableFilterComposer,
          $$PayRulesTableOrderingComposer,
          $$PayRulesTableAnnotationComposer,
          $$PayRulesTableCreateCompanionBuilder,
          $$PayRulesTableUpdateCompanionBuilder,
          (PayRule, BaseReferences<_$AppDatabase, $PayRulesTable, PayRule>),
          PayRule,
          PrefetchHooks Function()
        > {
  $$PayRulesTableTableManager(_$AppDatabase db, $PayRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> keyword = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> hitCount = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => PayRulesCompanion(
                id: id,
                bookId: bookId,
                keyword: keyword,
                categoryId: categoryId,
                source: source,
                hitCount: hitCount,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String keyword,
                required int categoryId,
                Value<String> source = const Value.absent(),
                Value<int> hitCount = const Value.absent(),
                Value<int> enabled = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => PayRulesCompanion.insert(
                id: id,
                bookId: bookId,
                keyword: keyword,
                categoryId: categoryId,
                source: source,
                hitCount: hitCount,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PayRulesTable, PayRule>(table),
                  BaseReferences<_$AppDatabase, $PayRulesTable, PayRule>(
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

typedef $$PayRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PayRulesTable,
      PayRule,
      $$PayRulesTableFilterComposer,
      $$PayRulesTableOrderingComposer,
      $$PayRulesTableAnnotationComposer,
      $$PayRulesTableCreateCompanionBuilder,
      $$PayRulesTableUpdateCompanionBuilder,
      (PayRule, BaseReferences<_$AppDatabase, $PayRulesTable, PayRule>),
      PayRule,
      PrefetchHooks Function()
    >;
typedef $$BillTemplatesTableCreateCompanionBuilder =
    BillTemplatesCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      required String name,
      required String flow,
      Value<int?> categoryId,
      Value<int?> assetId,
      required int amountCents,
      Value<String?> remark,
      Value<String> frequency,
      Value<int?> dayOfMonth,
      Value<int> active,
      Value<String?> lastGenerated,
      Value<String?> createdAt,
      Value<String?> updatedAt,
    });
typedef $$BillTemplatesTableUpdateCompanionBuilder =
    BillTemplatesCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      Value<String> name,
      Value<String> flow,
      Value<int?> categoryId,
      Value<int?> assetId,
      Value<int> amountCents,
      Value<String?> remark,
      Value<String> frequency,
      Value<int?> dayOfMonth,
      Value<int> active,
      Value<String?> lastGenerated,
      Value<String?> createdAt,
      Value<String?> updatedAt,
    });

class $$BillTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $BillTemplatesTable> {
  $$BillTemplatesTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastGenerated => $composableBuilder(
    column: $table.lastGenerated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BillTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $BillTemplatesTable> {
  $$BillTemplatesTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assetId => $composableBuilder(
    column: $table.assetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastGenerated => $composableBuilder(
    column: $table.lastGenerated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BillTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillTemplatesTable> {
  $$BillTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remark =>
      $composableBuilder(column: $table.remark, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get lastGenerated => $composableBuilder(
    column: $table.lastGenerated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BillTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillTemplatesTable,
          BillTemplate,
          $$BillTemplatesTableFilterComposer,
          $$BillTemplatesTableOrderingComposer,
          $$BillTemplatesTableAnnotationComposer,
          $$BillTemplatesTableCreateCompanionBuilder,
          $$BillTemplatesTableUpdateCompanionBuilder,
          (
            BillTemplate,
            BaseReferences<_$AppDatabase, $BillTemplatesTable, BillTemplate>,
          ),
          BillTemplate,
          PrefetchHooks Function()
        > {
  $$BillTemplatesTableTableManager(_$AppDatabase db, $BillTemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillTemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> flow = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<int?> dayOfMonth = const Value.absent(),
                Value<int> active = const Value.absent(),
                Value<String?> lastGenerated = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => BillTemplatesCompanion(
                id: id,
                bookId: bookId,
                name: name,
                flow: flow,
                categoryId: categoryId,
                assetId: assetId,
                amountCents: amountCents,
                remark: remark,
                frequency: frequency,
                dayOfMonth: dayOfMonth,
                active: active,
                lastGenerated: lastGenerated,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String name,
                required String flow,
                Value<int?> categoryId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                required int amountCents,
                Value<String?> remark = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<int?> dayOfMonth = const Value.absent(),
                Value<int> active = const Value.absent(),
                Value<String?> lastGenerated = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => BillTemplatesCompanion.insert(
                id: id,
                bookId: bookId,
                name: name,
                flow: flow,
                categoryId: categoryId,
                assetId: assetId,
                amountCents: amountCents,
                remark: remark,
                frequency: frequency,
                dayOfMonth: dayOfMonth,
                active: active,
                lastGenerated: lastGenerated,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillTemplatesTable, BillTemplate>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BillTemplatesTable,
                    BillTemplate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BillTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillTemplatesTable,
      BillTemplate,
      $$BillTemplatesTableFilterComposer,
      $$BillTemplatesTableOrderingComposer,
      $$BillTemplatesTableAnnotationComposer,
      $$BillTemplatesTableCreateCompanionBuilder,
      $$BillTemplatesTableUpdateCompanionBuilder,
      (
        BillTemplate,
        BaseReferences<_$AppDatabase, $BillTemplatesTable, BillTemplate>,
      ),
      BillTemplate,
      PrefetchHooks Function()
    >;
typedef $$HoldingsTableCreateCompanionBuilder = HoldingsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  required String name,
  Value<String?> code,
  Value<String> kind,
  required double quantity,
  required int avgCostCents,
  Value<int?> currentPriceCents,
  Value<String?> note,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});
typedef $$HoldingsTableUpdateCompanionBuilder = HoldingsCompanion Function({
  Value<int> id,
  Value<int?> bookId,
  Value<String> name,
  Value<String?> code,
  Value<String> kind,
  Value<double> quantity,
  Value<int> avgCostCents,
  Value<int?> currentPriceCents,
  Value<String?> note,
  Value<String?> createdAt,
  Value<String?> updatedAt,
});

class $$HoldingsTableFilterComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableFilterComposer({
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

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avgCostCents => $composableBuilder(
    column: $table.avgCostCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPriceCents => $composableBuilder(
    column: $table.currentPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HoldingsTableOrderingComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableOrderingComposer({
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

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avgCostCents => $composableBuilder(
    column: $table.avgCostCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPriceCents => $composableBuilder(
    column: $table.currentPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HoldingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HoldingsTable> {
  $$HoldingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get avgCostCents => $composableBuilder(
    column: $table.avgCostCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentPriceCents => $composableBuilder(
    column: $table.currentPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$HoldingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HoldingsTable,
          Holding,
          $$HoldingsTableFilterComposer,
          $$HoldingsTableOrderingComposer,
          $$HoldingsTableAnnotationComposer,
          $$HoldingsTableCreateCompanionBuilder,
          $$HoldingsTableUpdateCompanionBuilder,
          (Holding, BaseReferences<_$AppDatabase, $HoldingsTable, Holding>),
          Holding,
          PrefetchHooks Function()
        > {
  $$HoldingsTableTableManager(_$AppDatabase db, $HoldingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HoldingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HoldingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HoldingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> avgCostCents = const Value.absent(),
                Value<int?> currentPriceCents = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => HoldingsCompanion(
                id: id,
                bookId: bookId,
                name: name,
                code: code,
                kind: kind,
                quantity: quantity,
                avgCostCents: avgCostCents,
                currentPriceCents: currentPriceCents,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String name,
                Value<String?> code = const Value.absent(),
                Value<String> kind = const Value.absent(),
                required double quantity,
                required int avgCostCents,
                Value<int?> currentPriceCents = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> createdAt = const Value.absent(),
                Value<String?> updatedAt = const Value.absent(),
              }) => HoldingsCompanion.insert(
                id: id,
                bookId: bookId,
                name: name,
                code: code,
                kind: kind,
                quantity: quantity,
                avgCostCents: avgCostCents,
                currentPriceCents: currentPriceCents,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HoldingsTable, Holding>(table),
                  BaseReferences<_$AppDatabase, $HoldingsTable, Holding>(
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

typedef $$HoldingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HoldingsTable,
      Holding,
      $$HoldingsTableFilterComposer,
      $$HoldingsTableOrderingComposer,
      $$HoldingsTableAnnotationComposer,
      $$HoldingsTableCreateCompanionBuilder,
      $$HoldingsTableUpdateCompanionBuilder,
      (Holding, BaseReferences<_$AppDatabase, $HoldingsTable, Holding>),
      Holding,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountBooksTableTableManager get accountBooks =>
      $$AccountBooksTableTableManager(_db, _db.accountBooks);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$BillTagsTableTableManager get billTags =>
      $$BillTagsTableTableManager(_db, _db.billTags);
  $$SyncSnapshotsTableTableManager get syncSnapshots =>
      $$SyncSnapshotsTableTableManager(_db, _db.syncSnapshots);
  $$SavingPlansTableTableManager get savingPlans =>
      $$SavingPlansTableTableManager(_db, _db.savingPlans);
  $$SavingDepositsTableTableManager get savingDeposits =>
      $$SavingDepositsTableTableManager(_db, _db.savingDeposits);
  $$PayRulesTableTableManager get payRules =>
      $$PayRulesTableTableManager(_db, _db.payRules);
  $$BillTemplatesTableTableManager get billTemplates =>
      $$BillTemplatesTableTableManager(_db, _db.billTemplates);
  $$HoldingsTableTableManager get holdings =>
      $$HoldingsTableTableManager(_db, _db.holdings);
}
