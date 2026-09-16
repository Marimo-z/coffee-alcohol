// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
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
  static const VerificationMeta _coverAssetMeta = const VerificationMeta(
    'coverAsset',
  );
  @override
  late final GeneratedColumn<String> coverAsset = GeneratedColumn<String>(
    'cover_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedVersionMeta = const VerificationMeta(
    'seedVersion',
  );
  @override
  late final GeneratedColumn<int> seedVersion = GeneratedColumn<int>(
    'seed_version',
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
    defaultValue: const Constant('seed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    domain,
    name,
    sortOrder,
    coverAsset,
    seedVersion,
    source,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    } else if (isInserting) {
      context.missing(_domainMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('cover_asset')) {
      context.handle(
        _coverAssetMeta,
        coverAsset.isAcceptableOrUnknown(data['cover_asset']!, _coverAssetMeta),
      );
    }
    if (data.containsKey('seed_version')) {
      context.handle(
        _seedVersionMeta,
        seedVersion.isAcceptableOrUnknown(
          data['seed_version']!,
          _seedVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seedVersionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      coverAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_asset'],
      ),
      seedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed_version'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String domain;
  final String name;
  final int sortOrder;
  final String? coverAsset;
  final int seedVersion;

  /// 数据来源：seed 种子，user 用户自建。
  final String source;
  const Category({
    required this.id,
    required this.domain,
    required this.name,
    required this.sortOrder,
    this.coverAsset,
    required this.seedVersion,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['domain'] = Variable<String>(domain);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || coverAsset != null) {
      map['cover_asset'] = Variable<String>(coverAsset);
    }
    map['seed_version'] = Variable<int>(seedVersion);
    map['source'] = Variable<String>(source);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      domain: Value(domain),
      name: Value(name),
      sortOrder: Value(sortOrder),
      coverAsset: coverAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(coverAsset),
      seedVersion: Value(seedVersion),
      source: Value(source),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      domain: serializer.fromJson<String>(json['domain']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      coverAsset: serializer.fromJson<String?>(json['coverAsset']),
      seedVersion: serializer.fromJson<int>(json['seedVersion']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'domain': serializer.toJson<String>(domain),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'coverAsset': serializer.toJson<String?>(coverAsset),
      'seedVersion': serializer.toJson<int>(seedVersion),
      'source': serializer.toJson<String>(source),
    };
  }

  Category copyWith({
    String? id,
    String? domain,
    String? name,
    int? sortOrder,
    Value<String?> coverAsset = const Value.absent(),
    int? seedVersion,
    String? source,
  }) => Category(
    id: id ?? this.id,
    domain: domain ?? this.domain,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    coverAsset: coverAsset.present ? coverAsset.value : this.coverAsset,
    seedVersion: seedVersion ?? this.seedVersion,
    source: source ?? this.source,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      domain: data.domain.present ? data.domain.value : this.domain,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      coverAsset: data.coverAsset.present
          ? data.coverAsset.value
          : this.coverAsset,
      seedVersion: data.seedVersion.present
          ? data.seedVersion.value
          : this.seedVersion,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('domain: $domain, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, domain, name, sortOrder, coverAsset, seedVersion, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.domain == this.domain &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.coverAsset == this.coverAsset &&
          other.seedVersion == this.seedVersion &&
          other.source == this.source);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> domain;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<String?> coverAsset;
  final Value<int> seedVersion;
  final Value<String> source;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.domain = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.coverAsset = const Value.absent(),
    this.seedVersion = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String domain,
    required String name,
    required int sortOrder,
    this.coverAsset = const Value.absent(),
    required int seedVersion,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       domain = Value(domain),
       name = Value(name),
       sortOrder = Value(sortOrder),
       seedVersion = Value(seedVersion);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? domain,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<String>? coverAsset,
    Expression<int>? seedVersion,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (domain != null) 'domain': domain,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (coverAsset != null) 'cover_asset': coverAsset,
      if (seedVersion != null) 'seed_version': seedVersion,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? domain,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<String?>? coverAsset,
    Value<int>? seedVersion,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      domain: domain ?? this.domain,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      coverAsset: coverAsset ?? this.coverAsset,
      seedVersion: seedVersion ?? this.seedVersion,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (coverAsset.present) {
      map['cover_asset'] = Variable<String>(coverAsset.value);
    }
    if (seedVersion.present) {
      map['seed_version'] = Variable<int>(seedVersion.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('domain: $domain, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('coverAsset: $coverAsset, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IngredientsTable extends Ingredients
    with TableInfo<$IngredientsTable, Ingredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IngredientsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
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
  static const VerificationMeta _flavorTagsMeta = const VerificationMeta(
    'flavorTags',
  );
  @override
  late final GeneratedColumn<String> flavorTags = GeneratedColumn<String>(
    'flavor_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _methodsMeta = const VerificationMeta(
    'methods',
  );
  @override
  late final GeneratedColumn<String> methods = GeneratedColumn<String>(
    'methods',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _imageAssetMeta = const VerificationMeta(
    'imageAsset',
  );
  @override
  late final GeneratedColumn<String> imageAsset = GeneratedColumn<String>(
    'image_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seedVersionMeta = const VerificationMeta(
    'seedVersion',
  );
  @override
  late final GeneratedColumn<int> seedVersion = GeneratedColumn<int>(
    'seed_version',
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
    defaultValue: const Constant('seed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    origin,
    summary,
    body,
    flavorTags,
    methods,
    imageAsset,
    seedVersion,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ingredient> instance, {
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
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('flavor_tags')) {
      context.handle(
        _flavorTagsMeta,
        flavorTags.isAcceptableOrUnknown(data['flavor_tags']!, _flavorTagsMeta),
      );
    }
    if (data.containsKey('methods')) {
      context.handle(
        _methodsMeta,
        methods.isAcceptableOrUnknown(data['methods']!, _methodsMeta),
      );
    }
    if (data.containsKey('image_asset')) {
      context.handle(
        _imageAssetMeta,
        imageAsset.isAcceptableOrUnknown(data['image_asset']!, _imageAssetMeta),
      );
    }
    if (data.containsKey('seed_version')) {
      context.handle(
        _seedVersionMeta,
        seedVersion.isAcceptableOrUnknown(
          data['seed_version']!,
          _seedVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seedVersionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ingredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ingredient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      flavorTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_tags'],
      )!,
      methods: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}methods'],
      )!,
      imageAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_asset'],
      ),
      seedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed_version'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $IngredientsTable createAlias(String alias) {
    return $IngredientsTable(attachedDatabase, alias);
  }
}

class Ingredient extends DataClass implements Insertable<Ingredient> {
  final String id;
  final String kind;
  final String name;
  final String? origin;
  final String summary;
  final String body;
  final String flavorTags;
  final String methods;
  final String? imageAsset;
  final int seedVersion;

  /// 数据来源：seed 种子，user 用户自建。
  final String source;
  const Ingredient({
    required this.id,
    required this.kind,
    required this.name,
    this.origin,
    required this.summary,
    required this.body,
    required this.flavorTags,
    required this.methods,
    this.imageAsset,
    required this.seedVersion,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['summary'] = Variable<String>(summary);
    map['body'] = Variable<String>(body);
    map['flavor_tags'] = Variable<String>(flavorTags);
    map['methods'] = Variable<String>(methods);
    if (!nullToAbsent || imageAsset != null) {
      map['image_asset'] = Variable<String>(imageAsset);
    }
    map['seed_version'] = Variable<int>(seedVersion);
    map['source'] = Variable<String>(source);
    return map;
  }

  IngredientsCompanion toCompanion(bool nullToAbsent) {
    return IngredientsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      summary: Value(summary),
      body: Value(body),
      flavorTags: Value(flavorTags),
      methods: Value(methods),
      imageAsset: imageAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(imageAsset),
      seedVersion: Value(seedVersion),
      source: Value(source),
    );
  }

  factory Ingredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ingredient(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      origin: serializer.fromJson<String?>(json['origin']),
      summary: serializer.fromJson<String>(json['summary']),
      body: serializer.fromJson<String>(json['body']),
      flavorTags: serializer.fromJson<String>(json['flavorTags']),
      methods: serializer.fromJson<String>(json['methods']),
      imageAsset: serializer.fromJson<String?>(json['imageAsset']),
      seedVersion: serializer.fromJson<int>(json['seedVersion']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'origin': serializer.toJson<String?>(origin),
      'summary': serializer.toJson<String>(summary),
      'body': serializer.toJson<String>(body),
      'flavorTags': serializer.toJson<String>(flavorTags),
      'methods': serializer.toJson<String>(methods),
      'imageAsset': serializer.toJson<String?>(imageAsset),
      'seedVersion': serializer.toJson<int>(seedVersion),
      'source': serializer.toJson<String>(source),
    };
  }

  Ingredient copyWith({
    String? id,
    String? kind,
    String? name,
    Value<String?> origin = const Value.absent(),
    String? summary,
    String? body,
    String? flavorTags,
    String? methods,
    Value<String?> imageAsset = const Value.absent(),
    int? seedVersion,
    String? source,
  }) => Ingredient(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    origin: origin.present ? origin.value : this.origin,
    summary: summary ?? this.summary,
    body: body ?? this.body,
    flavorTags: flavorTags ?? this.flavorTags,
    methods: methods ?? this.methods,
    imageAsset: imageAsset.present ? imageAsset.value : this.imageAsset,
    seedVersion: seedVersion ?? this.seedVersion,
    source: source ?? this.source,
  );
  Ingredient copyWithCompanion(IngredientsCompanion data) {
    return Ingredient(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      origin: data.origin.present ? data.origin.value : this.origin,
      summary: data.summary.present ? data.summary.value : this.summary,
      body: data.body.present ? data.body.value : this.body,
      flavorTags: data.flavorTags.present
          ? data.flavorTags.value
          : this.flavorTags,
      methods: data.methods.present ? data.methods.value : this.methods,
      imageAsset: data.imageAsset.present
          ? data.imageAsset.value
          : this.imageAsset,
      seedVersion: data.seedVersion.present
          ? data.seedVersion.value
          : this.seedVersion,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ingredient(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('origin: $origin, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('flavorTags: $flavorTags, ')
          ..write('methods: $methods, ')
          ..write('imageAsset: $imageAsset, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    origin,
    summary,
    body,
    flavorTags,
    methods,
    imageAsset,
    seedVersion,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ingredient &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.origin == this.origin &&
          other.summary == this.summary &&
          other.body == this.body &&
          other.flavorTags == this.flavorTags &&
          other.methods == this.methods &&
          other.imageAsset == this.imageAsset &&
          other.seedVersion == this.seedVersion &&
          other.source == this.source);
}

class IngredientsCompanion extends UpdateCompanion<Ingredient> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<String?> origin;
  final Value<String> summary;
  final Value<String> body;
  final Value<String> flavorTags;
  final Value<String> methods;
  final Value<String?> imageAsset;
  final Value<int> seedVersion;
  final Value<String> source;
  final Value<int> rowid;
  const IngredientsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.origin = const Value.absent(),
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.flavorTags = const Value.absent(),
    this.methods = const Value.absent(),
    this.imageAsset = const Value.absent(),
    this.seedVersion = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IngredientsCompanion.insert({
    required String id,
    required String kind,
    required String name,
    this.origin = const Value.absent(),
    required String summary,
    required String body,
    this.flavorTags = const Value.absent(),
    this.methods = const Value.absent(),
    this.imageAsset = const Value.absent(),
    required int seedVersion,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name),
       summary = Value(summary),
       body = Value(body),
       seedVersion = Value(seedVersion);
  static Insertable<Ingredient> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? origin,
    Expression<String>? summary,
    Expression<String>? body,
    Expression<String>? flavorTags,
    Expression<String>? methods,
    Expression<String>? imageAsset,
    Expression<int>? seedVersion,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (origin != null) 'origin': origin,
      if (summary != null) 'summary': summary,
      if (body != null) 'body': body,
      if (flavorTags != null) 'flavor_tags': flavorTags,
      if (methods != null) 'methods': methods,
      if (imageAsset != null) 'image_asset': imageAsset,
      if (seedVersion != null) 'seed_version': seedVersion,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IngredientsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<String?>? origin,
    Value<String>? summary,
    Value<String>? body,
    Value<String>? flavorTags,
    Value<String>? methods,
    Value<String?>? imageAsset,
    Value<int>? seedVersion,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return IngredientsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      origin: origin ?? this.origin,
      summary: summary ?? this.summary,
      body: body ?? this.body,
      flavorTags: flavorTags ?? this.flavorTags,
      methods: methods ?? this.methods,
      imageAsset: imageAsset ?? this.imageAsset,
      seedVersion: seedVersion ?? this.seedVersion,
      source: source ?? this.source,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (flavorTags.present) {
      map['flavor_tags'] = Variable<String>(flavorTags.value);
    }
    if (methods.present) {
      map['methods'] = Variable<String>(methods.value);
    }
    if (imageAsset.present) {
      map['image_asset'] = Variable<String>(imageAsset.value);
    }
    if (seedVersion.present) {
      map['seed_version'] = Variable<int>(seedVersion.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IngredientsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('origin: $origin, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('flavorTags: $flavorTags, ')
          ..write('methods: $methods, ')
          ..write('imageAsset: $imageAsset, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrinksTable extends Drinks with TableInfo<$DrinksTable, Drink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameZhMeta = const VerificationMeta('nameZh');
  @override
  late final GeneratedColumn<String> nameZh = GeneratedColumn<String>(
    'name_zh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _introMeta = const VerificationMeta('intro');
  @override
  late final GeneratedColumn<String> intro = GeneratedColumn<String>(
    'intro',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abvPercentMeta = const VerificationMeta(
    'abvPercent',
  );
  @override
  late final GeneratedColumn<double> abvPercent = GeneratedColumn<double>(
    'abv_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _featuredMeta = const VerificationMeta(
    'featured',
  );
  @override
  late final GeneratedColumn<int> featured = GeneratedColumn<int>(
    'featured',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _imageAssetMeta = const VerificationMeta(
    'imageAsset',
  );
  @override
  late final GeneratedColumn<String> imageAsset = GeneratedColumn<String>(
    'image_asset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipsMeta = const VerificationMeta('tips');
  @override
  late final GeneratedColumn<String> tips = GeneratedColumn<String>(
    'tips',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flavorTagsMeta = const VerificationMeta(
    'flavorTags',
  );
  @override
  late final GeneratedColumn<String> flavorTags = GeneratedColumn<String>(
    'flavor_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _grindMeta = const VerificationMeta('grind');
  @override
  late final GeneratedColumn<String> grind = GeneratedColumn<String>(
    'grind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retiredMeta = const VerificationMeta(
    'retired',
  );
  @override
  late final GeneratedColumn<int> retired = GeneratedColumn<int>(
    'retired',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _seedVersionMeta = const VerificationMeta(
    'seedVersion',
  );
  @override
  late final GeneratedColumn<int> seedVersion = GeneratedColumn<int>(
    'seed_version',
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
    defaultValue: const Constant('seed'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    domain,
    categoryId,
    nameZh,
    nameEn,
    summary,
    intro,
    abvPercent,
    featured,
    imageAsset,
    tips,
    flavorTags,
    grind,
    retired,
    seedVersion,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drinks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Drink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    } else if (isInserting) {
      context.missing(_domainMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name_zh')) {
      context.handle(
        _nameZhMeta,
        nameZh.isAcceptableOrUnknown(data['name_zh']!, _nameZhMeta),
      );
    } else if (isInserting) {
      context.missing(_nameZhMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('intro')) {
      context.handle(
        _introMeta,
        intro.isAcceptableOrUnknown(data['intro']!, _introMeta),
      );
    } else if (isInserting) {
      context.missing(_introMeta);
    }
    if (data.containsKey('abv_percent')) {
      context.handle(
        _abvPercentMeta,
        abvPercent.isAcceptableOrUnknown(data['abv_percent']!, _abvPercentMeta),
      );
    }
    if (data.containsKey('featured')) {
      context.handle(
        _featuredMeta,
        featured.isAcceptableOrUnknown(data['featured']!, _featuredMeta),
      );
    }
    if (data.containsKey('image_asset')) {
      context.handle(
        _imageAssetMeta,
        imageAsset.isAcceptableOrUnknown(data['image_asset']!, _imageAssetMeta),
      );
    }
    if (data.containsKey('tips')) {
      context.handle(
        _tipsMeta,
        tips.isAcceptableOrUnknown(data['tips']!, _tipsMeta),
      );
    }
    if (data.containsKey('flavor_tags')) {
      context.handle(
        _flavorTagsMeta,
        flavorTags.isAcceptableOrUnknown(data['flavor_tags']!, _flavorTagsMeta),
      );
    }
    if (data.containsKey('grind')) {
      context.handle(
        _grindMeta,
        grind.isAcceptableOrUnknown(data['grind']!, _grindMeta),
      );
    }
    if (data.containsKey('retired')) {
      context.handle(
        _retiredMeta,
        retired.isAcceptableOrUnknown(data['retired']!, _retiredMeta),
      );
    }
    if (data.containsKey('seed_version')) {
      context.handle(
        _seedVersionMeta,
        seedVersion.isAcceptableOrUnknown(
          data['seed_version']!,
          _seedVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seedVersionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Drink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Drink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      nameZh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_zh'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      intro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro'],
      )!,
      abvPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}abv_percent'],
      ),
      featured: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}featured'],
      )!,
      imageAsset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_asset'],
      ),
      tips: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tips'],
      ),
      flavorTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_tags'],
      )!,
      grind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grind'],
      ),
      retired: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retired'],
      )!,
      seedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed_version'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $DrinksTable createAlias(String alias) {
    return $DrinksTable(attachedDatabase, alias);
  }
}

class Drink extends DataClass implements Insertable<Drink> {
  final String id;
  final String domain;
  final String categoryId;
  final String nameZh;
  final String? nameEn;
  final String summary;
  final String intro;
  final double? abvPercent;
  final int featured;
  final String? imageAsset;
  final String? tips;
  final String flavorTags;

  /// 咖啡研磨度，酒为空。
  final String? grind;
  final int retired;
  final int seedVersion;

  /// 数据来源：seed 种子，user 用户自建。
  final String source;
  const Drink({
    required this.id,
    required this.domain,
    required this.categoryId,
    required this.nameZh,
    this.nameEn,
    required this.summary,
    required this.intro,
    this.abvPercent,
    required this.featured,
    this.imageAsset,
    this.tips,
    required this.flavorTags,
    this.grind,
    required this.retired,
    required this.seedVersion,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['domain'] = Variable<String>(domain);
    map['category_id'] = Variable<String>(categoryId);
    map['name_zh'] = Variable<String>(nameZh);
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['summary'] = Variable<String>(summary);
    map['intro'] = Variable<String>(intro);
    if (!nullToAbsent || abvPercent != null) {
      map['abv_percent'] = Variable<double>(abvPercent);
    }
    map['featured'] = Variable<int>(featured);
    if (!nullToAbsent || imageAsset != null) {
      map['image_asset'] = Variable<String>(imageAsset);
    }
    if (!nullToAbsent || tips != null) {
      map['tips'] = Variable<String>(tips);
    }
    map['flavor_tags'] = Variable<String>(flavorTags);
    if (!nullToAbsent || grind != null) {
      map['grind'] = Variable<String>(grind);
    }
    map['retired'] = Variable<int>(retired);
    map['seed_version'] = Variable<int>(seedVersion);
    map['source'] = Variable<String>(source);
    return map;
  }

  DrinksCompanion toCompanion(bool nullToAbsent) {
    return DrinksCompanion(
      id: Value(id),
      domain: Value(domain),
      categoryId: Value(categoryId),
      nameZh: Value(nameZh),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      summary: Value(summary),
      intro: Value(intro),
      abvPercent: abvPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(abvPercent),
      featured: Value(featured),
      imageAsset: imageAsset == null && nullToAbsent
          ? const Value.absent()
          : Value(imageAsset),
      tips: tips == null && nullToAbsent ? const Value.absent() : Value(tips),
      flavorTags: Value(flavorTags),
      grind: grind == null && nullToAbsent
          ? const Value.absent()
          : Value(grind),
      retired: Value(retired),
      seedVersion: Value(seedVersion),
      source: Value(source),
    );
  }

  factory Drink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Drink(
      id: serializer.fromJson<String>(json['id']),
      domain: serializer.fromJson<String>(json['domain']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      nameZh: serializer.fromJson<String>(json['nameZh']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      summary: serializer.fromJson<String>(json['summary']),
      intro: serializer.fromJson<String>(json['intro']),
      abvPercent: serializer.fromJson<double?>(json['abvPercent']),
      featured: serializer.fromJson<int>(json['featured']),
      imageAsset: serializer.fromJson<String?>(json['imageAsset']),
      tips: serializer.fromJson<String?>(json['tips']),
      flavorTags: serializer.fromJson<String>(json['flavorTags']),
      grind: serializer.fromJson<String?>(json['grind']),
      retired: serializer.fromJson<int>(json['retired']),
      seedVersion: serializer.fromJson<int>(json['seedVersion']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'domain': serializer.toJson<String>(domain),
      'categoryId': serializer.toJson<String>(categoryId),
      'nameZh': serializer.toJson<String>(nameZh),
      'nameEn': serializer.toJson<String?>(nameEn),
      'summary': serializer.toJson<String>(summary),
      'intro': serializer.toJson<String>(intro),
      'abvPercent': serializer.toJson<double?>(abvPercent),
      'featured': serializer.toJson<int>(featured),
      'imageAsset': serializer.toJson<String?>(imageAsset),
      'tips': serializer.toJson<String?>(tips),
      'flavorTags': serializer.toJson<String>(flavorTags),
      'grind': serializer.toJson<String?>(grind),
      'retired': serializer.toJson<int>(retired),
      'seedVersion': serializer.toJson<int>(seedVersion),
      'source': serializer.toJson<String>(source),
    };
  }

  Drink copyWith({
    String? id,
    String? domain,
    String? categoryId,
    String? nameZh,
    Value<String?> nameEn = const Value.absent(),
    String? summary,
    String? intro,
    Value<double?> abvPercent = const Value.absent(),
    int? featured,
    Value<String?> imageAsset = const Value.absent(),
    Value<String?> tips = const Value.absent(),
    String? flavorTags,
    Value<String?> grind = const Value.absent(),
    int? retired,
    int? seedVersion,
    String? source,
  }) => Drink(
    id: id ?? this.id,
    domain: domain ?? this.domain,
    categoryId: categoryId ?? this.categoryId,
    nameZh: nameZh ?? this.nameZh,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    summary: summary ?? this.summary,
    intro: intro ?? this.intro,
    abvPercent: abvPercent.present ? abvPercent.value : this.abvPercent,
    featured: featured ?? this.featured,
    imageAsset: imageAsset.present ? imageAsset.value : this.imageAsset,
    tips: tips.present ? tips.value : this.tips,
    flavorTags: flavorTags ?? this.flavorTags,
    grind: grind.present ? grind.value : this.grind,
    retired: retired ?? this.retired,
    seedVersion: seedVersion ?? this.seedVersion,
    source: source ?? this.source,
  );
  Drink copyWithCompanion(DrinksCompanion data) {
    return Drink(
      id: data.id.present ? data.id.value : this.id,
      domain: data.domain.present ? data.domain.value : this.domain,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      nameZh: data.nameZh.present ? data.nameZh.value : this.nameZh,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      summary: data.summary.present ? data.summary.value : this.summary,
      intro: data.intro.present ? data.intro.value : this.intro,
      abvPercent: data.abvPercent.present
          ? data.abvPercent.value
          : this.abvPercent,
      featured: data.featured.present ? data.featured.value : this.featured,
      imageAsset: data.imageAsset.present
          ? data.imageAsset.value
          : this.imageAsset,
      tips: data.tips.present ? data.tips.value : this.tips,
      flavorTags: data.flavorTags.present
          ? data.flavorTags.value
          : this.flavorTags,
      grind: data.grind.present ? data.grind.value : this.grind,
      retired: data.retired.present ? data.retired.value : this.retired,
      seedVersion: data.seedVersion.present
          ? data.seedVersion.value
          : this.seedVersion,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Drink(')
          ..write('id: $id, ')
          ..write('domain: $domain, ')
          ..write('categoryId: $categoryId, ')
          ..write('nameZh: $nameZh, ')
          ..write('nameEn: $nameEn, ')
          ..write('summary: $summary, ')
          ..write('intro: $intro, ')
          ..write('abvPercent: $abvPercent, ')
          ..write('featured: $featured, ')
          ..write('imageAsset: $imageAsset, ')
          ..write('tips: $tips, ')
          ..write('flavorTags: $flavorTags, ')
          ..write('grind: $grind, ')
          ..write('retired: $retired, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    domain,
    categoryId,
    nameZh,
    nameEn,
    summary,
    intro,
    abvPercent,
    featured,
    imageAsset,
    tips,
    flavorTags,
    grind,
    retired,
    seedVersion,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Drink &&
          other.id == this.id &&
          other.domain == this.domain &&
          other.categoryId == this.categoryId &&
          other.nameZh == this.nameZh &&
          other.nameEn == this.nameEn &&
          other.summary == this.summary &&
          other.intro == this.intro &&
          other.abvPercent == this.abvPercent &&
          other.featured == this.featured &&
          other.imageAsset == this.imageAsset &&
          other.tips == this.tips &&
          other.flavorTags == this.flavorTags &&
          other.grind == this.grind &&
          other.retired == this.retired &&
          other.seedVersion == this.seedVersion &&
          other.source == this.source);
}

class DrinksCompanion extends UpdateCompanion<Drink> {
  final Value<String> id;
  final Value<String> domain;
  final Value<String> categoryId;
  final Value<String> nameZh;
  final Value<String?> nameEn;
  final Value<String> summary;
  final Value<String> intro;
  final Value<double?> abvPercent;
  final Value<int> featured;
  final Value<String?> imageAsset;
  final Value<String?> tips;
  final Value<String> flavorTags;
  final Value<String?> grind;
  final Value<int> retired;
  final Value<int> seedVersion;
  final Value<String> source;
  final Value<int> rowid;
  const DrinksCompanion({
    this.id = const Value.absent(),
    this.domain = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.nameZh = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.summary = const Value.absent(),
    this.intro = const Value.absent(),
    this.abvPercent = const Value.absent(),
    this.featured = const Value.absent(),
    this.imageAsset = const Value.absent(),
    this.tips = const Value.absent(),
    this.flavorTags = const Value.absent(),
    this.grind = const Value.absent(),
    this.retired = const Value.absent(),
    this.seedVersion = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrinksCompanion.insert({
    required String id,
    required String domain,
    required String categoryId,
    required String nameZh,
    this.nameEn = const Value.absent(),
    required String summary,
    required String intro,
    this.abvPercent = const Value.absent(),
    this.featured = const Value.absent(),
    this.imageAsset = const Value.absent(),
    this.tips = const Value.absent(),
    this.flavorTags = const Value.absent(),
    this.grind = const Value.absent(),
    this.retired = const Value.absent(),
    required int seedVersion,
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       domain = Value(domain),
       categoryId = Value(categoryId),
       nameZh = Value(nameZh),
       summary = Value(summary),
       intro = Value(intro),
       seedVersion = Value(seedVersion);
  static Insertable<Drink> custom({
    Expression<String>? id,
    Expression<String>? domain,
    Expression<String>? categoryId,
    Expression<String>? nameZh,
    Expression<String>? nameEn,
    Expression<String>? summary,
    Expression<String>? intro,
    Expression<double>? abvPercent,
    Expression<int>? featured,
    Expression<String>? imageAsset,
    Expression<String>? tips,
    Expression<String>? flavorTags,
    Expression<String>? grind,
    Expression<int>? retired,
    Expression<int>? seedVersion,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (domain != null) 'domain': domain,
      if (categoryId != null) 'category_id': categoryId,
      if (nameZh != null) 'name_zh': nameZh,
      if (nameEn != null) 'name_en': nameEn,
      if (summary != null) 'summary': summary,
      if (intro != null) 'intro': intro,
      if (abvPercent != null) 'abv_percent': abvPercent,
      if (featured != null) 'featured': featured,
      if (imageAsset != null) 'image_asset': imageAsset,
      if (tips != null) 'tips': tips,
      if (flavorTags != null) 'flavor_tags': flavorTags,
      if (grind != null) 'grind': grind,
      if (retired != null) 'retired': retired,
      if (seedVersion != null) 'seed_version': seedVersion,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrinksCompanion copyWith({
    Value<String>? id,
    Value<String>? domain,
    Value<String>? categoryId,
    Value<String>? nameZh,
    Value<String?>? nameEn,
    Value<String>? summary,
    Value<String>? intro,
    Value<double?>? abvPercent,
    Value<int>? featured,
    Value<String?>? imageAsset,
    Value<String?>? tips,
    Value<String>? flavorTags,
    Value<String?>? grind,
    Value<int>? retired,
    Value<int>? seedVersion,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return DrinksCompanion(
      id: id ?? this.id,
      domain: domain ?? this.domain,
      categoryId: categoryId ?? this.categoryId,
      nameZh: nameZh ?? this.nameZh,
      nameEn: nameEn ?? this.nameEn,
      summary: summary ?? this.summary,
      intro: intro ?? this.intro,
      abvPercent: abvPercent ?? this.abvPercent,
      featured: featured ?? this.featured,
      imageAsset: imageAsset ?? this.imageAsset,
      tips: tips ?? this.tips,
      flavorTags: flavorTags ?? this.flavorTags,
      grind: grind ?? this.grind,
      retired: retired ?? this.retired,
      seedVersion: seedVersion ?? this.seedVersion,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (nameZh.present) {
      map['name_zh'] = Variable<String>(nameZh.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (intro.present) {
      map['intro'] = Variable<String>(intro.value);
    }
    if (abvPercent.present) {
      map['abv_percent'] = Variable<double>(abvPercent.value);
    }
    if (featured.present) {
      map['featured'] = Variable<int>(featured.value);
    }
    if (imageAsset.present) {
      map['image_asset'] = Variable<String>(imageAsset.value);
    }
    if (tips.present) {
      map['tips'] = Variable<String>(tips.value);
    }
    if (flavorTags.present) {
      map['flavor_tags'] = Variable<String>(flavorTags.value);
    }
    if (grind.present) {
      map['grind'] = Variable<String>(grind.value);
    }
    if (retired.present) {
      map['retired'] = Variable<int>(retired.value);
    }
    if (seedVersion.present) {
      map['seed_version'] = Variable<int>(seedVersion.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrinksCompanion(')
          ..write('id: $id, ')
          ..write('domain: $domain, ')
          ..write('categoryId: $categoryId, ')
          ..write('nameZh: $nameZh, ')
          ..write('nameEn: $nameEn, ')
          ..write('summary: $summary, ')
          ..write('intro: $intro, ')
          ..write('abvPercent: $abvPercent, ')
          ..write('featured: $featured, ')
          ..write('imageAsset: $imageAsset, ')
          ..write('tips: $tips, ')
          ..write('flavorTags: $flavorTags, ')
          ..write('grind: $grind, ')
          ..write('retired: $retired, ')
          ..write('seedVersion: $seedVersion, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrinkIngredientsTable extends DrinkIngredients
    with TableInfo<$DrinkIngredientsTable, DrinkIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrinkIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ingredientIdMeta = const VerificationMeta(
    'ingredientId',
  );
  @override
  late final GeneratedColumn<String> ingredientId = GeneratedColumn<String>(
    'ingredient_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<double> amountMl = GeneratedColumn<double>(
    'amount_ml',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountLabelMeta = const VerificationMeta(
    'amountLabel',
  );
  @override
  late final GeneratedColumn<String> amountLabel = GeneratedColumn<String>(
    'amount_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _isBaseMeta = const VerificationMeta('isBase');
  @override
  late final GeneratedColumn<int> isBase = GeneratedColumn<int>(
    'is_base',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    drinkId,
    ingredientId,
    name,
    amountMl,
    amountLabel,
    sortOrder,
    isBase,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drink_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrinkIngredient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('ingredient_id')) {
      context.handle(
        _ingredientIdMeta,
        ingredientId.isAcceptableOrUnknown(
          data['ingredient_id']!,
          _ingredientIdMeta,
        ),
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
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    }
    if (data.containsKey('amount_label')) {
      context.handle(
        _amountLabelMeta,
        amountLabel.isAcceptableOrUnknown(
          data['amount_label']!,
          _amountLabelMeta,
        ),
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
    if (data.containsKey('is_base')) {
      context.handle(
        _isBaseMeta,
        isBase.isAcceptableOrUnknown(data['is_base']!, _isBaseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId, sortOrder};
  @override
  DrinkIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrinkIngredient(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      ingredientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredient_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount_ml'],
      ),
      amountLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_label'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isBase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_base'],
      )!,
    );
  }

  @override
  $DrinkIngredientsTable createAlias(String alias) {
    return $DrinkIngredientsTable(attachedDatabase, alias);
  }
}

class DrinkIngredient extends DataClass implements Insertable<DrinkIngredient> {
  final String drinkId;
  final String? ingredientId;
  final String name;
  final double? amountMl;
  final String? amountLabel;
  final int sortOrder;
  final int isBase;
  const DrinkIngredient({
    required this.drinkId,
    this.ingredientId,
    required this.name,
    this.amountMl,
    this.amountLabel,
    required this.sortOrder,
    required this.isBase,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    if (!nullToAbsent || ingredientId != null) {
      map['ingredient_id'] = Variable<String>(ingredientId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || amountMl != null) {
      map['amount_ml'] = Variable<double>(amountMl);
    }
    if (!nullToAbsent || amountLabel != null) {
      map['amount_label'] = Variable<String>(amountLabel);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_base'] = Variable<int>(isBase);
    return map;
  }

  DrinkIngredientsCompanion toCompanion(bool nullToAbsent) {
    return DrinkIngredientsCompanion(
      drinkId: Value(drinkId),
      ingredientId: ingredientId == null && nullToAbsent
          ? const Value.absent()
          : Value(ingredientId),
      name: Value(name),
      amountMl: amountMl == null && nullToAbsent
          ? const Value.absent()
          : Value(amountMl),
      amountLabel: amountLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(amountLabel),
      sortOrder: Value(sortOrder),
      isBase: Value(isBase),
    );
  }

  factory DrinkIngredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrinkIngredient(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      ingredientId: serializer.fromJson<String?>(json['ingredientId']),
      name: serializer.fromJson<String>(json['name']),
      amountMl: serializer.fromJson<double?>(json['amountMl']),
      amountLabel: serializer.fromJson<String?>(json['amountLabel']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isBase: serializer.fromJson<int>(json['isBase']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'ingredientId': serializer.toJson<String?>(ingredientId),
      'name': serializer.toJson<String>(name),
      'amountMl': serializer.toJson<double?>(amountMl),
      'amountLabel': serializer.toJson<String?>(amountLabel),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isBase': serializer.toJson<int>(isBase),
    };
  }

  DrinkIngredient copyWith({
    String? drinkId,
    Value<String?> ingredientId = const Value.absent(),
    String? name,
    Value<double?> amountMl = const Value.absent(),
    Value<String?> amountLabel = const Value.absent(),
    int? sortOrder,
    int? isBase,
  }) => DrinkIngredient(
    drinkId: drinkId ?? this.drinkId,
    ingredientId: ingredientId.present ? ingredientId.value : this.ingredientId,
    name: name ?? this.name,
    amountMl: amountMl.present ? amountMl.value : this.amountMl,
    amountLabel: amountLabel.present ? amountLabel.value : this.amountLabel,
    sortOrder: sortOrder ?? this.sortOrder,
    isBase: isBase ?? this.isBase,
  );
  DrinkIngredient copyWithCompanion(DrinkIngredientsCompanion data) {
    return DrinkIngredient(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      ingredientId: data.ingredientId.present
          ? data.ingredientId.value
          : this.ingredientId,
      name: data.name.present ? data.name.value : this.name,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
      amountLabel: data.amountLabel.present
          ? data.amountLabel.value
          : this.amountLabel,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isBase: data.isBase.present ? data.isBase.value : this.isBase,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrinkIngredient(')
          ..write('drinkId: $drinkId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('name: $name, ')
          ..write('amountMl: $amountMl, ')
          ..write('amountLabel: $amountLabel, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isBase: $isBase')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    drinkId,
    ingredientId,
    name,
    amountMl,
    amountLabel,
    sortOrder,
    isBase,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrinkIngredient &&
          other.drinkId == this.drinkId &&
          other.ingredientId == this.ingredientId &&
          other.name == this.name &&
          other.amountMl == this.amountMl &&
          other.amountLabel == this.amountLabel &&
          other.sortOrder == this.sortOrder &&
          other.isBase == this.isBase);
}

class DrinkIngredientsCompanion extends UpdateCompanion<DrinkIngredient> {
  final Value<String> drinkId;
  final Value<String?> ingredientId;
  final Value<String> name;
  final Value<double?> amountMl;
  final Value<String?> amountLabel;
  final Value<int> sortOrder;
  final Value<int> isBase;
  final Value<int> rowid;
  const DrinkIngredientsCompanion({
    this.drinkId = const Value.absent(),
    this.ingredientId = const Value.absent(),
    this.name = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.amountLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isBase = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrinkIngredientsCompanion.insert({
    required String drinkId,
    this.ingredientId = const Value.absent(),
    required String name,
    this.amountMl = const Value.absent(),
    this.amountLabel = const Value.absent(),
    required int sortOrder,
    this.isBase = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<DrinkIngredient> custom({
    Expression<String>? drinkId,
    Expression<String>? ingredientId,
    Expression<String>? name,
    Expression<double>? amountMl,
    Expression<String>? amountLabel,
    Expression<int>? sortOrder,
    Expression<int>? isBase,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (ingredientId != null) 'ingredient_id': ingredientId,
      if (name != null) 'name': name,
      if (amountMl != null) 'amount_ml': amountMl,
      if (amountLabel != null) 'amount_label': amountLabel,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isBase != null) 'is_base': isBase,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrinkIngredientsCompanion copyWith({
    Value<String>? drinkId,
    Value<String?>? ingredientId,
    Value<String>? name,
    Value<double?>? amountMl,
    Value<String?>? amountLabel,
    Value<int>? sortOrder,
    Value<int>? isBase,
    Value<int>? rowid,
  }) {
    return DrinkIngredientsCompanion(
      drinkId: drinkId ?? this.drinkId,
      ingredientId: ingredientId ?? this.ingredientId,
      name: name ?? this.name,
      amountMl: amountMl ?? this.amountMl,
      amountLabel: amountLabel ?? this.amountLabel,
      sortOrder: sortOrder ?? this.sortOrder,
      isBase: isBase ?? this.isBase,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (ingredientId.present) {
      map['ingredient_id'] = Variable<String>(ingredientId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<double>(amountMl.value);
    }
    if (amountLabel.present) {
      map['amount_label'] = Variable<String>(amountLabel.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isBase.present) {
      map['is_base'] = Variable<int>(isBase.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrinkIngredientsCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('ingredientId: $ingredientId, ')
          ..write('name: $name, ')
          ..write('amountMl: $amountMl, ')
          ..write('amountLabel: $amountLabel, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isBase: $isBase, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrinkStepsTable extends DrinkSteps
    with TableInfo<$DrinkStepsTable, DrinkStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrinkStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [drinkId, sortOrder, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drink_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrinkStep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId, sortOrder};
  @override
  DrinkStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrinkStep(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $DrinkStepsTable createAlias(String alias) {
    return $DrinkStepsTable(attachedDatabase, alias);
  }
}

class DrinkStep extends DataClass implements Insertable<DrinkStep> {
  final String drinkId;
  final int sortOrder;
  final String body;
  const DrinkStep({
    required this.drinkId,
    required this.sortOrder,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['body'] = Variable<String>(body);
    return map;
  }

  DrinkStepsCompanion toCompanion(bool nullToAbsent) {
    return DrinkStepsCompanion(
      drinkId: Value(drinkId),
      sortOrder: Value(sortOrder),
      body: Value(body),
    );
  }

  factory DrinkStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrinkStep(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'body': serializer.toJson<String>(body),
    };
  }

  DrinkStep copyWith({String? drinkId, int? sortOrder, String? body}) =>
      DrinkStep(
        drinkId: drinkId ?? this.drinkId,
        sortOrder: sortOrder ?? this.sortOrder,
        body: body ?? this.body,
      );
  DrinkStep copyWithCompanion(DrinkStepsCompanion data) {
    return DrinkStep(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrinkStep(')
          ..write('drinkId: $drinkId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drinkId, sortOrder, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrinkStep &&
          other.drinkId == this.drinkId &&
          other.sortOrder == this.sortOrder &&
          other.body == this.body);
}

class DrinkStepsCompanion extends UpdateCompanion<DrinkStep> {
  final Value<String> drinkId;
  final Value<int> sortOrder;
  final Value<String> body;
  final Value<int> rowid;
  const DrinkStepsCompanion({
    this.drinkId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrinkStepsCompanion.insert({
    required String drinkId,
    required int sortOrder,
    required String body,
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       sortOrder = Value(sortOrder),
       body = Value(body);
  static Insertable<DrinkStep> custom({
    Expression<String>? drinkId,
    Expression<int>? sortOrder,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrinkStepsCompanion copyWith({
    Value<String>? drinkId,
    Value<int>? sortOrder,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return DrinkStepsCompanion(
      drinkId: drinkId ?? this.drinkId,
      sortOrder: sortOrder ?? this.sortOrder,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrinkStepsCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FlavorNotesTable extends FlavorNotes
    with TableInfo<$FlavorNotesTable, FlavorNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlavorNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _axisMeta = const VerificationMeta('axis');
  @override
  late final GeneratedColumn<String> axis = GeneratedColumn<String>(
    'axis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    drinkId,
    axis,
    label,
    value,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flavor_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FlavorNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('axis')) {
      context.handle(
        _axisMeta,
        axis.isAcceptableOrUnknown(data['axis']!, _axisMeta),
      );
    } else if (isInserting) {
      context.missing(_axisMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId, axis};
  @override
  FlavorNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlavorNote(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      axis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}axis'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $FlavorNotesTable createAlias(String alias) {
    return $FlavorNotesTable(attachedDatabase, alias);
  }
}

class FlavorNote extends DataClass implements Insertable<FlavorNote> {
  final String drinkId;
  final String axis;
  final String label;
  final int value;
  final int sortOrder;
  const FlavorNote({
    required this.drinkId,
    required this.axis,
    required this.label,
    required this.value,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    map['axis'] = Variable<String>(axis);
    map['label'] = Variable<String>(label);
    map['value'] = Variable<int>(value);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  FlavorNotesCompanion toCompanion(bool nullToAbsent) {
    return FlavorNotesCompanion(
      drinkId: Value(drinkId),
      axis: Value(axis),
      label: Value(label),
      value: Value(value),
      sortOrder: Value(sortOrder),
    );
  }

  factory FlavorNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlavorNote(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      axis: serializer.fromJson<String>(json['axis']),
      label: serializer.fromJson<String>(json['label']),
      value: serializer.fromJson<int>(json['value']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'axis': serializer.toJson<String>(axis),
      'label': serializer.toJson<String>(label),
      'value': serializer.toJson<int>(value),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  FlavorNote copyWith({
    String? drinkId,
    String? axis,
    String? label,
    int? value,
    int? sortOrder,
  }) => FlavorNote(
    drinkId: drinkId ?? this.drinkId,
    axis: axis ?? this.axis,
    label: label ?? this.label,
    value: value ?? this.value,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  FlavorNote copyWithCompanion(FlavorNotesCompanion data) {
    return FlavorNote(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      axis: data.axis.present ? data.axis.value : this.axis,
      label: data.label.present ? data.label.value : this.label,
      value: data.value.present ? data.value.value : this.value,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlavorNote(')
          ..write('drinkId: $drinkId, ')
          ..write('axis: $axis, ')
          ..write('label: $label, ')
          ..write('value: $value, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drinkId, axis, label, value, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlavorNote &&
          other.drinkId == this.drinkId &&
          other.axis == this.axis &&
          other.label == this.label &&
          other.value == this.value &&
          other.sortOrder == this.sortOrder);
}

class FlavorNotesCompanion extends UpdateCompanion<FlavorNote> {
  final Value<String> drinkId;
  final Value<String> axis;
  final Value<String> label;
  final Value<int> value;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const FlavorNotesCompanion({
    this.drinkId = const Value.absent(),
    this.axis = const Value.absent(),
    this.label = const Value.absent(),
    this.value = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FlavorNotesCompanion.insert({
    required String drinkId,
    required String axis,
    required String label,
    required int value,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       axis = Value(axis),
       label = Value(label),
       value = Value(value),
       sortOrder = Value(sortOrder);
  static Insertable<FlavorNote> custom({
    Expression<String>? drinkId,
    Expression<String>? axis,
    Expression<String>? label,
    Expression<int>? value,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (axis != null) 'axis': axis,
      if (label != null) 'label': label,
      if (value != null) 'value': value,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FlavorNotesCompanion copyWith({
    Value<String>? drinkId,
    Value<String>? axis,
    Value<String>? label,
    Value<int>? value,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return FlavorNotesCompanion(
      drinkId: drinkId ?? this.drinkId,
      axis: axis ?? this.axis,
      label: label ?? this.label,
      value: value ?? this.value,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (axis.present) {
      map['axis'] = Variable<String>(axis.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlavorNotesCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('axis: $axis, ')
          ..write('label: $label, ')
          ..write('value: $value, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [drinkId, createdAt];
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
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId};
  @override
  Favorite map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Favorite(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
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
  final String drinkId;
  final int createdAt;
  const Favorite({required this.drinkId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  FavoritesCompanion toCompanion(bool nullToAbsent) {
    return FavoritesCompanion(
      drinkId: Value(drinkId),
      createdAt: Value(createdAt),
    );
  }

  factory Favorite.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Favorite(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Favorite copyWith({String? drinkId, int? createdAt}) => Favorite(
    drinkId: drinkId ?? this.drinkId,
    createdAt: createdAt ?? this.createdAt,
  );
  Favorite copyWithCompanion(FavoritesCompanion data) {
    return Favorite(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Favorite(')
          ..write('drinkId: $drinkId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drinkId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Favorite &&
          other.drinkId == this.drinkId &&
          other.createdAt == this.createdAt);
}

class FavoritesCompanion extends UpdateCompanion<Favorite> {
  final Value<String> drinkId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const FavoritesCompanion({
    this.drinkId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FavoritesCompanion.insert({
    required String drinkId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       createdAt = Value(createdAt);
  static Insertable<Favorite> custom({
    Expression<String>? drinkId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FavoritesCompanion copyWith({
    Value<String>? drinkId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return FavoritesCompanion(
      drinkId: drinkId ?? this.drinkId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoritesCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MenuItemsTable extends MenuItems
    with TableInfo<$MenuItemsTable, MenuItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MenuItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
    'price',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    drinkId,
    domain,
    sortOrder,
    createdAt,
    price,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'menu_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MenuItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    } else if (isInserting) {
      context.missing(_domainMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId};
  @override
  MenuItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MenuItem(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price'],
      ),
    );
  }

  @override
  $MenuItemsTable createAlias(String alias) {
    return $MenuItemsTable(attachedDatabase, alias);
  }
}

class MenuItem extends DataClass implements Insertable<MenuItem> {
  final String drinkId;
  final String domain;
  final int sortOrder;
  final int createdAt;
  final String? price;
  const MenuItem({
    required this.drinkId,
    required this.domain,
    required this.sortOrder,
    required this.createdAt,
    this.price,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    map['domain'] = Variable<String>(domain);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || price != null) {
      map['price'] = Variable<String>(price);
    }
    return map;
  }

  MenuItemsCompanion toCompanion(bool nullToAbsent) {
    return MenuItemsCompanion(
      drinkId: Value(drinkId),
      domain: Value(domain),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      price: price == null && nullToAbsent
          ? const Value.absent()
          : Value(price),
    );
  }

  factory MenuItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MenuItem(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      domain: serializer.fromJson<String>(json['domain']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      price: serializer.fromJson<String?>(json['price']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'domain': serializer.toJson<String>(domain),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'price': serializer.toJson<String?>(price),
    };
  }

  MenuItem copyWith({
    String? drinkId,
    String? domain,
    int? sortOrder,
    int? createdAt,
    Value<String?> price = const Value.absent(),
  }) => MenuItem(
    drinkId: drinkId ?? this.drinkId,
    domain: domain ?? this.domain,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    price: price.present ? price.value : this.price,
  );
  MenuItem copyWithCompanion(MenuItemsCompanion data) {
    return MenuItem(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      domain: data.domain.present ? data.domain.value : this.domain,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      price: data.price.present ? data.price.value : this.price,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MenuItem(')
          ..write('drinkId: $drinkId, ')
          ..write('domain: $domain, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('price: $price')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drinkId, domain, sortOrder, createdAt, price);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MenuItem &&
          other.drinkId == this.drinkId &&
          other.domain == this.domain &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.price == this.price);
}

class MenuItemsCompanion extends UpdateCompanion<MenuItem> {
  final Value<String> drinkId;
  final Value<String> domain;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<String?> price;
  final Value<int> rowid;
  const MenuItemsCompanion({
    this.drinkId = const Value.absent(),
    this.domain = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MenuItemsCompanion.insert({
    required String drinkId,
    required String domain,
    required int sortOrder,
    required int createdAt,
    this.price = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       domain = Value(domain),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt);
  static Insertable<MenuItem> custom({
    Expression<String>? drinkId,
    Expression<String>? domain,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<String>? price,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (domain != null) 'domain': domain,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (price != null) 'price': price,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MenuItemsCompanion copyWith({
    Value<String>? drinkId,
    Value<String>? domain,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<String?>? price,
    Value<int>? rowid,
  }) {
    return MenuItemsCompanion(
      drinkId: drinkId ?? this.drinkId,
      domain: domain ?? this.domain,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      price: price ?? this.price,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MenuItemsCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('domain: $domain, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('price: $price, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrinkViewsTable extends DrinkViews
    with TableInfo<$DrinkViewsTable, DrinkView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrinkViewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _drinkIdMeta = const VerificationMeta(
    'drinkId',
  );
  @override
  late final GeneratedColumn<String> drinkId = GeneratedColumn<String>(
    'drink_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewedAtMeta = const VerificationMeta(
    'viewedAt',
  );
  @override
  late final GeneratedColumn<int> viewedAt = GeneratedColumn<int>(
    'viewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [drinkId, viewedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drink_views';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrinkView> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('drink_id')) {
      context.handle(
        _drinkIdMeta,
        drinkId.isAcceptableOrUnknown(data['drink_id']!, _drinkIdMeta),
      );
    } else if (isInserting) {
      context.missing(_drinkIdMeta);
    }
    if (data.containsKey('viewed_at')) {
      context.handle(
        _viewedAtMeta,
        viewedAt.isAcceptableOrUnknown(data['viewed_at']!, _viewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_viewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {drinkId};
  @override
  DrinkView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrinkView(
      drinkId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_id'],
      )!,
      viewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}viewed_at'],
      )!,
    );
  }

  @override
  $DrinkViewsTable createAlias(String alias) {
    return $DrinkViewsTable(attachedDatabase, alias);
  }
}

class DrinkView extends DataClass implements Insertable<DrinkView> {
  final String drinkId;
  final int viewedAt;
  const DrinkView({required this.drinkId, required this.viewedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['drink_id'] = Variable<String>(drinkId);
    map['viewed_at'] = Variable<int>(viewedAt);
    return map;
  }

  DrinkViewsCompanion toCompanion(bool nullToAbsent) {
    return DrinkViewsCompanion(
      drinkId: Value(drinkId),
      viewedAt: Value(viewedAt),
    );
  }

  factory DrinkView.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrinkView(
      drinkId: serializer.fromJson<String>(json['drinkId']),
      viewedAt: serializer.fromJson<int>(json['viewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'drinkId': serializer.toJson<String>(drinkId),
      'viewedAt': serializer.toJson<int>(viewedAt),
    };
  }

  DrinkView copyWith({String? drinkId, int? viewedAt}) => DrinkView(
    drinkId: drinkId ?? this.drinkId,
    viewedAt: viewedAt ?? this.viewedAt,
  );
  DrinkView copyWithCompanion(DrinkViewsCompanion data) {
    return DrinkView(
      drinkId: data.drinkId.present ? data.drinkId.value : this.drinkId,
      viewedAt: data.viewedAt.present ? data.viewedAt.value : this.viewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrinkView(')
          ..write('drinkId: $drinkId, ')
          ..write('viewedAt: $viewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(drinkId, viewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrinkView &&
          other.drinkId == this.drinkId &&
          other.viewedAt == this.viewedAt);
}

class DrinkViewsCompanion extends UpdateCompanion<DrinkView> {
  final Value<String> drinkId;
  final Value<int> viewedAt;
  final Value<int> rowid;
  const DrinkViewsCompanion({
    this.drinkId = const Value.absent(),
    this.viewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrinkViewsCompanion.insert({
    required String drinkId,
    required int viewedAt,
    this.rowid = const Value.absent(),
  }) : drinkId = Value(drinkId),
       viewedAt = Value(viewedAt);
  static Insertable<DrinkView> custom({
    Expression<String>? drinkId,
    Expression<int>? viewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (drinkId != null) 'drink_id': drinkId,
      if (viewedAt != null) 'viewed_at': viewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrinkViewsCompanion copyWith({
    Value<String>? drinkId,
    Value<int>? viewedAt,
    Value<int>? rowid,
  }) {
    return DrinkViewsCompanion(
      drinkId: drinkId ?? this.drinkId,
      viewedAt: viewedAt ?? this.viewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (drinkId.present) {
      map['drink_id'] = Variable<String>(drinkId.value);
    }
    if (viewedAt.present) {
      map['viewed_at'] = Variable<int>(viewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrinkViewsCompanion(')
          ..write('drinkId: $drinkId, ')
          ..write('viewedAt: $viewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsRowsTable extends AppSettingsRows
    with TableInfo<$AppSettingsRowsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainModeMeta = const VerificationMeta(
    'domainMode',
  );
  @override
  late final GeneratedColumn<String> domainMode = GeneratedColumn<String>(
    'domain_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayStartMinutesMeta = const VerificationMeta(
    'dayStartMinutes',
  );
  @override
  late final GeneratedColumn<int> dayStartMinutes = GeneratedColumn<int>(
    'day_start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nightStartMinutesMeta = const VerificationMeta(
    'nightStartMinutes',
  );
  @override
  late final GeneratedColumn<int> nightStartMinutes = GeneratedColumn<int>(
    'night_start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeUnitMeta = const VerificationMeta(
    'volumeUnit',
  );
  @override
  late final GeneratedColumn<String> volumeUnit = GeneratedColumn<String>(
    'volume_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifyDomainSwitchMeta =
      const VerificationMeta('notifyDomainSwitch');
  @override
  late final GeneratedColumn<int> notifyDomainSwitch = GeneratedColumn<int>(
    'notify_domain_switch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atlasColumnsMeta = const VerificationMeta(
    'atlasColumns',
  );
  @override
  late final GeneratedColumn<int> atlasColumns = GeneratedColumn<int>(
    'atlas_columns',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _priceCurrencyMeta = const VerificationMeta(
    'priceCurrency',
  );
  @override
  late final GeneratedColumn<String> priceCurrency = GeneratedColumn<String>(
    'price_currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cny'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeMode,
    domainMode,
    dayStartMinutes,
    nightStartMinutes,
    volumeUnit,
    notifyDomainSwitch,
    atlasColumns,
    priceCurrency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeModeMeta);
    }
    if (data.containsKey('domain_mode')) {
      context.handle(
        _domainModeMeta,
        domainMode.isAcceptableOrUnknown(data['domain_mode']!, _domainModeMeta),
      );
    } else if (isInserting) {
      context.missing(_domainModeMeta);
    }
    if (data.containsKey('day_start_minutes')) {
      context.handle(
        _dayStartMinutesMeta,
        dayStartMinutes.isAcceptableOrUnknown(
          data['day_start_minutes']!,
          _dayStartMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayStartMinutesMeta);
    }
    if (data.containsKey('night_start_minutes')) {
      context.handle(
        _nightStartMinutesMeta,
        nightStartMinutes.isAcceptableOrUnknown(
          data['night_start_minutes']!,
          _nightStartMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nightStartMinutesMeta);
    }
    if (data.containsKey('volume_unit')) {
      context.handle(
        _volumeUnitMeta,
        volumeUnit.isAcceptableOrUnknown(data['volume_unit']!, _volumeUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeUnitMeta);
    }
    if (data.containsKey('notify_domain_switch')) {
      context.handle(
        _notifyDomainSwitchMeta,
        notifyDomainSwitch.isAcceptableOrUnknown(
          data['notify_domain_switch']!,
          _notifyDomainSwitchMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notifyDomainSwitchMeta);
    }
    if (data.containsKey('atlas_columns')) {
      context.handle(
        _atlasColumnsMeta,
        atlasColumns.isAcceptableOrUnknown(
          data['atlas_columns']!,
          _atlasColumnsMeta,
        ),
      );
    }
    if (data.containsKey('price_currency')) {
      context.handle(
        _priceCurrencyMeta,
        priceCurrency.isAcceptableOrUnknown(
          data['price_currency']!,
          _priceCurrencyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      domainMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain_mode'],
      )!,
      dayStartMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_start_minutes'],
      )!,
      nightStartMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}night_start_minutes'],
      )!,
      volumeUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume_unit'],
      )!,
      notifyDomainSwitch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_domain_switch'],
      )!,
      atlasColumns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}atlas_columns'],
      )!,
      priceCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_currency'],
      )!,
    );
  }

  @override
  $AppSettingsRowsTable createAlias(String alias) {
    return $AppSettingsRowsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String themeMode;
  final String domainMode;
  final int dayStartMinutes;
  final int nightStartMinutes;
  final String volumeUnit;
  final int notifyDomainSwitch;
  final int atlasColumns;
  final String priceCurrency;
  const AppSettingsRow({
    required this.id,
    required this.themeMode,
    required this.domainMode,
    required this.dayStartMinutes,
    required this.nightStartMinutes,
    required this.volumeUnit,
    required this.notifyDomainSwitch,
    required this.atlasColumns,
    required this.priceCurrency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_mode'] = Variable<String>(themeMode);
    map['domain_mode'] = Variable<String>(domainMode);
    map['day_start_minutes'] = Variable<int>(dayStartMinutes);
    map['night_start_minutes'] = Variable<int>(nightStartMinutes);
    map['volume_unit'] = Variable<String>(volumeUnit);
    map['notify_domain_switch'] = Variable<int>(notifyDomainSwitch);
    map['atlas_columns'] = Variable<int>(atlasColumns);
    map['price_currency'] = Variable<String>(priceCurrency);
    return map;
  }

  AppSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsRowsCompanion(
      id: Value(id),
      themeMode: Value(themeMode),
      domainMode: Value(domainMode),
      dayStartMinutes: Value(dayStartMinutes),
      nightStartMinutes: Value(nightStartMinutes),
      volumeUnit: Value(volumeUnit),
      notifyDomainSwitch: Value(notifyDomainSwitch),
      atlasColumns: Value(atlasColumns),
      priceCurrency: Value(priceCurrency),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      domainMode: serializer.fromJson<String>(json['domainMode']),
      dayStartMinutes: serializer.fromJson<int>(json['dayStartMinutes']),
      nightStartMinutes: serializer.fromJson<int>(json['nightStartMinutes']),
      volumeUnit: serializer.fromJson<String>(json['volumeUnit']),
      notifyDomainSwitch: serializer.fromJson<int>(json['notifyDomainSwitch']),
      atlasColumns: serializer.fromJson<int>(json['atlasColumns']),
      priceCurrency: serializer.fromJson<String>(json['priceCurrency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeMode': serializer.toJson<String>(themeMode),
      'domainMode': serializer.toJson<String>(domainMode),
      'dayStartMinutes': serializer.toJson<int>(dayStartMinutes),
      'nightStartMinutes': serializer.toJson<int>(nightStartMinutes),
      'volumeUnit': serializer.toJson<String>(volumeUnit),
      'notifyDomainSwitch': serializer.toJson<int>(notifyDomainSwitch),
      'atlasColumns': serializer.toJson<int>(atlasColumns),
      'priceCurrency': serializer.toJson<String>(priceCurrency),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? themeMode,
    String? domainMode,
    int? dayStartMinutes,
    int? nightStartMinutes,
    String? volumeUnit,
    int? notifyDomainSwitch,
    int? atlasColumns,
    String? priceCurrency,
  }) => AppSettingsRow(
    id: id ?? this.id,
    themeMode: themeMode ?? this.themeMode,
    domainMode: domainMode ?? this.domainMode,
    dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
    nightStartMinutes: nightStartMinutes ?? this.nightStartMinutes,
    volumeUnit: volumeUnit ?? this.volumeUnit,
    notifyDomainSwitch: notifyDomainSwitch ?? this.notifyDomainSwitch,
    atlasColumns: atlasColumns ?? this.atlasColumns,
    priceCurrency: priceCurrency ?? this.priceCurrency,
  );
  AppSettingsRow copyWithCompanion(AppSettingsRowsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      domainMode: data.domainMode.present
          ? data.domainMode.value
          : this.domainMode,
      dayStartMinutes: data.dayStartMinutes.present
          ? data.dayStartMinutes.value
          : this.dayStartMinutes,
      nightStartMinutes: data.nightStartMinutes.present
          ? data.nightStartMinutes.value
          : this.nightStartMinutes,
      volumeUnit: data.volumeUnit.present
          ? data.volumeUnit.value
          : this.volumeUnit,
      notifyDomainSwitch: data.notifyDomainSwitch.present
          ? data.notifyDomainSwitch.value
          : this.notifyDomainSwitch,
      atlasColumns: data.atlasColumns.present
          ? data.atlasColumns.value
          : this.atlasColumns,
      priceCurrency: data.priceCurrency.present
          ? data.priceCurrency.value
          : this.priceCurrency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('domainMode: $domainMode, ')
          ..write('dayStartMinutes: $dayStartMinutes, ')
          ..write('nightStartMinutes: $nightStartMinutes, ')
          ..write('volumeUnit: $volumeUnit, ')
          ..write('notifyDomainSwitch: $notifyDomainSwitch, ')
          ..write('atlasColumns: $atlasColumns, ')
          ..write('priceCurrency: $priceCurrency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeMode,
    domainMode,
    dayStartMinutes,
    nightStartMinutes,
    volumeUnit,
    notifyDomainSwitch,
    atlasColumns,
    priceCurrency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.themeMode == this.themeMode &&
          other.domainMode == this.domainMode &&
          other.dayStartMinutes == this.dayStartMinutes &&
          other.nightStartMinutes == this.nightStartMinutes &&
          other.volumeUnit == this.volumeUnit &&
          other.notifyDomainSwitch == this.notifyDomainSwitch &&
          other.atlasColumns == this.atlasColumns &&
          other.priceCurrency == this.priceCurrency);
}

class AppSettingsRowsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> themeMode;
  final Value<String> domainMode;
  final Value<int> dayStartMinutes;
  final Value<int> nightStartMinutes;
  final Value<String> volumeUnit;
  final Value<int> notifyDomainSwitch;
  final Value<int> atlasColumns;
  final Value<String> priceCurrency;
  const AppSettingsRowsCompanion({
    this.id = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.domainMode = const Value.absent(),
    this.dayStartMinutes = const Value.absent(),
    this.nightStartMinutes = const Value.absent(),
    this.volumeUnit = const Value.absent(),
    this.notifyDomainSwitch = const Value.absent(),
    this.atlasColumns = const Value.absent(),
    this.priceCurrency = const Value.absent(),
  });
  AppSettingsRowsCompanion.insert({
    this.id = const Value.absent(),
    required String themeMode,
    required String domainMode,
    required int dayStartMinutes,
    required int nightStartMinutes,
    required String volumeUnit,
    required int notifyDomainSwitch,
    this.atlasColumns = const Value.absent(),
    this.priceCurrency = const Value.absent(),
  }) : themeMode = Value(themeMode),
       domainMode = Value(domainMode),
       dayStartMinutes = Value(dayStartMinutes),
       nightStartMinutes = Value(nightStartMinutes),
       volumeUnit = Value(volumeUnit),
       notifyDomainSwitch = Value(notifyDomainSwitch);
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? themeMode,
    Expression<String>? domainMode,
    Expression<int>? dayStartMinutes,
    Expression<int>? nightStartMinutes,
    Expression<String>? volumeUnit,
    Expression<int>? notifyDomainSwitch,
    Expression<int>? atlasColumns,
    Expression<String>? priceCurrency,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeMode != null) 'theme_mode': themeMode,
      if (domainMode != null) 'domain_mode': domainMode,
      if (dayStartMinutes != null) 'day_start_minutes': dayStartMinutes,
      if (nightStartMinutes != null) 'night_start_minutes': nightStartMinutes,
      if (volumeUnit != null) 'volume_unit': volumeUnit,
      if (notifyDomainSwitch != null)
        'notify_domain_switch': notifyDomainSwitch,
      if (atlasColumns != null) 'atlas_columns': atlasColumns,
      if (priceCurrency != null) 'price_currency': priceCurrency,
    });
  }

  AppSettingsRowsCompanion copyWith({
    Value<int>? id,
    Value<String>? themeMode,
    Value<String>? domainMode,
    Value<int>? dayStartMinutes,
    Value<int>? nightStartMinutes,
    Value<String>? volumeUnit,
    Value<int>? notifyDomainSwitch,
    Value<int>? atlasColumns,
    Value<String>? priceCurrency,
  }) {
    return AppSettingsRowsCompanion(
      id: id ?? this.id,
      themeMode: themeMode ?? this.themeMode,
      domainMode: domainMode ?? this.domainMode,
      dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
      nightStartMinutes: nightStartMinutes ?? this.nightStartMinutes,
      volumeUnit: volumeUnit ?? this.volumeUnit,
      notifyDomainSwitch: notifyDomainSwitch ?? this.notifyDomainSwitch,
      atlasColumns: atlasColumns ?? this.atlasColumns,
      priceCurrency: priceCurrency ?? this.priceCurrency,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (domainMode.present) {
      map['domain_mode'] = Variable<String>(domainMode.value);
    }
    if (dayStartMinutes.present) {
      map['day_start_minutes'] = Variable<int>(dayStartMinutes.value);
    }
    if (nightStartMinutes.present) {
      map['night_start_minutes'] = Variable<int>(nightStartMinutes.value);
    }
    if (volumeUnit.present) {
      map['volume_unit'] = Variable<String>(volumeUnit.value);
    }
    if (notifyDomainSwitch.present) {
      map['notify_domain_switch'] = Variable<int>(notifyDomainSwitch.value);
    }
    if (atlasColumns.present) {
      map['atlas_columns'] = Variable<int>(atlasColumns.value);
    }
    if (priceCurrency.present) {
      map['price_currency'] = Variable<String>(priceCurrency.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRowsCompanion(')
          ..write('id: $id, ')
          ..write('themeMode: $themeMode, ')
          ..write('domainMode: $domainMode, ')
          ..write('dayStartMinutes: $dayStartMinutes, ')
          ..write('nightStartMinutes: $nightStartMinutes, ')
          ..write('volumeUnit: $volumeUnit, ')
          ..write('notifyDomainSwitch: $notifyDomainSwitch, ')
          ..write('atlasColumns: $atlasColumns, ')
          ..write('priceCurrency: $priceCurrency')
          ..write(')'))
        .toString();
  }
}

class $SeedMetaTable extends SeedMeta
    with TableInfo<$SeedMetaTable, SeedMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeedMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catalogVersionMeta = const VerificationMeta(
    'catalogVersion',
  );
  @override
  late final GeneratedColumn<int> catalogVersion = GeneratedColumn<int>(
    'catalog_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<int> importedAt = GeneratedColumn<int>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, catalogVersion, importedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seed_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeedMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('catalog_version')) {
      context.handle(
        _catalogVersionMeta,
        catalogVersion.isAcceptableOrUnknown(
          data['catalog_version']!,
          _catalogVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogVersionMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeedMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeedMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      catalogVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}catalog_version'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at'],
      )!,
    );
  }

  @override
  $SeedMetaTable createAlias(String alias) {
    return $SeedMetaTable(attachedDatabase, alias);
  }
}

class SeedMetaData extends DataClass implements Insertable<SeedMetaData> {
  final int id;
  final int catalogVersion;
  final int importedAt;
  const SeedMetaData({
    required this.id,
    required this.catalogVersion,
    required this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['catalog_version'] = Variable<int>(catalogVersion);
    map['imported_at'] = Variable<int>(importedAt);
    return map;
  }

  SeedMetaCompanion toCompanion(bool nullToAbsent) {
    return SeedMetaCompanion(
      id: Value(id),
      catalogVersion: Value(catalogVersion),
      importedAt: Value(importedAt),
    );
  }

  factory SeedMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeedMetaData(
      id: serializer.fromJson<int>(json['id']),
      catalogVersion: serializer.fromJson<int>(json['catalogVersion']),
      importedAt: serializer.fromJson<int>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'catalogVersion': serializer.toJson<int>(catalogVersion),
      'importedAt': serializer.toJson<int>(importedAt),
    };
  }

  SeedMetaData copyWith({int? id, int? catalogVersion, int? importedAt}) =>
      SeedMetaData(
        id: id ?? this.id,
        catalogVersion: catalogVersion ?? this.catalogVersion,
        importedAt: importedAt ?? this.importedAt,
      );
  SeedMetaData copyWithCompanion(SeedMetaCompanion data) {
    return SeedMetaData(
      id: data.id.present ? data.id.value : this.id,
      catalogVersion: data.catalogVersion.present
          ? data.catalogVersion.value
          : this.catalogVersion,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeedMetaData(')
          ..write('id: $id, ')
          ..write('catalogVersion: $catalogVersion, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, catalogVersion, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeedMetaData &&
          other.id == this.id &&
          other.catalogVersion == this.catalogVersion &&
          other.importedAt == this.importedAt);
}

class SeedMetaCompanion extends UpdateCompanion<SeedMetaData> {
  final Value<int> id;
  final Value<int> catalogVersion;
  final Value<int> importedAt;
  const SeedMetaCompanion({
    this.id = const Value.absent(),
    this.catalogVersion = const Value.absent(),
    this.importedAt = const Value.absent(),
  });
  SeedMetaCompanion.insert({
    this.id = const Value.absent(),
    required int catalogVersion,
    required int importedAt,
  }) : catalogVersion = Value(catalogVersion),
       importedAt = Value(importedAt);
  static Insertable<SeedMetaData> custom({
    Expression<int>? id,
    Expression<int>? catalogVersion,
    Expression<int>? importedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catalogVersion != null) 'catalog_version': catalogVersion,
      if (importedAt != null) 'imported_at': importedAt,
    });
  }

  SeedMetaCompanion copyWith({
    Value<int>? id,
    Value<int>? catalogVersion,
    Value<int>? importedAt,
  }) {
    return SeedMetaCompanion(
      id: id ?? this.id,
      catalogVersion: catalogVersion ?? this.catalogVersion,
      importedAt: importedAt ?? this.importedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (catalogVersion.present) {
      map['catalog_version'] = Variable<int>(catalogVersion.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<int>(importedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeedMetaCompanion(')
          ..write('id: $id, ')
          ..write('catalogVersion: $catalogVersion, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $IngredientsTable ingredients = $IngredientsTable(this);
  late final $DrinksTable drinks = $DrinksTable(this);
  late final $DrinkIngredientsTable drinkIngredients = $DrinkIngredientsTable(
    this,
  );
  late final $DrinkStepsTable drinkSteps = $DrinkStepsTable(this);
  late final $FlavorNotesTable flavorNotes = $FlavorNotesTable(this);
  late final $FavoritesTable favorites = $FavoritesTable(this);
  late final $MenuItemsTable menuItems = $MenuItemsTable(this);
  late final $DrinkViewsTable drinkViews = $DrinkViewsTable(this);
  late final $AppSettingsRowsTable appSettingsRows = $AppSettingsRowsTable(
    this,
  );
  late final $SeedMetaTable seedMeta = $SeedMetaTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    ingredients,
    drinks,
    drinkIngredients,
    drinkSteps,
    flavorNotes,
    favorites,
    menuItems,
    drinkViews,
    appSettingsRows,
    seedMeta,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String domain,
      required String name,
      required int sortOrder,
      Value<String?> coverAsset,
      required int seedVersion,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> domain,
      Value<String> name,
      Value<int> sortOrder,
      Value<String?> coverAsset,
      Value<int> seedVersion,
      Value<String> source,
      Value<int> rowid,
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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get coverAsset => $composableBuilder(
    column: $table.coverAsset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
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
                Value<String> id = const Value.absent(),
                Value<String> domain = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> coverAsset = const Value.absent(),
                Value<int> seedVersion = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                domain: domain,
                name: name,
                sortOrder: sortOrder,
                coverAsset: coverAsset,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String domain,
                required String name,
                required int sortOrder,
                Value<String?> coverAsset = const Value.absent(),
                required int seedVersion,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                domain: domain,
                name: name,
                sortOrder: sortOrder,
                coverAsset: coverAsset,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
typedef $$IngredientsTableCreateCompanionBuilder =
    IngredientsCompanion Function({
      required String id,
      required String kind,
      required String name,
      Value<String?> origin,
      required String summary,
      required String body,
      Value<String> flavorTags,
      Value<String> methods,
      Value<String?> imageAsset,
      required int seedVersion,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$IngredientsTableUpdateCompanionBuilder =
    IngredientsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<String?> origin,
      Value<String> summary,
      Value<String> body,
      Value<String> flavorTags,
      Value<String> methods,
      Value<String?> imageAsset,
      Value<int> seedVersion,
      Value<String> source,
      Value<int> rowid,
    });

class $$IngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $IngredientsTable> {
  $$IngredientsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get methods => $composableBuilder(
    column: $table.methods,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $IngredientsTable> {
  $$IngredientsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get methods => $composableBuilder(
    column: $table.methods,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IngredientsTable> {
  $$IngredientsTableAnnotationComposer({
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

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => column,
  );

  GeneratedColumn<String> get methods =>
      $composableBuilder(column: $table.methods, builder: (column) => column);

  GeneratedColumn<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$IngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IngredientsTable,
          Ingredient,
          $$IngredientsTableFilterComposer,
          $$IngredientsTableOrderingComposer,
          $$IngredientsTableAnnotationComposer,
          $$IngredientsTableCreateCompanionBuilder,
          $$IngredientsTableUpdateCompanionBuilder,
          (
            Ingredient,
            BaseReferences<_$AppDatabase, $IngredientsTable, Ingredient>,
          ),
          Ingredient,
          PrefetchHooks Function()
        > {
  $$IngredientsTableTableManager(_$AppDatabase db, $IngredientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IngredientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> flavorTags = const Value.absent(),
                Value<String> methods = const Value.absent(),
                Value<String?> imageAsset = const Value.absent(),
                Value<int> seedVersion = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsCompanion(
                id: id,
                kind: kind,
                name: name,
                origin: origin,
                summary: summary,
                body: body,
                flavorTags: flavorTags,
                methods: methods,
                imageAsset: imageAsset,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String name,
                Value<String?> origin = const Value.absent(),
                required String summary,
                required String body,
                Value<String> flavorTags = const Value.absent(),
                Value<String> methods = const Value.absent(),
                Value<String?> imageAsset = const Value.absent(),
                required int seedVersion,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IngredientsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                origin: origin,
                summary: summary,
                body: body,
                flavorTags: flavorTags,
                methods: methods,
                imageAsset: imageAsset,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IngredientsTable,
      Ingredient,
      $$IngredientsTableFilterComposer,
      $$IngredientsTableOrderingComposer,
      $$IngredientsTableAnnotationComposer,
      $$IngredientsTableCreateCompanionBuilder,
      $$IngredientsTableUpdateCompanionBuilder,
      (
        Ingredient,
        BaseReferences<_$AppDatabase, $IngredientsTable, Ingredient>,
      ),
      Ingredient,
      PrefetchHooks Function()
    >;
typedef $$DrinksTableCreateCompanionBuilder =
    DrinksCompanion Function({
      required String id,
      required String domain,
      required String categoryId,
      required String nameZh,
      Value<String?> nameEn,
      required String summary,
      required String intro,
      Value<double?> abvPercent,
      Value<int> featured,
      Value<String?> imageAsset,
      Value<String?> tips,
      Value<String> flavorTags,
      Value<String?> grind,
      Value<int> retired,
      required int seedVersion,
      Value<String> source,
      Value<int> rowid,
    });
typedef $$DrinksTableUpdateCompanionBuilder =
    DrinksCompanion Function({
      Value<String> id,
      Value<String> domain,
      Value<String> categoryId,
      Value<String> nameZh,
      Value<String?> nameEn,
      Value<String> summary,
      Value<String> intro,
      Value<double?> abvPercent,
      Value<int> featured,
      Value<String?> imageAsset,
      Value<String?> tips,
      Value<String> flavorTags,
      Value<String?> grind,
      Value<int> retired,
      Value<int> seedVersion,
      Value<String> source,
      Value<int> rowid,
    });

class $$DrinksTableFilterComposer
    extends Composer<_$AppDatabase, $DrinksTable> {
  $$DrinksTableFilterComposer({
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

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameZh => $composableBuilder(
    column: $table.nameZh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get abvPercent => $composableBuilder(
    column: $table.abvPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get featured => $composableBuilder(
    column: $table.featured,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tips => $composableBuilder(
    column: $table.tips,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grind => $composableBuilder(
    column: $table.grind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retired => $composableBuilder(
    column: $table.retired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrinksTableOrderingComposer
    extends Composer<_$AppDatabase, $DrinksTable> {
  $$DrinksTableOrderingComposer({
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

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameZh => $composableBuilder(
    column: $table.nameZh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intro => $composableBuilder(
    column: $table.intro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get abvPercent => $composableBuilder(
    column: $table.abvPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get featured => $composableBuilder(
    column: $table.featured,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tips => $composableBuilder(
    column: $table.tips,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grind => $composableBuilder(
    column: $table.grind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retired => $composableBuilder(
    column: $table.retired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrinksTable> {
  $$DrinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameZh =>
      $composableBuilder(column: $table.nameZh, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get intro =>
      $composableBuilder(column: $table.intro, builder: (column) => column);

  GeneratedColumn<double> get abvPercent => $composableBuilder(
    column: $table.abvPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get featured =>
      $composableBuilder(column: $table.featured, builder: (column) => column);

  GeneratedColumn<String> get imageAsset => $composableBuilder(
    column: $table.imageAsset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tips =>
      $composableBuilder(column: $table.tips, builder: (column) => column);

  GeneratedColumn<String> get flavorTags => $composableBuilder(
    column: $table.flavorTags,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grind =>
      $composableBuilder(column: $table.grind, builder: (column) => column);

  GeneratedColumn<int> get retired =>
      $composableBuilder(column: $table.retired, builder: (column) => column);

  GeneratedColumn<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$DrinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrinksTable,
          Drink,
          $$DrinksTableFilterComposer,
          $$DrinksTableOrderingComposer,
          $$DrinksTableAnnotationComposer,
          $$DrinksTableCreateCompanionBuilder,
          $$DrinksTableUpdateCompanionBuilder,
          (Drink, BaseReferences<_$AppDatabase, $DrinksTable, Drink>),
          Drink,
          PrefetchHooks Function()
        > {
  $$DrinksTableTableManager(_$AppDatabase db, $DrinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> domain = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> nameZh = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> intro = const Value.absent(),
                Value<double?> abvPercent = const Value.absent(),
                Value<int> featured = const Value.absent(),
                Value<String?> imageAsset = const Value.absent(),
                Value<String?> tips = const Value.absent(),
                Value<String> flavorTags = const Value.absent(),
                Value<String?> grind = const Value.absent(),
                Value<int> retired = const Value.absent(),
                Value<int> seedVersion = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinksCompanion(
                id: id,
                domain: domain,
                categoryId: categoryId,
                nameZh: nameZh,
                nameEn: nameEn,
                summary: summary,
                intro: intro,
                abvPercent: abvPercent,
                featured: featured,
                imageAsset: imageAsset,
                tips: tips,
                flavorTags: flavorTags,
                grind: grind,
                retired: retired,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String domain,
                required String categoryId,
                required String nameZh,
                Value<String?> nameEn = const Value.absent(),
                required String summary,
                required String intro,
                Value<double?> abvPercent = const Value.absent(),
                Value<int> featured = const Value.absent(),
                Value<String?> imageAsset = const Value.absent(),
                Value<String?> tips = const Value.absent(),
                Value<String> flavorTags = const Value.absent(),
                Value<String?> grind = const Value.absent(),
                Value<int> retired = const Value.absent(),
                required int seedVersion,
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinksCompanion.insert(
                id: id,
                domain: domain,
                categoryId: categoryId,
                nameZh: nameZh,
                nameEn: nameEn,
                summary: summary,
                intro: intro,
                abvPercent: abvPercent,
                featured: featured,
                imageAsset: imageAsset,
                tips: tips,
                flavorTags: flavorTags,
                grind: grind,
                retired: retired,
                seedVersion: seedVersion,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrinksTable,
      Drink,
      $$DrinksTableFilterComposer,
      $$DrinksTableOrderingComposer,
      $$DrinksTableAnnotationComposer,
      $$DrinksTableCreateCompanionBuilder,
      $$DrinksTableUpdateCompanionBuilder,
      (Drink, BaseReferences<_$AppDatabase, $DrinksTable, Drink>),
      Drink,
      PrefetchHooks Function()
    >;
typedef $$DrinkIngredientsTableCreateCompanionBuilder =
    DrinkIngredientsCompanion Function({
      required String drinkId,
      Value<String?> ingredientId,
      required String name,
      Value<double?> amountMl,
      Value<String?> amountLabel,
      required int sortOrder,
      Value<int> isBase,
      Value<int> rowid,
    });
typedef $$DrinkIngredientsTableUpdateCompanionBuilder =
    DrinkIngredientsCompanion Function({
      Value<String> drinkId,
      Value<String?> ingredientId,
      Value<String> name,
      Value<double?> amountMl,
      Value<String?> amountLabel,
      Value<int> sortOrder,
      Value<int> isBase,
      Value<int> rowid,
    });

class $$DrinkIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $DrinkIngredientsTable> {
  $$DrinkIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountLabel => $composableBuilder(
    column: $table.amountLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isBase => $composableBuilder(
    column: $table.isBase,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrinkIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrinkIngredientsTable> {
  $$DrinkIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountLabel => $composableBuilder(
    column: $table.amountLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isBase => $composableBuilder(
    column: $table.isBase,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrinkIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrinkIngredientsTable> {
  $$DrinkIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<String> get ingredientId => $composableBuilder(
    column: $table.ingredientId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);

  GeneratedColumn<String> get amountLabel => $composableBuilder(
    column: $table.amountLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get isBase =>
      $composableBuilder(column: $table.isBase, builder: (column) => column);
}

class $$DrinkIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrinkIngredientsTable,
          DrinkIngredient,
          $$DrinkIngredientsTableFilterComposer,
          $$DrinkIngredientsTableOrderingComposer,
          $$DrinkIngredientsTableAnnotationComposer,
          $$DrinkIngredientsTableCreateCompanionBuilder,
          $$DrinkIngredientsTableUpdateCompanionBuilder,
          (
            DrinkIngredient,
            BaseReferences<
              _$AppDatabase,
              $DrinkIngredientsTable,
              DrinkIngredient
            >,
          ),
          DrinkIngredient,
          PrefetchHooks Function()
        > {
  $$DrinkIngredientsTableTableManager(
    _$AppDatabase db,
    $DrinkIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrinkIngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrinkIngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrinkIngredientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drinkId = const Value.absent(),
                Value<String?> ingredientId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> amountMl = const Value.absent(),
                Value<String?> amountLabel = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isBase = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinkIngredientsCompanion(
                drinkId: drinkId,
                ingredientId: ingredientId,
                name: name,
                amountMl: amountMl,
                amountLabel: amountLabel,
                sortOrder: sortOrder,
                isBase: isBase,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                Value<String?> ingredientId = const Value.absent(),
                required String name,
                Value<double?> amountMl = const Value.absent(),
                Value<String?> amountLabel = const Value.absent(),
                required int sortOrder,
                Value<int> isBase = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinkIngredientsCompanion.insert(
                drinkId: drinkId,
                ingredientId: ingredientId,
                name: name,
                amountMl: amountMl,
                amountLabel: amountLabel,
                sortOrder: sortOrder,
                isBase: isBase,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrinkIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrinkIngredientsTable,
      DrinkIngredient,
      $$DrinkIngredientsTableFilterComposer,
      $$DrinkIngredientsTableOrderingComposer,
      $$DrinkIngredientsTableAnnotationComposer,
      $$DrinkIngredientsTableCreateCompanionBuilder,
      $$DrinkIngredientsTableUpdateCompanionBuilder,
      (
        DrinkIngredient,
        BaseReferences<_$AppDatabase, $DrinkIngredientsTable, DrinkIngredient>,
      ),
      DrinkIngredient,
      PrefetchHooks Function()
    >;
typedef $$DrinkStepsTableCreateCompanionBuilder =
    DrinkStepsCompanion Function({
      required String drinkId,
      required int sortOrder,
      required String body,
      Value<int> rowid,
    });
typedef $$DrinkStepsTableUpdateCompanionBuilder =
    DrinkStepsCompanion Function({
      Value<String> drinkId,
      Value<int> sortOrder,
      Value<String> body,
      Value<int> rowid,
    });

class $$DrinkStepsTableFilterComposer
    extends Composer<_$AppDatabase, $DrinkStepsTable> {
  $$DrinkStepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrinkStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrinkStepsTable> {
  $$DrinkStepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrinkStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrinkStepsTable> {
  $$DrinkStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$DrinkStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrinkStepsTable,
          DrinkStep,
          $$DrinkStepsTableFilterComposer,
          $$DrinkStepsTableOrderingComposer,
          $$DrinkStepsTableAnnotationComposer,
          $$DrinkStepsTableCreateCompanionBuilder,
          $$DrinkStepsTableUpdateCompanionBuilder,
          (
            DrinkStep,
            BaseReferences<_$AppDatabase, $DrinkStepsTable, DrinkStep>,
          ),
          DrinkStep,
          PrefetchHooks Function()
        > {
  $$DrinkStepsTableTableManager(_$AppDatabase db, $DrinkStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrinkStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrinkStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrinkStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drinkId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinkStepsCompanion(
                drinkId: drinkId,
                sortOrder: sortOrder,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                required int sortOrder,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => DrinkStepsCompanion.insert(
                drinkId: drinkId,
                sortOrder: sortOrder,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrinkStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrinkStepsTable,
      DrinkStep,
      $$DrinkStepsTableFilterComposer,
      $$DrinkStepsTableOrderingComposer,
      $$DrinkStepsTableAnnotationComposer,
      $$DrinkStepsTableCreateCompanionBuilder,
      $$DrinkStepsTableUpdateCompanionBuilder,
      (DrinkStep, BaseReferences<_$AppDatabase, $DrinkStepsTable, DrinkStep>),
      DrinkStep,
      PrefetchHooks Function()
    >;
typedef $$FlavorNotesTableCreateCompanionBuilder =
    FlavorNotesCompanion Function({
      required String drinkId,
      required String axis,
      required String label,
      required int value,
      required int sortOrder,
      Value<int> rowid,
    });
typedef $$FlavorNotesTableUpdateCompanionBuilder =
    FlavorNotesCompanion Function({
      Value<String> drinkId,
      Value<String> axis,
      Value<String> label,
      Value<int> value,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$FlavorNotesTableFilterComposer
    extends Composer<_$AppDatabase, $FlavorNotesTable> {
  $$FlavorNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get axis => $composableBuilder(
    column: $table.axis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FlavorNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $FlavorNotesTable> {
  $$FlavorNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get axis => $composableBuilder(
    column: $table.axis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FlavorNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlavorNotesTable> {
  $$FlavorNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<String> get axis =>
      $composableBuilder(column: $table.axis, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$FlavorNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlavorNotesTable,
          FlavorNote,
          $$FlavorNotesTableFilterComposer,
          $$FlavorNotesTableOrderingComposer,
          $$FlavorNotesTableAnnotationComposer,
          $$FlavorNotesTableCreateCompanionBuilder,
          $$FlavorNotesTableUpdateCompanionBuilder,
          (
            FlavorNote,
            BaseReferences<_$AppDatabase, $FlavorNotesTable, FlavorNote>,
          ),
          FlavorNote,
          PrefetchHooks Function()
        > {
  $$FlavorNotesTableTableManager(_$AppDatabase db, $FlavorNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlavorNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlavorNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlavorNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drinkId = const Value.absent(),
                Value<String> axis = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlavorNotesCompanion(
                drinkId: drinkId,
                axis: axis,
                label: label,
                value: value,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                required String axis,
                required String label,
                required int value,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => FlavorNotesCompanion.insert(
                drinkId: drinkId,
                axis: axis,
                label: label,
                value: value,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FlavorNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlavorNotesTable,
      FlavorNote,
      $$FlavorNotesTableFilterComposer,
      $$FlavorNotesTableOrderingComposer,
      $$FlavorNotesTableAnnotationComposer,
      $$FlavorNotesTableCreateCompanionBuilder,
      $$FlavorNotesTableUpdateCompanionBuilder,
      (
        FlavorNote,
        BaseReferences<_$AppDatabase, $FlavorNotesTable, FlavorNote>,
      ),
      FlavorNote,
      PrefetchHooks Function()
    >;
typedef $$FavoritesTableCreateCompanionBuilder =
    FavoritesCompanion Function({
      required String drinkId,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$FavoritesTableUpdateCompanionBuilder =
    FavoritesCompanion Function({
      Value<String> drinkId,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$FavoritesTableFilterComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FavoritesTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FavoritesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoritesTable> {
  $$FavoritesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FavoritesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoritesTable,
          Favorite,
          $$FavoritesTableFilterComposer,
          $$FavoritesTableOrderingComposer,
          $$FavoritesTableAnnotationComposer,
          $$FavoritesTableCreateCompanionBuilder,
          $$FavoritesTableUpdateCompanionBuilder,
          (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
          Favorite,
          PrefetchHooks Function()
        > {
  $$FavoritesTableTableManager(_$AppDatabase db, $FavoritesTable table)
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
                Value<String> drinkId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion(
                drinkId: drinkId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FavoritesCompanion.insert(
                drinkId: drinkId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FavoritesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoritesTable,
      Favorite,
      $$FavoritesTableFilterComposer,
      $$FavoritesTableOrderingComposer,
      $$FavoritesTableAnnotationComposer,
      $$FavoritesTableCreateCompanionBuilder,
      $$FavoritesTableUpdateCompanionBuilder,
      (Favorite, BaseReferences<_$AppDatabase, $FavoritesTable, Favorite>),
      Favorite,
      PrefetchHooks Function()
    >;
typedef $$MenuItemsTableCreateCompanionBuilder =
    MenuItemsCompanion Function({
      required String drinkId,
      required String domain,
      required int sortOrder,
      required int createdAt,
      Value<String?> price,
      Value<int> rowid,
    });
typedef $$MenuItemsTableUpdateCompanionBuilder =
    MenuItemsCompanion Function({
      Value<String> drinkId,
      Value<String> domain,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<String?> price,
      Value<int> rowid,
    });

class $$MenuItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MenuItemsTable> {
  $$MenuItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MenuItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MenuItemsTable> {
  $$MenuItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MenuItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MenuItemsTable> {
  $$MenuItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);
}

class $$MenuItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MenuItemsTable,
          MenuItem,
          $$MenuItemsTableFilterComposer,
          $$MenuItemsTableOrderingComposer,
          $$MenuItemsTableAnnotationComposer,
          $$MenuItemsTableCreateCompanionBuilder,
          $$MenuItemsTableUpdateCompanionBuilder,
          (MenuItem, BaseReferences<_$AppDatabase, $MenuItemsTable, MenuItem>),
          MenuItem,
          PrefetchHooks Function()
        > {
  $$MenuItemsTableTableManager(_$AppDatabase db, $MenuItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MenuItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MenuItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MenuItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drinkId = const Value.absent(),
                Value<String> domain = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MenuItemsCompanion(
                drinkId: drinkId,
                domain: domain,
                sortOrder: sortOrder,
                createdAt: createdAt,
                price: price,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                required String domain,
                required int sortOrder,
                required int createdAt,
                Value<String?> price = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MenuItemsCompanion.insert(
                drinkId: drinkId,
                domain: domain,
                sortOrder: sortOrder,
                createdAt: createdAt,
                price: price,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MenuItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MenuItemsTable,
      MenuItem,
      $$MenuItemsTableFilterComposer,
      $$MenuItemsTableOrderingComposer,
      $$MenuItemsTableAnnotationComposer,
      $$MenuItemsTableCreateCompanionBuilder,
      $$MenuItemsTableUpdateCompanionBuilder,
      (MenuItem, BaseReferences<_$AppDatabase, $MenuItemsTable, MenuItem>),
      MenuItem,
      PrefetchHooks Function()
    >;
typedef $$DrinkViewsTableCreateCompanionBuilder =
    DrinkViewsCompanion Function({
      required String drinkId,
      required int viewedAt,
      Value<int> rowid,
    });
typedef $$DrinkViewsTableUpdateCompanionBuilder =
    DrinkViewsCompanion Function({
      Value<String> drinkId,
      Value<int> viewedAt,
      Value<int> rowid,
    });

class $$DrinkViewsTableFilterComposer
    extends Composer<_$AppDatabase, $DrinkViewsTable> {
  $$DrinkViewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrinkViewsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrinkViewsTable> {
  $$DrinkViewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get drinkId => $composableBuilder(
    column: $table.drinkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get viewedAt => $composableBuilder(
    column: $table.viewedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrinkViewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrinkViewsTable> {
  $$DrinkViewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get drinkId =>
      $composableBuilder(column: $table.drinkId, builder: (column) => column);

  GeneratedColumn<int> get viewedAt =>
      $composableBuilder(column: $table.viewedAt, builder: (column) => column);
}

class $$DrinkViewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrinkViewsTable,
          DrinkView,
          $$DrinkViewsTableFilterComposer,
          $$DrinkViewsTableOrderingComposer,
          $$DrinkViewsTableAnnotationComposer,
          $$DrinkViewsTableCreateCompanionBuilder,
          $$DrinkViewsTableUpdateCompanionBuilder,
          (
            DrinkView,
            BaseReferences<_$AppDatabase, $DrinkViewsTable, DrinkView>,
          ),
          DrinkView,
          PrefetchHooks Function()
        > {
  $$DrinkViewsTableTableManager(_$AppDatabase db, $DrinkViewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrinkViewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrinkViewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrinkViewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> drinkId = const Value.absent(),
                Value<int> viewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrinkViewsCompanion(
                drinkId: drinkId,
                viewedAt: viewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String drinkId,
                required int viewedAt,
                Value<int> rowid = const Value.absent(),
              }) => DrinkViewsCompanion.insert(
                drinkId: drinkId,
                viewedAt: viewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrinkViewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrinkViewsTable,
      DrinkView,
      $$DrinkViewsTableFilterComposer,
      $$DrinkViewsTableOrderingComposer,
      $$DrinkViewsTableAnnotationComposer,
      $$DrinkViewsTableCreateCompanionBuilder,
      $$DrinkViewsTableUpdateCompanionBuilder,
      (DrinkView, BaseReferences<_$AppDatabase, $DrinkViewsTable, DrinkView>),
      DrinkView,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsRowsTableCreateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      required String themeMode,
      required String domainMode,
      required int dayStartMinutes,
      required int nightStartMinutes,
      required String volumeUnit,
      required int notifyDomainSwitch,
      Value<int> atlasColumns,
      Value<String> priceCurrency,
    });
typedef $$AppSettingsRowsTableUpdateCompanionBuilder =
    AppSettingsRowsCompanion Function({
      Value<int> id,
      Value<String> themeMode,
      Value<String> domainMode,
      Value<int> dayStartMinutes,
      Value<int> nightStartMinutes,
      Value<String> volumeUnit,
      Value<int> notifyDomainSwitch,
      Value<int> atlasColumns,
      Value<String> priceCurrency,
    });

class $$AppSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableFilterComposer({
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

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domainMode => $composableBuilder(
    column: $table.domainMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nightStartMinutes => $composableBuilder(
    column: $table.nightStartMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get volumeUnit => $composableBuilder(
    column: $table.volumeUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifyDomainSwitch => $composableBuilder(
    column: $table.notifyDomainSwitch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atlasColumns => $composableBuilder(
    column: $table.atlasColumns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableOrderingComposer({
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

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domainMode => $composableBuilder(
    column: $table.domainMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nightStartMinutes => $composableBuilder(
    column: $table.nightStartMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get volumeUnit => $composableBuilder(
    column: $table.volumeUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyDomainSwitch => $composableBuilder(
    column: $table.notifyDomainSwitch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atlasColumns => $composableBuilder(
    column: $table.atlasColumns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsRowsTable> {
  $$AppSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get domainMode => $composableBuilder(
    column: $table.domainMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nightStartMinutes => $composableBuilder(
    column: $table.nightStartMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get volumeUnit => $composableBuilder(
    column: $table.volumeUnit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifyDomainSwitch => $composableBuilder(
    column: $table.notifyDomainSwitch,
    builder: (column) => column,
  );

  GeneratedColumn<int> get atlasColumns => $composableBuilder(
    column: $table.atlasColumns,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceCurrency => $composableBuilder(
    column: $table.priceCurrency,
    builder: (column) => column,
  );
}

class $$AppSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsRowsTable,
          AppSettingsRow,
          $$AppSettingsRowsTableFilterComposer,
          $$AppSettingsRowsTableOrderingComposer,
          $$AppSettingsRowsTableAnnotationComposer,
          $$AppSettingsRowsTableCreateCompanionBuilder,
          $$AppSettingsRowsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsRowsTable,
              AppSettingsRow
            >,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsRowsTableTableManager(
    _$AppDatabase db,
    $AppSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> domainMode = const Value.absent(),
                Value<int> dayStartMinutes = const Value.absent(),
                Value<int> nightStartMinutes = const Value.absent(),
                Value<String> volumeUnit = const Value.absent(),
                Value<int> notifyDomainSwitch = const Value.absent(),
                Value<int> atlasColumns = const Value.absent(),
                Value<String> priceCurrency = const Value.absent(),
              }) => AppSettingsRowsCompanion(
                id: id,
                themeMode: themeMode,
                domainMode: domainMode,
                dayStartMinutes: dayStartMinutes,
                nightStartMinutes: nightStartMinutes,
                volumeUnit: volumeUnit,
                notifyDomainSwitch: notifyDomainSwitch,
                atlasColumns: atlasColumns,
                priceCurrency: priceCurrency,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String themeMode,
                required String domainMode,
                required int dayStartMinutes,
                required int nightStartMinutes,
                required String volumeUnit,
                required int notifyDomainSwitch,
                Value<int> atlasColumns = const Value.absent(),
                Value<String> priceCurrency = const Value.absent(),
              }) => AppSettingsRowsCompanion.insert(
                id: id,
                themeMode: themeMode,
                domainMode: domainMode,
                dayStartMinutes: dayStartMinutes,
                nightStartMinutes: nightStartMinutes,
                volumeUnit: volumeUnit,
                notifyDomainSwitch: notifyDomainSwitch,
                atlasColumns: atlasColumns,
                priceCurrency: priceCurrency,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsRowsTable,
      AppSettingsRow,
      $$AppSettingsRowsTableFilterComposer,
      $$AppSettingsRowsTableOrderingComposer,
      $$AppSettingsRowsTableAnnotationComposer,
      $$AppSettingsRowsTableCreateCompanionBuilder,
      $$AppSettingsRowsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsRowsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$SeedMetaTableCreateCompanionBuilder =
    SeedMetaCompanion Function({
      Value<int> id,
      required int catalogVersion,
      required int importedAt,
    });
typedef $$SeedMetaTableUpdateCompanionBuilder =
    SeedMetaCompanion Function({
      Value<int> id,
      Value<int> catalogVersion,
      Value<int> importedAt,
    });

class $$SeedMetaTableFilterComposer
    extends Composer<_$AppDatabase, $SeedMetaTable> {
  $$SeedMetaTableFilterComposer({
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

  ColumnFilters<int> get catalogVersion => $composableBuilder(
    column: $table.catalogVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeedMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $SeedMetaTable> {
  $$SeedMetaTableOrderingComposer({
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

  ColumnOrderings<int> get catalogVersion => $composableBuilder(
    column: $table.catalogVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeedMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeedMetaTable> {
  $$SeedMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get catalogVersion => $composableBuilder(
    column: $table.catalogVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );
}

class $$SeedMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeedMetaTable,
          SeedMetaData,
          $$SeedMetaTableFilterComposer,
          $$SeedMetaTableOrderingComposer,
          $$SeedMetaTableAnnotationComposer,
          $$SeedMetaTableCreateCompanionBuilder,
          $$SeedMetaTableUpdateCompanionBuilder,
          (
            SeedMetaData,
            BaseReferences<_$AppDatabase, $SeedMetaTable, SeedMetaData>,
          ),
          SeedMetaData,
          PrefetchHooks Function()
        > {
  $$SeedMetaTableTableManager(_$AppDatabase db, $SeedMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeedMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeedMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeedMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> catalogVersion = const Value.absent(),
                Value<int> importedAt = const Value.absent(),
              }) => SeedMetaCompanion(
                id: id,
                catalogVersion: catalogVersion,
                importedAt: importedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int catalogVersion,
                required int importedAt,
              }) => SeedMetaCompanion.insert(
                id: id,
                catalogVersion: catalogVersion,
                importedAt: importedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeedMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeedMetaTable,
      SeedMetaData,
      $$SeedMetaTableFilterComposer,
      $$SeedMetaTableOrderingComposer,
      $$SeedMetaTableAnnotationComposer,
      $$SeedMetaTableCreateCompanionBuilder,
      $$SeedMetaTableUpdateCompanionBuilder,
      (
        SeedMetaData,
        BaseReferences<_$AppDatabase, $SeedMetaTable, SeedMetaData>,
      ),
      SeedMetaData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$IngredientsTableTableManager get ingredients =>
      $$IngredientsTableTableManager(_db, _db.ingredients);
  $$DrinksTableTableManager get drinks =>
      $$DrinksTableTableManager(_db, _db.drinks);
  $$DrinkIngredientsTableTableManager get drinkIngredients =>
      $$DrinkIngredientsTableTableManager(_db, _db.drinkIngredients);
  $$DrinkStepsTableTableManager get drinkSteps =>
      $$DrinkStepsTableTableManager(_db, _db.drinkSteps);
  $$FlavorNotesTableTableManager get flavorNotes =>
      $$FlavorNotesTableTableManager(_db, _db.flavorNotes);
  $$FavoritesTableTableManager get favorites =>
      $$FavoritesTableTableManager(_db, _db.favorites);
  $$MenuItemsTableTableManager get menuItems =>
      $$MenuItemsTableTableManager(_db, _db.menuItems);
  $$DrinkViewsTableTableManager get drinkViews =>
      $$DrinkViewsTableTableManager(_db, _db.drinkViews);
  $$AppSettingsRowsTableTableManager get appSettingsRows =>
      $$AppSettingsRowsTableTableManager(_db, _db.appSettingsRows);
  $$SeedMetaTableTableManager get seedMeta =>
      $$SeedMetaTableTableManager(_db, _db.seedMeta);
}
