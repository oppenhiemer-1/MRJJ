// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $StoresTable extends Stores with TableInfo<$StoresTable, LocalStore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _territoryIdMeta = const VerificationMeta(
    'territoryId',
  );
  @override
  late final GeneratedColumn<String> territoryId = GeneratedColumn<String>(
    'territory_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gpsAccuracyMMeta = const VerificationMeta(
    'gpsAccuracyM',
  );
  @override
  late final GeneratedColumn<double> gpsAccuracyM = GeneratedColumn<double>(
    'gps_accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationAdjustedManuallyMeta =
      const VerificationMeta('locationAdjustedManually');
  @override
  late final GeneratedColumn<bool> locationAdjustedManually =
      GeneratedColumn<bool>(
        'location_adjusted_manually',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("location_adjusted_manually" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _sizeCodeMeta = const VerificationMeta(
    'sizeCode',
  );
  @override
  late final GeneratedColumn<String> sizeCode = GeneratedColumn<String>(
    'size_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<String> categoryCode = GeneratedColumn<String>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasWarehouseMeta = const VerificationMeta(
    'hasWarehouse',
  );
  @override
  late final GeneratedColumn<bool> hasWarehouse = GeneratedColumn<bool>(
    'has_warehouse',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_warehouse" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBenchmarkMeta = const VerificationMeta(
    'isBenchmark',
  );
  @override
  late final GeneratedColumn<bool> isBenchmark = GeneratedColumn<bool>(
    'is_benchmark',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_benchmark" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _businessRatingMeta = const VerificationMeta(
    'businessRating',
  );
  @override
  late final GeneratedColumn<int> businessRating = GeneratedColumn<int>(
    'business_rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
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
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _reviewNoteMeta = const VerificationMeta(
    'reviewNote',
  );
  @override
  late final GeneratedColumn<String> reviewNote = GeneratedColumn<String>(
    'review_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerRepIdMeta = const VerificationMeta(
    'ownerRepId',
  );
  @override
  late final GeneratedColumn<String> ownerRepId = GeneratedColumn<String>(
    'owner_rep_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    territoryId,
    address,
    lat,
    lng,
    gpsAccuracyM,
    locationAdjustedManually,
    sizeCode,
    categoryCode,
    hasWarehouse,
    isBenchmark,
    businessRating,
    notes,
    status,
    reviewNote,
    ownerRepId,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalStore> instance, {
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
    if (data.containsKey('territory_id')) {
      context.handle(
        _territoryIdMeta,
        territoryId.isAcceptableOrUnknown(
          data['territory_id']!,
          _territoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_territoryIdMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('gps_accuracy_m')) {
      context.handle(
        _gpsAccuracyMMeta,
        gpsAccuracyM.isAcceptableOrUnknown(
          data['gps_accuracy_m']!,
          _gpsAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('location_adjusted_manually')) {
      context.handle(
        _locationAdjustedManuallyMeta,
        locationAdjustedManually.isAcceptableOrUnknown(
          data['location_adjusted_manually']!,
          _locationAdjustedManuallyMeta,
        ),
      );
    }
    if (data.containsKey('size_code')) {
      context.handle(
        _sizeCodeMeta,
        sizeCode.isAcceptableOrUnknown(data['size_code']!, _sizeCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeCodeMeta);
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('has_warehouse')) {
      context.handle(
        _hasWarehouseMeta,
        hasWarehouse.isAcceptableOrUnknown(
          data['has_warehouse']!,
          _hasWarehouseMeta,
        ),
      );
    }
    if (data.containsKey('is_benchmark')) {
      context.handle(
        _isBenchmarkMeta,
        isBenchmark.isAcceptableOrUnknown(
          data['is_benchmark']!,
          _isBenchmarkMeta,
        ),
      );
    }
    if (data.containsKey('business_rating')) {
      context.handle(
        _businessRatingMeta,
        businessRating.isAcceptableOrUnknown(
          data['business_rating']!,
          _businessRatingMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('review_note')) {
      context.handle(
        _reviewNoteMeta,
        reviewNote.isAcceptableOrUnknown(data['review_note']!, _reviewNoteMeta),
      );
    }
    if (data.containsKey('owner_rep_id')) {
      context.handle(
        _ownerRepIdMeta,
        ownerRepId.isAcceptableOrUnknown(
          data['owner_rep_id']!,
          _ownerRepIdMeta,
        ),
      );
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalStore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalStore(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      territoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}territory_id'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      gpsAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gps_accuracy_m'],
      ),
      locationAdjustedManually: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}location_adjusted_manually'],
      )!,
      sizeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size_code'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_code'],
      )!,
      hasWarehouse: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_warehouse'],
      )!,
      isBenchmark: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_benchmark'],
      )!,
      businessRating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}business_rating'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reviewNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_note'],
      ),
      ownerRepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_rep_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class LocalStore extends DataClass implements Insertable<LocalStore> {
  final String id;
  final String name;
  final String territoryId;
  final String? address;
  final double lat;
  final double lng;
  final double? gpsAccuracyM;
  final bool locationAdjustedManually;
  final String sizeCode;
  final String categoryCode;
  final bool hasWarehouse;
  final bool isBenchmark;
  final int? businessRating;
  final String? notes;
  final String status;

  /// Why the store was rejected, written by the reviewer (server stores.review_note).
  final String? reviewNote;
  final String? ownerRepId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LocalStore({
    required this.id,
    required this.name,
    required this.territoryId,
    this.address,
    required this.lat,
    required this.lng,
    this.gpsAccuracyM,
    required this.locationAdjustedManually,
    required this.sizeCode,
    required this.categoryCode,
    required this.hasWarehouse,
    required this.isBenchmark,
    this.businessRating,
    this.notes,
    required this.status,
    this.reviewNote,
    this.ownerRepId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['territory_id'] = Variable<String>(territoryId);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    if (!nullToAbsent || gpsAccuracyM != null) {
      map['gps_accuracy_m'] = Variable<double>(gpsAccuracyM);
    }
    map['location_adjusted_manually'] = Variable<bool>(
      locationAdjustedManually,
    );
    map['size_code'] = Variable<String>(sizeCode);
    map['category_code'] = Variable<String>(categoryCode);
    map['has_warehouse'] = Variable<bool>(hasWarehouse);
    map['is_benchmark'] = Variable<bool>(isBenchmark);
    if (!nullToAbsent || businessRating != null) {
      map['business_rating'] = Variable<int>(businessRating);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reviewNote != null) {
      map['review_note'] = Variable<String>(reviewNote);
    }
    if (!nullToAbsent || ownerRepId != null) {
      map['owner_rep_id'] = Variable<String>(ownerRepId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      name: Value(name),
      territoryId: Value(territoryId),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      lat: Value(lat),
      lng: Value(lng),
      gpsAccuracyM: gpsAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(gpsAccuracyM),
      locationAdjustedManually: Value(locationAdjustedManually),
      sizeCode: Value(sizeCode),
      categoryCode: Value(categoryCode),
      hasWarehouse: Value(hasWarehouse),
      isBenchmark: Value(isBenchmark),
      businessRating: businessRating == null && nullToAbsent
          ? const Value.absent()
          : Value(businessRating),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      status: Value(status),
      reviewNote: reviewNote == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewNote),
      ownerRepId: ownerRepId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerRepId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalStore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalStore(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      territoryId: serializer.fromJson<String>(json['territoryId']),
      address: serializer.fromJson<String?>(json['address']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      gpsAccuracyM: serializer.fromJson<double?>(json['gpsAccuracyM']),
      locationAdjustedManually: serializer.fromJson<bool>(
        json['locationAdjustedManually'],
      ),
      sizeCode: serializer.fromJson<String>(json['sizeCode']),
      categoryCode: serializer.fromJson<String>(json['categoryCode']),
      hasWarehouse: serializer.fromJson<bool>(json['hasWarehouse']),
      isBenchmark: serializer.fromJson<bool>(json['isBenchmark']),
      businessRating: serializer.fromJson<int?>(json['businessRating']),
      notes: serializer.fromJson<String?>(json['notes']),
      status: serializer.fromJson<String>(json['status']),
      reviewNote: serializer.fromJson<String?>(json['reviewNote']),
      ownerRepId: serializer.fromJson<String?>(json['ownerRepId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'territoryId': serializer.toJson<String>(territoryId),
      'address': serializer.toJson<String?>(address),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'gpsAccuracyM': serializer.toJson<double?>(gpsAccuracyM),
      'locationAdjustedManually': serializer.toJson<bool>(
        locationAdjustedManually,
      ),
      'sizeCode': serializer.toJson<String>(sizeCode),
      'categoryCode': serializer.toJson<String>(categoryCode),
      'hasWarehouse': serializer.toJson<bool>(hasWarehouse),
      'isBenchmark': serializer.toJson<bool>(isBenchmark),
      'businessRating': serializer.toJson<int?>(businessRating),
      'notes': serializer.toJson<String?>(notes),
      'status': serializer.toJson<String>(status),
      'reviewNote': serializer.toJson<String?>(reviewNote),
      'ownerRepId': serializer.toJson<String?>(ownerRepId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalStore copyWith({
    String? id,
    String? name,
    String? territoryId,
    Value<String?> address = const Value.absent(),
    double? lat,
    double? lng,
    Value<double?> gpsAccuracyM = const Value.absent(),
    bool? locationAdjustedManually,
    String? sizeCode,
    String? categoryCode,
    bool? hasWarehouse,
    bool? isBenchmark,
    Value<int?> businessRating = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? status,
    Value<String?> reviewNote = const Value.absent(),
    Value<String?> ownerRepId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalStore(
    id: id ?? this.id,
    name: name ?? this.name,
    territoryId: territoryId ?? this.territoryId,
    address: address.present ? address.value : this.address,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    gpsAccuracyM: gpsAccuracyM.present ? gpsAccuracyM.value : this.gpsAccuracyM,
    locationAdjustedManually:
        locationAdjustedManually ?? this.locationAdjustedManually,
    sizeCode: sizeCode ?? this.sizeCode,
    categoryCode: categoryCode ?? this.categoryCode,
    hasWarehouse: hasWarehouse ?? this.hasWarehouse,
    isBenchmark: isBenchmark ?? this.isBenchmark,
    businessRating: businessRating.present
        ? businessRating.value
        : this.businessRating,
    notes: notes.present ? notes.value : this.notes,
    status: status ?? this.status,
    reviewNote: reviewNote.present ? reviewNote.value : this.reviewNote,
    ownerRepId: ownerRepId.present ? ownerRepId.value : this.ownerRepId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalStore copyWithCompanion(StoresCompanion data) {
    return LocalStore(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      territoryId: data.territoryId.present
          ? data.territoryId.value
          : this.territoryId,
      address: data.address.present ? data.address.value : this.address,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      gpsAccuracyM: data.gpsAccuracyM.present
          ? data.gpsAccuracyM.value
          : this.gpsAccuracyM,
      locationAdjustedManually: data.locationAdjustedManually.present
          ? data.locationAdjustedManually.value
          : this.locationAdjustedManually,
      sizeCode: data.sizeCode.present ? data.sizeCode.value : this.sizeCode,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      hasWarehouse: data.hasWarehouse.present
          ? data.hasWarehouse.value
          : this.hasWarehouse,
      isBenchmark: data.isBenchmark.present
          ? data.isBenchmark.value
          : this.isBenchmark,
      businessRating: data.businessRating.present
          ? data.businessRating.value
          : this.businessRating,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      reviewNote: data.reviewNote.present
          ? data.reviewNote.value
          : this.reviewNote,
      ownerRepId: data.ownerRepId.present
          ? data.ownerRepId.value
          : this.ownerRepId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalStore(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('territoryId: $territoryId, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('gpsAccuracyM: $gpsAccuracyM, ')
          ..write('locationAdjustedManually: $locationAdjustedManually, ')
          ..write('sizeCode: $sizeCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('hasWarehouse: $hasWarehouse, ')
          ..write('isBenchmark: $isBenchmark, ')
          ..write('businessRating: $businessRating, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('ownerRepId: $ownerRepId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    territoryId,
    address,
    lat,
    lng,
    gpsAccuracyM,
    locationAdjustedManually,
    sizeCode,
    categoryCode,
    hasWarehouse,
    isBenchmark,
    businessRating,
    notes,
    status,
    reviewNote,
    ownerRepId,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalStore &&
          other.id == this.id &&
          other.name == this.name &&
          other.territoryId == this.territoryId &&
          other.address == this.address &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.gpsAccuracyM == this.gpsAccuracyM &&
          other.locationAdjustedManually == this.locationAdjustedManually &&
          other.sizeCode == this.sizeCode &&
          other.categoryCode == this.categoryCode &&
          other.hasWarehouse == this.hasWarehouse &&
          other.isBenchmark == this.isBenchmark &&
          other.businessRating == this.businessRating &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.reviewNote == this.reviewNote &&
          other.ownerRepId == this.ownerRepId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class StoresCompanion extends UpdateCompanion<LocalStore> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> territoryId;
  final Value<String?> address;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double?> gpsAccuracyM;
  final Value<bool> locationAdjustedManually;
  final Value<String> sizeCode;
  final Value<String> categoryCode;
  final Value<bool> hasWarehouse;
  final Value<bool> isBenchmark;
  final Value<int?> businessRating;
  final Value<String?> notes;
  final Value<String> status;
  final Value<String?> reviewNote;
  final Value<String?> ownerRepId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.territoryId = const Value.absent(),
    this.address = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.gpsAccuracyM = const Value.absent(),
    this.locationAdjustedManually = const Value.absent(),
    this.sizeCode = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.hasWarehouse = const Value.absent(),
    this.isBenchmark = const Value.absent(),
    this.businessRating = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.ownerRepId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String name,
    required String territoryId,
    this.address = const Value.absent(),
    required double lat,
    required double lng,
    this.gpsAccuracyM = const Value.absent(),
    this.locationAdjustedManually = const Value.absent(),
    required String sizeCode,
    required String categoryCode,
    this.hasWarehouse = const Value.absent(),
    this.isBenchmark = const Value.absent(),
    this.businessRating = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.reviewNote = const Value.absent(),
    this.ownerRepId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       territoryId = Value(territoryId),
       lat = Value(lat),
       lng = Value(lng),
       sizeCode = Value(sizeCode),
       categoryCode = Value(categoryCode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<LocalStore> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? territoryId,
    Expression<String>? address,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? gpsAccuracyM,
    Expression<bool>? locationAdjustedManually,
    Expression<String>? sizeCode,
    Expression<String>? categoryCode,
    Expression<bool>? hasWarehouse,
    Expression<bool>? isBenchmark,
    Expression<int>? businessRating,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? reviewNote,
    Expression<String>? ownerRepId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (territoryId != null) 'territory_id': territoryId,
      if (address != null) 'address': address,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (gpsAccuracyM != null) 'gps_accuracy_m': gpsAccuracyM,
      if (locationAdjustedManually != null)
        'location_adjusted_manually': locationAdjustedManually,
      if (sizeCode != null) 'size_code': sizeCode,
      if (categoryCode != null) 'category_code': categoryCode,
      if (hasWarehouse != null) 'has_warehouse': hasWarehouse,
      if (isBenchmark != null) 'is_benchmark': isBenchmark,
      if (businessRating != null) 'business_rating': businessRating,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (reviewNote != null) 'review_note': reviewNote,
      if (ownerRepId != null) 'owner_rep_id': ownerRepId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? territoryId,
    Value<String?>? address,
    Value<double>? lat,
    Value<double>? lng,
    Value<double?>? gpsAccuracyM,
    Value<bool>? locationAdjustedManually,
    Value<String>? sizeCode,
    Value<String>? categoryCode,
    Value<bool>? hasWarehouse,
    Value<bool>? isBenchmark,
    Value<int?>? businessRating,
    Value<String?>? notes,
    Value<String>? status,
    Value<String?>? reviewNote,
    Value<String?>? ownerRepId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      territoryId: territoryId ?? this.territoryId,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      gpsAccuracyM: gpsAccuracyM ?? this.gpsAccuracyM,
      locationAdjustedManually:
          locationAdjustedManually ?? this.locationAdjustedManually,
      sizeCode: sizeCode ?? this.sizeCode,
      categoryCode: categoryCode ?? this.categoryCode,
      hasWarehouse: hasWarehouse ?? this.hasWarehouse,
      isBenchmark: isBenchmark ?? this.isBenchmark,
      businessRating: businessRating ?? this.businessRating,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      reviewNote: reviewNote ?? this.reviewNote,
      ownerRepId: ownerRepId ?? this.ownerRepId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (territoryId.present) {
      map['territory_id'] = Variable<String>(territoryId.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (gpsAccuracyM.present) {
      map['gps_accuracy_m'] = Variable<double>(gpsAccuracyM.value);
    }
    if (locationAdjustedManually.present) {
      map['location_adjusted_manually'] = Variable<bool>(
        locationAdjustedManually.value,
      );
    }
    if (sizeCode.present) {
      map['size_code'] = Variable<String>(sizeCode.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<String>(categoryCode.value);
    }
    if (hasWarehouse.present) {
      map['has_warehouse'] = Variable<bool>(hasWarehouse.value);
    }
    if (isBenchmark.present) {
      map['is_benchmark'] = Variable<bool>(isBenchmark.value);
    }
    if (businessRating.present) {
      map['business_rating'] = Variable<int>(businessRating.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reviewNote.present) {
      map['review_note'] = Variable<String>(reviewNote.value);
    }
    if (ownerRepId.present) {
      map['owner_rep_id'] = Variable<String>(ownerRepId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('territoryId: $territoryId, ')
          ..write('address: $address, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('gpsAccuracyM: $gpsAccuracyM, ')
          ..write('locationAdjustedManually: $locationAdjustedManually, ')
          ..write('sizeCode: $sizeCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('hasWarehouse: $hasWarehouse, ')
          ..write('isBenchmark: $isBenchmark, ')
          ..write('businessRating: $businessRating, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('reviewNote: $reviewNote, ')
          ..write('ownerRepId: $ownerRepId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoreContactsTable extends StoreContacts
    with TableInfo<$StoreContactsTable, LocalContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleCodeMeta = const VerificationMeta(
    'roleCode',
  );
  @override
  late final GeneratedColumn<String> roleCode = GeneratedColumn<String>(
    'role_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    fullName,
    phone,
    roleCode,
    isPrimary,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalContact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('role_code')) {
      context.handle(
        _roleCodeMeta,
        roleCode.isAcceptableOrUnknown(data['role_code']!, _roleCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_roleCodeMeta);
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalContact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      roleCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_code'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $StoreContactsTable createAlias(String alias) {
    return $StoreContactsTable(attachedDatabase, alias);
  }
}

class LocalContact extends DataClass implements Insertable<LocalContact> {
  final String id;
  final String storeId;
  final String fullName;
  final String phone;
  final String roleCode;
  final bool isPrimary;
  final DateTime? deletedAt;
  const LocalContact({
    required this.id,
    required this.storeId,
    required this.fullName,
    required this.phone,
    required this.roleCode,
    required this.isPrimary,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['full_name'] = Variable<String>(fullName);
    map['phone'] = Variable<String>(phone);
    map['role_code'] = Variable<String>(roleCode);
    map['is_primary'] = Variable<bool>(isPrimary);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StoreContactsCompanion toCompanion(bool nullToAbsent) {
    return StoreContactsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      fullName: Value(fullName),
      phone: Value(phone),
      roleCode: Value(roleCode),
      isPrimary: Value(isPrimary),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalContact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalContact(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String>(json['phone']),
      roleCode: serializer.fromJson<String>(json['roleCode']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String>(phone),
      'roleCode': serializer.toJson<String>(roleCode),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalContact copyWith({
    String? id,
    String? storeId,
    String? fullName,
    String? phone,
    String? roleCode,
    bool? isPrimary,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalContact(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    roleCode: roleCode ?? this.roleCode,
    isPrimary: isPrimary ?? this.isPrimary,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalContact copyWithCompanion(StoreContactsCompanion data) {
    return LocalContact(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      roleCode: data.roleCode.present ? data.roleCode.value : this.roleCode,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalContact(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('roleCode: $roleCode, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storeId, fullName, phone, roleCode, isPrimary, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalContact &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.roleCode == this.roleCode &&
          other.isPrimary == this.isPrimary &&
          other.deletedAt == this.deletedAt);
}

class StoreContactsCompanion extends UpdateCompanion<LocalContact> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> fullName;
  final Value<String> phone;
  final Value<String> roleCode;
  final Value<bool> isPrimary;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StoreContactsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.roleCode = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreContactsCompanion.insert({
    required String id,
    required String storeId,
    required String fullName,
    required String phone,
    required String roleCode,
    this.isPrimary = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       fullName = Value(fullName),
       phone = Value(phone),
       roleCode = Value(roleCode);
  static Insertable<LocalContact> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? roleCode,
    Expression<bool>? isPrimary,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (roleCode != null) 'role_code': roleCode,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreContactsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? fullName,
    Value<String>? phone,
    Value<String>? roleCode,
    Value<bool>? isPrimary,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return StoreContactsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      roleCode: roleCode ?? this.roleCode,
      isPrimary: isPrimary ?? this.isPrimary,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (roleCode.present) {
      map['role_code'] = Variable<String>(roleCode.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreContactsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('roleCode: $roleCode, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitsTable extends Visits with TableInfo<$VisitsTable, LocalVisit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repIdMeta = const VerificationMeta('repId');
  @override
  late final GeneratedColumn<String> repId = GeneratedColumn<String>(
    'rep_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repNameMeta = const VerificationMeta(
    'repName',
  );
  @override
  late final GeneratedColumn<String> repName = GeneratedColumn<String>(
    'rep_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkInAtMeta = const VerificationMeta(
    'checkInAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInAt = GeneratedColumn<DateTime>(
    'check_in_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInLatMeta = const VerificationMeta(
    'checkInLat',
  );
  @override
  late final GeneratedColumn<double> checkInLat = GeneratedColumn<double>(
    'check_in_lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInLngMeta = const VerificationMeta(
    'checkInLng',
  );
  @override
  late final GeneratedColumn<double> checkInLng = GeneratedColumn<double>(
    'check_in_lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInAccuracyMMeta = const VerificationMeta(
    'checkInAccuracyM',
  );
  @override
  late final GeneratedColumn<double> checkInAccuracyM = GeneratedColumn<double>(
    'check_in_accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkInDistanceMMeta = const VerificationMeta(
    'checkInDistanceM',
  );
  @override
  late final GeneratedColumn<double> checkInDistanceM = GeneratedColumn<double>(
    'check_in_distance_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkOutAtMeta = const VerificationMeta(
    'checkOutAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkOutAt = GeneratedColumn<DateTime>(
    'check_out_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkOutLatMeta = const VerificationMeta(
    'checkOutLat',
  );
  @override
  late final GeneratedColumn<double> checkOutLat = GeneratedColumn<double>(
    'check_out_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkOutLngMeta = const VerificationMeta(
    'checkOutLng',
  );
  @override
  late final GeneratedColumn<double> checkOutLng = GeneratedColumn<double>(
    'check_out_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cooperationLevelMeta = const VerificationMeta(
    'cooperationLevel',
  );
  @override
  late final GeneratedColumn<int> cooperationLevel = GeneratedColumn<int>(
    'cooperation_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoClosedMeta = const VerificationMeta(
    'autoClosed',
  );
  @override
  late final GeneratedColumn<bool> autoClosed = GeneratedColumn<bool>(
    'auto_closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_closed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    repId,
    repName,
    checkInAt,
    checkInLat,
    checkInLng,
    checkInAccuracyM,
    checkInDistanceM,
    checkOutAt,
    checkOutLat,
    checkOutLng,
    cooperationLevel,
    summary,
    autoClosed,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalVisit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('rep_id')) {
      context.handle(
        _repIdMeta,
        repId.isAcceptableOrUnknown(data['rep_id']!, _repIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repIdMeta);
    }
    if (data.containsKey('rep_name')) {
      context.handle(
        _repNameMeta,
        repName.isAcceptableOrUnknown(data['rep_name']!, _repNameMeta),
      );
    }
    if (data.containsKey('check_in_at')) {
      context.handle(
        _checkInAtMeta,
        checkInAt.isAcceptableOrUnknown(data['check_in_at']!, _checkInAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkInAtMeta);
    }
    if (data.containsKey('check_in_lat')) {
      context.handle(
        _checkInLatMeta,
        checkInLat.isAcceptableOrUnknown(
          data['check_in_lat']!,
          _checkInLatMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkInLatMeta);
    }
    if (data.containsKey('check_in_lng')) {
      context.handle(
        _checkInLngMeta,
        checkInLng.isAcceptableOrUnknown(
          data['check_in_lng']!,
          _checkInLngMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkInLngMeta);
    }
    if (data.containsKey('check_in_accuracy_m')) {
      context.handle(
        _checkInAccuracyMMeta,
        checkInAccuracyM.isAcceptableOrUnknown(
          data['check_in_accuracy_m']!,
          _checkInAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('check_in_distance_m')) {
      context.handle(
        _checkInDistanceMMeta,
        checkInDistanceM.isAcceptableOrUnknown(
          data['check_in_distance_m']!,
          _checkInDistanceMMeta,
        ),
      );
    }
    if (data.containsKey('check_out_at')) {
      context.handle(
        _checkOutAtMeta,
        checkOutAt.isAcceptableOrUnknown(
          data['check_out_at']!,
          _checkOutAtMeta,
        ),
      );
    }
    if (data.containsKey('check_out_lat')) {
      context.handle(
        _checkOutLatMeta,
        checkOutLat.isAcceptableOrUnknown(
          data['check_out_lat']!,
          _checkOutLatMeta,
        ),
      );
    }
    if (data.containsKey('check_out_lng')) {
      context.handle(
        _checkOutLngMeta,
        checkOutLng.isAcceptableOrUnknown(
          data['check_out_lng']!,
          _checkOutLngMeta,
        ),
      );
    }
    if (data.containsKey('cooperation_level')) {
      context.handle(
        _cooperationLevelMeta,
        cooperationLevel.isAcceptableOrUnknown(
          data['cooperation_level']!,
          _cooperationLevelMeta,
        ),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('auto_closed')) {
      context.handle(
        _autoClosedMeta,
        autoClosed.isAcceptableOrUnknown(data['auto_closed']!, _autoClosedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalVisit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalVisit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      repId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rep_id'],
      )!,
      repName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rep_name'],
      ),
      checkInAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_at'],
      )!,
      checkInLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_in_lat'],
      )!,
      checkInLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_in_lng'],
      )!,
      checkInAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_in_accuracy_m'],
      ),
      checkInDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_in_distance_m'],
      ),
      checkOutAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_out_at'],
      ),
      checkOutLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_out_lat'],
      ),
      checkOutLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}check_out_lng'],
      ),
      cooperationLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cooperation_level'],
      ),
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      autoClosed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_closed'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $VisitsTable createAlias(String alias) {
    return $VisitsTable(attachedDatabase, alias);
  }
}

class LocalVisit extends DataClass implements Insertable<LocalVisit> {
  final String id;
  final String storeId;
  final String repId;
  final String? repName;
  final DateTime checkInAt;
  final double checkInLat;
  final double checkInLng;
  final double? checkInAccuracyM;
  final double? checkInDistanceM;
  final DateTime? checkOutAt;
  final double? checkOutLat;
  final double? checkOutLng;
  final int? cooperationLevel;
  final String? summary;
  final bool autoClosed;
  final DateTime? deletedAt;
  const LocalVisit({
    required this.id,
    required this.storeId,
    required this.repId,
    this.repName,
    required this.checkInAt,
    required this.checkInLat,
    required this.checkInLng,
    this.checkInAccuracyM,
    this.checkInDistanceM,
    this.checkOutAt,
    this.checkOutLat,
    this.checkOutLng,
    this.cooperationLevel,
    this.summary,
    required this.autoClosed,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    map['rep_id'] = Variable<String>(repId);
    if (!nullToAbsent || repName != null) {
      map['rep_name'] = Variable<String>(repName);
    }
    map['check_in_at'] = Variable<DateTime>(checkInAt);
    map['check_in_lat'] = Variable<double>(checkInLat);
    map['check_in_lng'] = Variable<double>(checkInLng);
    if (!nullToAbsent || checkInAccuracyM != null) {
      map['check_in_accuracy_m'] = Variable<double>(checkInAccuracyM);
    }
    if (!nullToAbsent || checkInDistanceM != null) {
      map['check_in_distance_m'] = Variable<double>(checkInDistanceM);
    }
    if (!nullToAbsent || checkOutAt != null) {
      map['check_out_at'] = Variable<DateTime>(checkOutAt);
    }
    if (!nullToAbsent || checkOutLat != null) {
      map['check_out_lat'] = Variable<double>(checkOutLat);
    }
    if (!nullToAbsent || checkOutLng != null) {
      map['check_out_lng'] = Variable<double>(checkOutLng);
    }
    if (!nullToAbsent || cooperationLevel != null) {
      map['cooperation_level'] = Variable<int>(cooperationLevel);
    }
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    map['auto_closed'] = Variable<bool>(autoClosed);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  VisitsCompanion toCompanion(bool nullToAbsent) {
    return VisitsCompanion(
      id: Value(id),
      storeId: Value(storeId),
      repId: Value(repId),
      repName: repName == null && nullToAbsent
          ? const Value.absent()
          : Value(repName),
      checkInAt: Value(checkInAt),
      checkInLat: Value(checkInLat),
      checkInLng: Value(checkInLng),
      checkInAccuracyM: checkInAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInAccuracyM),
      checkInDistanceM: checkInDistanceM == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInDistanceM),
      checkOutAt: checkOutAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutAt),
      checkOutLat: checkOutLat == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutLat),
      checkOutLng: checkOutLng == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutLng),
      cooperationLevel: cooperationLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(cooperationLevel),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      autoClosed: Value(autoClosed),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalVisit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalVisit(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      repId: serializer.fromJson<String>(json['repId']),
      repName: serializer.fromJson<String?>(json['repName']),
      checkInAt: serializer.fromJson<DateTime>(json['checkInAt']),
      checkInLat: serializer.fromJson<double>(json['checkInLat']),
      checkInLng: serializer.fromJson<double>(json['checkInLng']),
      checkInAccuracyM: serializer.fromJson<double?>(json['checkInAccuracyM']),
      checkInDistanceM: serializer.fromJson<double?>(json['checkInDistanceM']),
      checkOutAt: serializer.fromJson<DateTime?>(json['checkOutAt']),
      checkOutLat: serializer.fromJson<double?>(json['checkOutLat']),
      checkOutLng: serializer.fromJson<double?>(json['checkOutLng']),
      cooperationLevel: serializer.fromJson<int?>(json['cooperationLevel']),
      summary: serializer.fromJson<String?>(json['summary']),
      autoClosed: serializer.fromJson<bool>(json['autoClosed']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'repId': serializer.toJson<String>(repId),
      'repName': serializer.toJson<String?>(repName),
      'checkInAt': serializer.toJson<DateTime>(checkInAt),
      'checkInLat': serializer.toJson<double>(checkInLat),
      'checkInLng': serializer.toJson<double>(checkInLng),
      'checkInAccuracyM': serializer.toJson<double?>(checkInAccuracyM),
      'checkInDistanceM': serializer.toJson<double?>(checkInDistanceM),
      'checkOutAt': serializer.toJson<DateTime?>(checkOutAt),
      'checkOutLat': serializer.toJson<double?>(checkOutLat),
      'checkOutLng': serializer.toJson<double?>(checkOutLng),
      'cooperationLevel': serializer.toJson<int?>(cooperationLevel),
      'summary': serializer.toJson<String?>(summary),
      'autoClosed': serializer.toJson<bool>(autoClosed),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalVisit copyWith({
    String? id,
    String? storeId,
    String? repId,
    Value<String?> repName = const Value.absent(),
    DateTime? checkInAt,
    double? checkInLat,
    double? checkInLng,
    Value<double?> checkInAccuracyM = const Value.absent(),
    Value<double?> checkInDistanceM = const Value.absent(),
    Value<DateTime?> checkOutAt = const Value.absent(),
    Value<double?> checkOutLat = const Value.absent(),
    Value<double?> checkOutLng = const Value.absent(),
    Value<int?> cooperationLevel = const Value.absent(),
    Value<String?> summary = const Value.absent(),
    bool? autoClosed,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalVisit(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    repId: repId ?? this.repId,
    repName: repName.present ? repName.value : this.repName,
    checkInAt: checkInAt ?? this.checkInAt,
    checkInLat: checkInLat ?? this.checkInLat,
    checkInLng: checkInLng ?? this.checkInLng,
    checkInAccuracyM: checkInAccuracyM.present
        ? checkInAccuracyM.value
        : this.checkInAccuracyM,
    checkInDistanceM: checkInDistanceM.present
        ? checkInDistanceM.value
        : this.checkInDistanceM,
    checkOutAt: checkOutAt.present ? checkOutAt.value : this.checkOutAt,
    checkOutLat: checkOutLat.present ? checkOutLat.value : this.checkOutLat,
    checkOutLng: checkOutLng.present ? checkOutLng.value : this.checkOutLng,
    cooperationLevel: cooperationLevel.present
        ? cooperationLevel.value
        : this.cooperationLevel,
    summary: summary.present ? summary.value : this.summary,
    autoClosed: autoClosed ?? this.autoClosed,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalVisit copyWithCompanion(VisitsCompanion data) {
    return LocalVisit(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      repId: data.repId.present ? data.repId.value : this.repId,
      repName: data.repName.present ? data.repName.value : this.repName,
      checkInAt: data.checkInAt.present ? data.checkInAt.value : this.checkInAt,
      checkInLat: data.checkInLat.present
          ? data.checkInLat.value
          : this.checkInLat,
      checkInLng: data.checkInLng.present
          ? data.checkInLng.value
          : this.checkInLng,
      checkInAccuracyM: data.checkInAccuracyM.present
          ? data.checkInAccuracyM.value
          : this.checkInAccuracyM,
      checkInDistanceM: data.checkInDistanceM.present
          ? data.checkInDistanceM.value
          : this.checkInDistanceM,
      checkOutAt: data.checkOutAt.present
          ? data.checkOutAt.value
          : this.checkOutAt,
      checkOutLat: data.checkOutLat.present
          ? data.checkOutLat.value
          : this.checkOutLat,
      checkOutLng: data.checkOutLng.present
          ? data.checkOutLng.value
          : this.checkOutLng,
      cooperationLevel: data.cooperationLevel.present
          ? data.cooperationLevel.value
          : this.cooperationLevel,
      summary: data.summary.present ? data.summary.value : this.summary,
      autoClosed: data.autoClosed.present
          ? data.autoClosed.value
          : this.autoClosed,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalVisit(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('repId: $repId, ')
          ..write('repName: $repName, ')
          ..write('checkInAt: $checkInAt, ')
          ..write('checkInLat: $checkInLat, ')
          ..write('checkInLng: $checkInLng, ')
          ..write('checkInAccuracyM: $checkInAccuracyM, ')
          ..write('checkInDistanceM: $checkInDistanceM, ')
          ..write('checkOutAt: $checkOutAt, ')
          ..write('checkOutLat: $checkOutLat, ')
          ..write('checkOutLng: $checkOutLng, ')
          ..write('cooperationLevel: $cooperationLevel, ')
          ..write('summary: $summary, ')
          ..write('autoClosed: $autoClosed, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    repId,
    repName,
    checkInAt,
    checkInLat,
    checkInLng,
    checkInAccuracyM,
    checkInDistanceM,
    checkOutAt,
    checkOutLat,
    checkOutLng,
    cooperationLevel,
    summary,
    autoClosed,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalVisit &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.repId == this.repId &&
          other.repName == this.repName &&
          other.checkInAt == this.checkInAt &&
          other.checkInLat == this.checkInLat &&
          other.checkInLng == this.checkInLng &&
          other.checkInAccuracyM == this.checkInAccuracyM &&
          other.checkInDistanceM == this.checkInDistanceM &&
          other.checkOutAt == this.checkOutAt &&
          other.checkOutLat == this.checkOutLat &&
          other.checkOutLng == this.checkOutLng &&
          other.cooperationLevel == this.cooperationLevel &&
          other.summary == this.summary &&
          other.autoClosed == this.autoClosed &&
          other.deletedAt == this.deletedAt);
}

class VisitsCompanion extends UpdateCompanion<LocalVisit> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String> repId;
  final Value<String?> repName;
  final Value<DateTime> checkInAt;
  final Value<double> checkInLat;
  final Value<double> checkInLng;
  final Value<double?> checkInAccuracyM;
  final Value<double?> checkInDistanceM;
  final Value<DateTime?> checkOutAt;
  final Value<double?> checkOutLat;
  final Value<double?> checkOutLng;
  final Value<int?> cooperationLevel;
  final Value<String?> summary;
  final Value<bool> autoClosed;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const VisitsCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.repId = const Value.absent(),
    this.repName = const Value.absent(),
    this.checkInAt = const Value.absent(),
    this.checkInLat = const Value.absent(),
    this.checkInLng = const Value.absent(),
    this.checkInAccuracyM = const Value.absent(),
    this.checkInDistanceM = const Value.absent(),
    this.checkOutAt = const Value.absent(),
    this.checkOutLat = const Value.absent(),
    this.checkOutLng = const Value.absent(),
    this.cooperationLevel = const Value.absent(),
    this.summary = const Value.absent(),
    this.autoClosed = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitsCompanion.insert({
    required String id,
    required String storeId,
    required String repId,
    this.repName = const Value.absent(),
    required DateTime checkInAt,
    required double checkInLat,
    required double checkInLng,
    this.checkInAccuracyM = const Value.absent(),
    this.checkInDistanceM = const Value.absent(),
    this.checkOutAt = const Value.absent(),
    this.checkOutLat = const Value.absent(),
    this.checkOutLng = const Value.absent(),
    this.cooperationLevel = const Value.absent(),
    this.summary = const Value.absent(),
    this.autoClosed = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       repId = Value(repId),
       checkInAt = Value(checkInAt),
       checkInLat = Value(checkInLat),
       checkInLng = Value(checkInLng);
  static Insertable<LocalVisit> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? repId,
    Expression<String>? repName,
    Expression<DateTime>? checkInAt,
    Expression<double>? checkInLat,
    Expression<double>? checkInLng,
    Expression<double>? checkInAccuracyM,
    Expression<double>? checkInDistanceM,
    Expression<DateTime>? checkOutAt,
    Expression<double>? checkOutLat,
    Expression<double>? checkOutLng,
    Expression<int>? cooperationLevel,
    Expression<String>? summary,
    Expression<bool>? autoClosed,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (repId != null) 'rep_id': repId,
      if (repName != null) 'rep_name': repName,
      if (checkInAt != null) 'check_in_at': checkInAt,
      if (checkInLat != null) 'check_in_lat': checkInLat,
      if (checkInLng != null) 'check_in_lng': checkInLng,
      if (checkInAccuracyM != null) 'check_in_accuracy_m': checkInAccuracyM,
      if (checkInDistanceM != null) 'check_in_distance_m': checkInDistanceM,
      if (checkOutAt != null) 'check_out_at': checkOutAt,
      if (checkOutLat != null) 'check_out_lat': checkOutLat,
      if (checkOutLng != null) 'check_out_lng': checkOutLng,
      if (cooperationLevel != null) 'cooperation_level': cooperationLevel,
      if (summary != null) 'summary': summary,
      if (autoClosed != null) 'auto_closed': autoClosed,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitsCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String>? repId,
    Value<String?>? repName,
    Value<DateTime>? checkInAt,
    Value<double>? checkInLat,
    Value<double>? checkInLng,
    Value<double?>? checkInAccuracyM,
    Value<double?>? checkInDistanceM,
    Value<DateTime?>? checkOutAt,
    Value<double?>? checkOutLat,
    Value<double?>? checkOutLng,
    Value<int?>? cooperationLevel,
    Value<String?>? summary,
    Value<bool>? autoClosed,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return VisitsCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      repId: repId ?? this.repId,
      repName: repName ?? this.repName,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInLat: checkInLat ?? this.checkInLat,
      checkInLng: checkInLng ?? this.checkInLng,
      checkInAccuracyM: checkInAccuracyM ?? this.checkInAccuracyM,
      checkInDistanceM: checkInDistanceM ?? this.checkInDistanceM,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutLat: checkOutLat ?? this.checkOutLat,
      checkOutLng: checkOutLng ?? this.checkOutLng,
      cooperationLevel: cooperationLevel ?? this.cooperationLevel,
      summary: summary ?? this.summary,
      autoClosed: autoClosed ?? this.autoClosed,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (repId.present) {
      map['rep_id'] = Variable<String>(repId.value);
    }
    if (repName.present) {
      map['rep_name'] = Variable<String>(repName.value);
    }
    if (checkInAt.present) {
      map['check_in_at'] = Variable<DateTime>(checkInAt.value);
    }
    if (checkInLat.present) {
      map['check_in_lat'] = Variable<double>(checkInLat.value);
    }
    if (checkInLng.present) {
      map['check_in_lng'] = Variable<double>(checkInLng.value);
    }
    if (checkInAccuracyM.present) {
      map['check_in_accuracy_m'] = Variable<double>(checkInAccuracyM.value);
    }
    if (checkInDistanceM.present) {
      map['check_in_distance_m'] = Variable<double>(checkInDistanceM.value);
    }
    if (checkOutAt.present) {
      map['check_out_at'] = Variable<DateTime>(checkOutAt.value);
    }
    if (checkOutLat.present) {
      map['check_out_lat'] = Variable<double>(checkOutLat.value);
    }
    if (checkOutLng.present) {
      map['check_out_lng'] = Variable<double>(checkOutLng.value);
    }
    if (cooperationLevel.present) {
      map['cooperation_level'] = Variable<int>(cooperationLevel.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (autoClosed.present) {
      map['auto_closed'] = Variable<bool>(autoClosed.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitsCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('repId: $repId, ')
          ..write('repName: $repName, ')
          ..write('checkInAt: $checkInAt, ')
          ..write('checkInLat: $checkInLat, ')
          ..write('checkInLng: $checkInLng, ')
          ..write('checkInAccuracyM: $checkInAccuracyM, ')
          ..write('checkInDistanceM: $checkInDistanceM, ')
          ..write('checkOutAt: $checkOutAt, ')
          ..write('checkOutLat: $checkOutLat, ')
          ..write('checkOutLng: $checkOutLng, ')
          ..write('cooperationLevel: $cooperationLevel, ')
          ..write('summary: $summary, ')
          ..write('autoClosed: $autoClosed, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, LocalPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenLatMeta = const VerificationMeta(
    'takenLat',
  );
  @override
  late final GeneratedColumn<double> takenLat = GeneratedColumn<double>(
    'taken_lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takenLngMeta = const VerificationMeta(
    'takenLng',
  );
  @override
  late final GeneratedColumn<double> takenLng = GeneratedColumn<double>(
    'taken_lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedMeta = const VerificationMeta(
    'uploaded',
  );
  @override
  late final GeneratedColumn<bool> uploaded = GeneratedColumn<bool>(
    'uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _uploadErrorMeta = const VerificationMeta(
    'uploadError',
  );
  @override
  late final GeneratedColumn<String> uploadError = GeneratedColumn<String>(
    'upload_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    visitId,
    kind,
    takenAt,
    takenLat,
    takenLng,
    width,
    height,
    bytes,
    localPath,
    uploaded,
    uploadError,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_storeIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('taken_lat')) {
      context.handle(
        _takenLatMeta,
        takenLat.isAcceptableOrUnknown(data['taken_lat']!, _takenLatMeta),
      );
    }
    if (data.containsKey('taken_lng')) {
      context.handle(
        _takenLngMeta,
        takenLng.isAcceptableOrUnknown(data['taken_lng']!, _takenLngMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('uploaded')) {
      context.handle(
        _uploadedMeta,
        uploaded.isAcceptableOrUnknown(data['uploaded']!, _uploadedMeta),
      );
    }
    if (data.containsKey('upload_error')) {
      context.handle(
        _uploadErrorMeta,
        uploadError.isAcceptableOrUnknown(
          data['upload_error']!,
          _uploadErrorMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      takenLat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}taken_lat'],
      ),
      takenLng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}taken_lng'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      uploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded'],
      )!,
      uploadError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_error'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class LocalPhoto extends DataClass implements Insertable<LocalPhoto> {
  final String id;
  final String storeId;
  final String? visitId;
  final String kind;
  final DateTime takenAt;
  final double? takenLat;
  final double? takenLng;
  final int? width;
  final int? height;
  final int? bytes;

  /// File on this device; null for photos that came from the server.
  final String? localPath;

  /// True once the binary is on the server (always true for pulled photos).
  final bool uploaded;
  final String? uploadError;
  final DateTime? deletedAt;
  const LocalPhoto({
    required this.id,
    required this.storeId,
    this.visitId,
    required this.kind,
    required this.takenAt,
    this.takenLat,
    this.takenLng,
    this.width,
    this.height,
    this.bytes,
    this.localPath,
    required this.uploaded,
    this.uploadError,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['store_id'] = Variable<String>(storeId);
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    map['kind'] = Variable<String>(kind);
    map['taken_at'] = Variable<DateTime>(takenAt);
    if (!nullToAbsent || takenLat != null) {
      map['taken_lat'] = Variable<double>(takenLat);
    }
    if (!nullToAbsent || takenLng != null) {
      map['taken_lng'] = Variable<double>(takenLng);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || bytes != null) {
      map['bytes'] = Variable<int>(bytes);
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    map['uploaded'] = Variable<bool>(uploaded);
    if (!nullToAbsent || uploadError != null) {
      map['upload_error'] = Variable<String>(uploadError);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      id: Value(id),
      storeId: Value(storeId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      kind: Value(kind),
      takenAt: Value(takenAt),
      takenLat: takenLat == null && nullToAbsent
          ? const Value.absent()
          : Value(takenLat),
      takenLng: takenLng == null && nullToAbsent
          ? const Value.absent()
          : Value(takenLng),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      bytes: bytes == null && nullToAbsent
          ? const Value.absent()
          : Value(bytes),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      uploaded: Value(uploaded),
      uploadError: uploadError == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadError),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPhoto(
      id: serializer.fromJson<String>(json['id']),
      storeId: serializer.fromJson<String>(json['storeId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      kind: serializer.fromJson<String>(json['kind']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      takenLat: serializer.fromJson<double?>(json['takenLat']),
      takenLng: serializer.fromJson<double?>(json['takenLng']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      bytes: serializer.fromJson<int?>(json['bytes']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      uploaded: serializer.fromJson<bool>(json['uploaded']),
      uploadError: serializer.fromJson<String?>(json['uploadError']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'storeId': serializer.toJson<String>(storeId),
      'visitId': serializer.toJson<String?>(visitId),
      'kind': serializer.toJson<String>(kind),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'takenLat': serializer.toJson<double?>(takenLat),
      'takenLng': serializer.toJson<double?>(takenLng),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'bytes': serializer.toJson<int?>(bytes),
      'localPath': serializer.toJson<String?>(localPath),
      'uploaded': serializer.toJson<bool>(uploaded),
      'uploadError': serializer.toJson<String?>(uploadError),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalPhoto copyWith({
    String? id,
    String? storeId,
    Value<String?> visitId = const Value.absent(),
    String? kind,
    DateTime? takenAt,
    Value<double?> takenLat = const Value.absent(),
    Value<double?> takenLng = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<int?> bytes = const Value.absent(),
    Value<String?> localPath = const Value.absent(),
    bool? uploaded,
    Value<String?> uploadError = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalPhoto(
    id: id ?? this.id,
    storeId: storeId ?? this.storeId,
    visitId: visitId.present ? visitId.value : this.visitId,
    kind: kind ?? this.kind,
    takenAt: takenAt ?? this.takenAt,
    takenLat: takenLat.present ? takenLat.value : this.takenLat,
    takenLng: takenLng.present ? takenLng.value : this.takenLng,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    bytes: bytes.present ? bytes.value : this.bytes,
    localPath: localPath.present ? localPath.value : this.localPath,
    uploaded: uploaded ?? this.uploaded,
    uploadError: uploadError.present ? uploadError.value : this.uploadError,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalPhoto copyWithCompanion(PhotosCompanion data) {
    return LocalPhoto(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      kind: data.kind.present ? data.kind.value : this.kind,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      takenLat: data.takenLat.present ? data.takenLat.value : this.takenLat,
      takenLng: data.takenLng.present ? data.takenLng.value : this.takenLng,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      uploaded: data.uploaded.present ? data.uploaded.value : this.uploaded,
      uploadError: data.uploadError.present
          ? data.uploadError.value
          : this.uploadError,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPhoto(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('visitId: $visitId, ')
          ..write('kind: $kind, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenLat: $takenLat, ')
          ..write('takenLng: $takenLng, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('bytes: $bytes, ')
          ..write('localPath: $localPath, ')
          ..write('uploaded: $uploaded, ')
          ..write('uploadError: $uploadError, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    visitId,
    kind,
    takenAt,
    takenLat,
    takenLng,
    width,
    height,
    bytes,
    localPath,
    uploaded,
    uploadError,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPhoto &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.visitId == this.visitId &&
          other.kind == this.kind &&
          other.takenAt == this.takenAt &&
          other.takenLat == this.takenLat &&
          other.takenLng == this.takenLng &&
          other.width == this.width &&
          other.height == this.height &&
          other.bytes == this.bytes &&
          other.localPath == this.localPath &&
          other.uploaded == this.uploaded &&
          other.uploadError == this.uploadError &&
          other.deletedAt == this.deletedAt);
}

class PhotosCompanion extends UpdateCompanion<LocalPhoto> {
  final Value<String> id;
  final Value<String> storeId;
  final Value<String?> visitId;
  final Value<String> kind;
  final Value<DateTime> takenAt;
  final Value<double?> takenLat;
  final Value<double?> takenLng;
  final Value<int?> width;
  final Value<int?> height;
  final Value<int?> bytes;
  final Value<String?> localPath;
  final Value<bool> uploaded;
  final Value<String?> uploadError;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PhotosCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.kind = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.takenLat = const Value.absent(),
    this.takenLng = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.bytes = const Value.absent(),
    this.localPath = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.uploadError = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotosCompanion.insert({
    required String id,
    required String storeId,
    this.visitId = const Value.absent(),
    required String kind,
    required DateTime takenAt,
    this.takenLat = const Value.absent(),
    this.takenLng = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.bytes = const Value.absent(),
    this.localPath = const Value.absent(),
    this.uploaded = const Value.absent(),
    this.uploadError = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       storeId = Value(storeId),
       kind = Value(kind),
       takenAt = Value(takenAt);
  static Insertable<LocalPhoto> custom({
    Expression<String>? id,
    Expression<String>? storeId,
    Expression<String>? visitId,
    Expression<String>? kind,
    Expression<DateTime>? takenAt,
    Expression<double>? takenLat,
    Expression<double>? takenLng,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? bytes,
    Expression<String>? localPath,
    Expression<bool>? uploaded,
    Expression<String>? uploadError,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (visitId != null) 'visit_id': visitId,
      if (kind != null) 'kind': kind,
      if (takenAt != null) 'taken_at': takenAt,
      if (takenLat != null) 'taken_lat': takenLat,
      if (takenLng != null) 'taken_lng': takenLng,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (bytes != null) 'bytes': bytes,
      if (localPath != null) 'local_path': localPath,
      if (uploaded != null) 'uploaded': uploaded,
      if (uploadError != null) 'upload_error': uploadError,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? storeId,
    Value<String?>? visitId,
    Value<String>? kind,
    Value<DateTime>? takenAt,
    Value<double?>? takenLat,
    Value<double?>? takenLng,
    Value<int?>? width,
    Value<int?>? height,
    Value<int?>? bytes,
    Value<String?>? localPath,
    Value<bool>? uploaded,
    Value<String?>? uploadError,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PhotosCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      visitId: visitId ?? this.visitId,
      kind: kind ?? this.kind,
      takenAt: takenAt ?? this.takenAt,
      takenLat: takenLat ?? this.takenLat,
      takenLng: takenLng ?? this.takenLng,
      width: width ?? this.width,
      height: height ?? this.height,
      bytes: bytes ?? this.bytes,
      localPath: localPath ?? this.localPath,
      uploaded: uploaded ?? this.uploaded,
      uploadError: uploadError ?? this.uploadError,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (takenLat.present) {
      map['taken_lat'] = Variable<double>(takenLat.value);
    }
    if (takenLng.present) {
      map['taken_lng'] = Variable<double>(takenLng.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (uploaded.present) {
      map['uploaded'] = Variable<bool>(uploaded.value);
    }
    if (uploadError.present) {
      map['upload_error'] = Variable<String>(uploadError.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhotosCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('visitId: $visitId, ')
          ..write('kind: $kind, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenLat: $takenLat, ')
          ..write('takenLng: $takenLng, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('bytes: $bytes, ')
          ..write('localPath: $localPath, ')
          ..write('uploaded: $uploaded, ')
          ..write('uploadError: $uploadError, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, LocalTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _territoryIdMeta = const VerificationMeta(
    'territoryId',
  );
  @override
  late final GeneratedColumn<String> territoryId = GeneratedColumn<String>(
    'territory_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('normal'),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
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
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedVisitIdMeta = const VerificationMeta(
    'completedVisitId',
  );
  @override
  late final GeneratedColumn<String> completedVisitId = GeneratedColumn<String>(
    'completed_visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    description,
    storeId,
    territoryId,
    priority,
    dueDate,
    status,
    completedAt,
    completedVisitId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('territory_id')) {
      context.handle(
        _territoryIdMeta,
        territoryId.isAcceptableOrUnknown(
          data['territory_id']!,
          _territoryIdMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('completed_visit_id')) {
      context.handle(
        _completedVisitIdMeta,
        completedVisitId.isAcceptableOrUnknown(
          data['completed_visit_id']!,
          _completedVisitIdMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      ),
      territoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}territory_id'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      completedVisitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_visit_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class LocalTask extends DataClass implements Insertable<LocalTask> {
  final String id;
  final String type;
  final String title;
  final String? description;
  final String? storeId;
  final String? territoryId;
  final String priority;
  final String? dueDate;
  final String status;
  final DateTime? completedAt;
  final String? completedVisitId;
  final DateTime? deletedAt;
  const LocalTask({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.storeId,
    this.territoryId,
    required this.priority,
    this.dueDate,
    required this.status,
    this.completedAt,
    this.completedVisitId,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<String>(storeId);
    }
    if (!nullToAbsent || territoryId != null) {
      map['territory_id'] = Variable<String>(territoryId);
    }
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || completedVisitId != null) {
      map['completed_visit_id'] = Variable<String>(completedVisitId);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      territoryId: territoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(territoryId),
      priority: Value(priority),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      status: Value(status),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      completedVisitId: completedVisitId == null && nullToAbsent
          ? const Value.absent()
          : Value(completedVisitId),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTask(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      storeId: serializer.fromJson<String?>(json['storeId']),
      territoryId: serializer.fromJson<String?>(json['territoryId']),
      priority: serializer.fromJson<String>(json['priority']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      completedVisitId: serializer.fromJson<String?>(json['completedVisitId']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'storeId': serializer.toJson<String?>(storeId),
      'territoryId': serializer.toJson<String?>(territoryId),
      'priority': serializer.toJson<String>(priority),
      'dueDate': serializer.toJson<String?>(dueDate),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'completedVisitId': serializer.toJson<String?>(completedVisitId),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalTask copyWith({
    String? id,
    String? type,
    String? title,
    Value<String?> description = const Value.absent(),
    Value<String?> storeId = const Value.absent(),
    Value<String?> territoryId = const Value.absent(),
    String? priority,
    Value<String?> dueDate = const Value.absent(),
    String? status,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> completedVisitId = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalTask(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    storeId: storeId.present ? storeId.value : this.storeId,
    territoryId: territoryId.present ? territoryId.value : this.territoryId,
    priority: priority ?? this.priority,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    status: status ?? this.status,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    completedVisitId: completedVisitId.present
        ? completedVisitId.value
        : this.completedVisitId,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalTask copyWithCompanion(TasksCompanion data) {
    return LocalTask(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      territoryId: data.territoryId.present
          ? data.territoryId.value
          : this.territoryId,
      priority: data.priority.present ? data.priority.value : this.priority,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      completedVisitId: data.completedVisitId.present
          ? data.completedVisitId.value
          : this.completedVisitId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTask(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('storeId: $storeId, ')
          ..write('territoryId: $territoryId, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('completedVisitId: $completedVisitId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    description,
    storeId,
    territoryId,
    priority,
    dueDate,
    status,
    completedAt,
    completedVisitId,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTask &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.description == this.description &&
          other.storeId == this.storeId &&
          other.territoryId == this.territoryId &&
          other.priority == this.priority &&
          other.dueDate == this.dueDate &&
          other.status == this.status &&
          other.completedAt == this.completedAt &&
          other.completedVisitId == this.completedVisitId &&
          other.deletedAt == this.deletedAt);
}

class TasksCompanion extends UpdateCompanion<LocalTask> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String?> description;
  final Value<String?> storeId;
  final Value<String?> territoryId;
  final Value<String> priority;
  final Value<String?> dueDate;
  final Value<String> status;
  final Value<DateTime?> completedAt;
  final Value<String?> completedVisitId;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.storeId = const Value.absent(),
    this.territoryId = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.completedVisitId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String type,
    required String title,
    this.description = const Value.absent(),
    this.storeId = const Value.absent(),
    this.territoryId = const Value.absent(),
    this.priority = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.completedVisitId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title);
  static Insertable<LocalTask> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? storeId,
    Expression<String>? territoryId,
    Expression<String>? priority,
    Expression<String>? dueDate,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
    Expression<String>? completedVisitId,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (storeId != null) 'store_id': storeId,
      if (territoryId != null) 'territory_id': territoryId,
      if (priority != null) 'priority': priority,
      if (dueDate != null) 'due_date': dueDate,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
      if (completedVisitId != null) 'completed_visit_id': completedVisitId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String?>? description,
    Value<String?>? storeId,
    Value<String?>? territoryId,
    Value<String>? priority,
    Value<String?>? dueDate,
    Value<String>? status,
    Value<DateTime?>? completedAt,
    Value<String?>? completedVisitId,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      storeId: storeId ?? this.storeId,
      territoryId: territoryId ?? this.territoryId,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      completedVisitId: completedVisitId ?? this.completedVisitId,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (territoryId.present) {
      map['territory_id'] = Variable<String>(territoryId.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (completedVisitId.present) {
      map['completed_visit_id'] = Variable<String>(completedVisitId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('storeId: $storeId, ')
          ..write('territoryId: $territoryId, ')
          ..write('priority: $priority, ')
          ..write('dueDate: $dueDate, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt, ')
          ..write('completedVisitId: $completedVisitId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetsTable extends Targets with TableInfo<$TargetsTable, LocalTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    metric,
    period,
    targetValue,
    startsOn,
    endsOn,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_value'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TargetsTable createAlias(String alias) {
    return $TargetsTable(attachedDatabase, alias);
  }
}

class LocalTarget extends DataClass implements Insertable<LocalTarget> {
  final String id;
  final String metric;
  final String period;
  final int targetValue;
  final String startsOn;
  final String? endsOn;
  final DateTime? deletedAt;
  const LocalTarget({
    required this.id,
    required this.metric,
    required this.period,
    required this.targetValue,
    required this.startsOn,
    this.endsOn,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['metric'] = Variable<String>(metric);
    map['period'] = Variable<String>(period);
    map['target_value'] = Variable<int>(targetValue);
    map['starts_on'] = Variable<String>(startsOn);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<String>(endsOn);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TargetsCompanion toCompanion(bool nullToAbsent) {
    return TargetsCompanion(
      id: Value(id),
      metric: Value(metric),
      period: Value(period),
      targetValue: Value(targetValue),
      startsOn: Value(startsOn),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTarget(
      id: serializer.fromJson<String>(json['id']),
      metric: serializer.fromJson<String>(json['metric']),
      period: serializer.fromJson<String>(json['period']),
      targetValue: serializer.fromJson<int>(json['targetValue']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String?>(json['endsOn']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'metric': serializer.toJson<String>(metric),
      'period': serializer.toJson<String>(period),
      'targetValue': serializer.toJson<int>(targetValue),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String?>(endsOn),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalTarget copyWith({
    String? id,
    String? metric,
    String? period,
    int? targetValue,
    String? startsOn,
    Value<String?> endsOn = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalTarget(
    id: id ?? this.id,
    metric: metric ?? this.metric,
    period: period ?? this.period,
    targetValue: targetValue ?? this.targetValue,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalTarget copyWithCompanion(TargetsCompanion data) {
    return LocalTarget(
      id: data.id.present ? data.id.value : this.id,
      metric: data.metric.present ? data.metric.value : this.metric,
      period: data.period.present ? data.period.value : this.period,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTarget(')
          ..write('id: $id, ')
          ..write('metric: $metric, ')
          ..write('period: $period, ')
          ..write('targetValue: $targetValue, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, metric, period, targetValue, startsOn, endsOn, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTarget &&
          other.id == this.id &&
          other.metric == this.metric &&
          other.period == this.period &&
          other.targetValue == this.targetValue &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.deletedAt == this.deletedAt);
}

class TargetsCompanion extends UpdateCompanion<LocalTarget> {
  final Value<String> id;
  final Value<String> metric;
  final Value<String> period;
  final Value<int> targetValue;
  final Value<String> startsOn;
  final Value<String?> endsOn;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TargetsCompanion({
    this.id = const Value.absent(),
    this.metric = const Value.absent(),
    this.period = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetsCompanion.insert({
    required String id,
    required String metric,
    required String period,
    required int targetValue,
    required String startsOn,
    this.endsOn = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       metric = Value(metric),
       period = Value(period),
       targetValue = Value(targetValue),
       startsOn = Value(startsOn);
  static Insertable<LocalTarget> custom({
    Expression<String>? id,
    Expression<String>? metric,
    Expression<String>? period,
    Expression<int>? targetValue,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (metric != null) 'metric': metric,
      if (period != null) 'period': period,
      if (targetValue != null) 'target_value': targetValue,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetsCompanion copyWith({
    Value<String>? id,
    Value<String>? metric,
    Value<String>? period,
    Value<int>? targetValue,
    Value<String>? startsOn,
    Value<String?>? endsOn,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TargetsCompanion(
      id: id ?? this.id,
      metric: metric ?? this.metric,
      period: period ?? this.period,
      targetValue: targetValue ?? this.targetValue,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetsCompanion(')
          ..write('id: $id, ')
          ..write('metric: $metric, ')
          ..write('period: $period, ')
          ..write('targetValue: $targetValue, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LookupOptionsTable extends LookupOptions
    with TableInfo<$LookupOptionsTable, LocalLookup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LookupOptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelArMeta = const VerificationMeta(
    'labelAr',
  );
  @override
  late final GeneratedColumn<String> labelAr = GeneratedColumn<String>(
    'label_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelEnMeta = const VerificationMeta(
    'labelEn',
  );
  @override
  late final GeneratedColumn<String> labelEn = GeneratedColumn<String>(
    'label_en',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    code,
    labelAr,
    labelEn,
    sortOrder,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lookup_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLookup> instance, {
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
    if (data.containsKey('label_ar')) {
      context.handle(
        _labelArMeta,
        labelAr.isAcceptableOrUnknown(data['label_ar']!, _labelArMeta),
      );
    } else if (isInserting) {
      context.missing(_labelArMeta);
    }
    if (data.containsKey('label_en')) {
      context.handle(
        _labelEnMeta,
        labelEn.isAcceptableOrUnknown(data['label_en']!, _labelEnMeta),
      );
    } else if (isInserting) {
      context.missing(_labelEnMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalLookup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLookup(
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
      labelAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_ar'],
      )!,
      labelEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_en'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $LookupOptionsTable createAlias(String alias) {
    return $LookupOptionsTable(attachedDatabase, alias);
  }
}

class LocalLookup extends DataClass implements Insertable<LocalLookup> {
  final String id;
  final String kind;
  final String code;
  final String labelAr;
  final String labelEn;
  final int sortOrder;
  final bool isActive;
  const LocalLookup({
    required this.id,
    required this.kind,
    required this.code,
    required this.labelAr,
    required this.labelEn,
    required this.sortOrder,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['code'] = Variable<String>(code);
    map['label_ar'] = Variable<String>(labelAr);
    map['label_en'] = Variable<String>(labelEn);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  LookupOptionsCompanion toCompanion(bool nullToAbsent) {
    return LookupOptionsCompanion(
      id: Value(id),
      kind: Value(kind),
      code: Value(code),
      labelAr: Value(labelAr),
      labelEn: Value(labelEn),
      sortOrder: Value(sortOrder),
      isActive: Value(isActive),
    );
  }

  factory LocalLookup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLookup(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      code: serializer.fromJson<String>(json['code']),
      labelAr: serializer.fromJson<String>(json['labelAr']),
      labelEn: serializer.fromJson<String>(json['labelEn']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'code': serializer.toJson<String>(code),
      'labelAr': serializer.toJson<String>(labelAr),
      'labelEn': serializer.toJson<String>(labelEn),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  LocalLookup copyWith({
    String? id,
    String? kind,
    String? code,
    String? labelAr,
    String? labelEn,
    int? sortOrder,
    bool? isActive,
  }) => LocalLookup(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    code: code ?? this.code,
    labelAr: labelAr ?? this.labelAr,
    labelEn: labelEn ?? this.labelEn,
    sortOrder: sortOrder ?? this.sortOrder,
    isActive: isActive ?? this.isActive,
  );
  LocalLookup copyWithCompanion(LookupOptionsCompanion data) {
    return LocalLookup(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      code: data.code.present ? data.code.value : this.code,
      labelAr: data.labelAr.present ? data.labelAr.value : this.labelAr,
      labelEn: data.labelEn.present ? data.labelEn.value : this.labelEn,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLookup(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('code: $code, ')
          ..write('labelAr: $labelAr, ')
          ..write('labelEn: $labelEn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, code, labelAr, labelEn, sortOrder, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLookup &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.code == this.code &&
          other.labelAr == this.labelAr &&
          other.labelEn == this.labelEn &&
          other.sortOrder == this.sortOrder &&
          other.isActive == this.isActive);
}

class LookupOptionsCompanion extends UpdateCompanion<LocalLookup> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> code;
  final Value<String> labelAr;
  final Value<String> labelEn;
  final Value<int> sortOrder;
  final Value<bool> isActive;
  final Value<int> rowid;
  const LookupOptionsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.code = const Value.absent(),
    this.labelAr = const Value.absent(),
    this.labelEn = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LookupOptionsCompanion.insert({
    required String id,
    required String kind,
    required String code,
    required String labelAr,
    required String labelEn,
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       code = Value(code),
       labelAr = Value(labelAr),
       labelEn = Value(labelEn);
  static Insertable<LocalLookup> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? code,
    Expression<String>? labelAr,
    Expression<String>? labelEn,
    Expression<int>? sortOrder,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (code != null) 'code': code,
      if (labelAr != null) 'label_ar': labelAr,
      if (labelEn != null) 'label_en': labelEn,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LookupOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? code,
    Value<String>? labelAr,
    Value<String>? labelEn,
    Value<int>? sortOrder,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return LookupOptionsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      code: code ?? this.code,
      labelAr: labelAr ?? this.labelAr,
      labelEn: labelEn ?? this.labelEn,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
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
    if (labelAr.present) {
      map['label_ar'] = Variable<String>(labelAr.value);
    }
    if (labelEn.present) {
      map['label_en'] = Variable<String>(labelEn.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LookupOptionsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('code: $code, ')
          ..write('labelAr: $labelAr, ')
          ..write('labelEn: $labelEn, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TerritoriesTable extends Territories
    with TableInfo<$TerritoriesTable, LocalTerritory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TerritoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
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
  static const VerificationMeta _governorateMeta = const VerificationMeta(
    'governorate',
  );
  @override
  late final GeneratedColumn<String> governorate = GeneratedColumn<String>(
    'governorate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nameAr,
    nameEn,
    governorate,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'territories';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTerritory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('governorate')) {
      context.handle(
        _governorateMeta,
        governorate.isAcceptableOrUnknown(
          data['governorate']!,
          _governorateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_governorateMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTerritory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTerritory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      governorate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}governorate'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TerritoriesTable createAlias(String alias) {
    return $TerritoriesTable(attachedDatabase, alias);
  }
}

class LocalTerritory extends DataClass implements Insertable<LocalTerritory> {
  final String id;
  final String nameAr;
  final String? nameEn;
  final String governorate;
  final DateTime? deletedAt;
  const LocalTerritory({
    required this.id,
    required this.nameAr,
    this.nameEn,
    required this.governorate,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name_ar'] = Variable<String>(nameAr);
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['governorate'] = Variable<String>(governorate);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TerritoriesCompanion toCompanion(bool nullToAbsent) {
    return TerritoriesCompanion(
      id: Value(id),
      nameAr: Value(nameAr),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      governorate: Value(governorate),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LocalTerritory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTerritory(
      id: serializer.fromJson<String>(json['id']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      governorate: serializer.fromJson<String>(json['governorate']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameEn': serializer.toJson<String?>(nameEn),
      'governorate': serializer.toJson<String>(governorate),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LocalTerritory copyWith({
    String? id,
    String? nameAr,
    Value<String?> nameEn = const Value.absent(),
    String? governorate,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => LocalTerritory(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    governorate: governorate ?? this.governorate,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  LocalTerritory copyWithCompanion(TerritoriesCompanion data) {
    return LocalTerritory(
      id: data.id.present ? data.id.value : this.id,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      governorate: data.governorate.present
          ? data.governorate.value
          : this.governorate,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTerritory(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('governorate: $governorate, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nameAr, nameEn, governorate, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTerritory &&
          other.id == this.id &&
          other.nameAr == this.nameAr &&
          other.nameEn == this.nameEn &&
          other.governorate == this.governorate &&
          other.deletedAt == this.deletedAt);
}

class TerritoriesCompanion extends UpdateCompanion<LocalTerritory> {
  final Value<String> id;
  final Value<String> nameAr;
  final Value<String?> nameEn;
  final Value<String> governorate;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TerritoriesCompanion({
    this.id = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.governorate = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TerritoriesCompanion.insert({
    required String id,
    required String nameAr,
    this.nameEn = const Value.absent(),
    required String governorate,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nameAr = Value(nameAr),
       governorate = Value(governorate);
  static Insertable<LocalTerritory> custom({
    Expression<String>? id,
    Expression<String>? nameAr,
    Expression<String>? nameEn,
    Expression<String>? governorate,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameEn != null) 'name_en': nameEn,
      if (governorate != null) 'governorate': governorate,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TerritoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? nameAr,
    Value<String?>? nameEn,
    Value<String>? governorate,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TerritoriesCompanion(
      id: id ?? this.id,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      governorate: governorate ?? this.governorate,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (governorate.present) {
      map['governorate'] = Variable<String>(governorate.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TerritoriesCompanion(')
          ..write('id: $id, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('governorate: $governorate, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, LocalSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSetting> instance, {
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
  LocalSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class LocalSetting extends DataClass implements Insertable<LocalSetting> {
  final String key;
  final double value;
  const LocalSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<double>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory LocalSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<double>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<double>(value),
    };
  }

  LocalSetting copyWith({String? key, double? value}) =>
      LocalSetting(key: key ?? this.key, value: value ?? this.value);
  LocalSetting copyWithCompanion(SettingsCompanion data) {
    return LocalSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetting(')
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
      (other is LocalSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<LocalSetting> {
  final Value<String> key;
  final Value<double> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required double value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalSetting> custom({
    Expression<String>? key,
    Expression<double>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<double>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
      map['value'] = Variable<double>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'table_name',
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
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldsJsonMeta = const VerificationMeta(
    'fieldsJson',
  );
  @override
  late final GeneratedColumn<String> fieldsJson = GeneratedColumn<String>(
    'fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>(
        'client_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    opId,
    entity,
    rowId,
    action,
    fieldsJson,
    clientUpdatedAt,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxOp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['table_name']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('fields_json')) {
      context.handle(
        _fieldsJsonMeta,
        fieldsJson.isAcceptableOrUnknown(data['fields_json']!, _fieldsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsJsonMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxOp(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      fieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields_json'],
      )!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated_at'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxOp extends DataClass implements Insertable<OutboxOp> {
  final int seq;
  final String opId;
  final String entity;
  final String rowId;
  final String action;
  final String fieldsJson;
  final DateTime clientUpdatedAt;

  /// Set when the server rejected the op; rejected ops are shown on the sync screen and never block others.
  final String? error;
  const OutboxOp({
    required this.seq,
    required this.opId,
    required this.entity,
    required this.rowId,
    required this.action,
    required this.fieldsJson,
    required this.clientUpdatedAt,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    map['table_name'] = Variable<String>(entity);
    map['row_id'] = Variable<String>(rowId);
    map['action'] = Variable<String>(action);
    map['fields_json'] = Variable<String>(fieldsJson);
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      opId: Value(opId),
      entity: Value(entity),
      rowId: Value(rowId),
      action: Value(action),
      fieldsJson: Value(fieldsJson),
      clientUpdatedAt: Value(clientUpdatedAt),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory OutboxOp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxOp(
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      entity: serializer.fromJson<String>(json['entity']),
      rowId: serializer.fromJson<String>(json['rowId']),
      action: serializer.fromJson<String>(json['action']),
      fieldsJson: serializer.fromJson<String>(json['fieldsJson']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'entity': serializer.toJson<String>(entity),
      'rowId': serializer.toJson<String>(rowId),
      'action': serializer.toJson<String>(action),
      'fieldsJson': serializer.toJson<String>(fieldsJson),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'error': serializer.toJson<String?>(error),
    };
  }

  OutboxOp copyWith({
    int? seq,
    String? opId,
    String? entity,
    String? rowId,
    String? action,
    String? fieldsJson,
    DateTime? clientUpdatedAt,
    Value<String?> error = const Value.absent(),
  }) => OutboxOp(
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    entity: entity ?? this.entity,
    rowId: rowId ?? this.rowId,
    action: action ?? this.action,
    fieldsJson: fieldsJson ?? this.fieldsJson,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    error: error.present ? error.value : this.error,
  );
  OutboxOp copyWithCompanion(OutboxCompanion data) {
    return OutboxOp(
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      entity: data.entity.present ? data.entity.value : this.entity,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      action: data.action.present ? data.action.value : this.action,
      fieldsJson: data.fieldsJson.present
          ? data.fieldsJson.value
          : this.fieldsJson,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOp(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('action: $action, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    opId,
    entity,
    rowId,
    action,
    fieldsJson,
    clientUpdatedAt,
    error,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxOp &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.entity == this.entity &&
          other.rowId == this.rowId &&
          other.action == this.action &&
          other.fieldsJson == this.fieldsJson &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.error == this.error);
}

class OutboxCompanion extends UpdateCompanion<OutboxOp> {
  final Value<int> seq;
  final Value<String> opId;
  final Value<String> entity;
  final Value<String> rowId;
  final Value<String> action;
  final Value<String> fieldsJson;
  final Value<DateTime> clientUpdatedAt;
  final Value<String?> error;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.entity = const Value.absent(),
    this.rowId = const Value.absent(),
    this.action = const Value.absent(),
    this.fieldsJson = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.error = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String opId,
    required String entity,
    required String rowId,
    required String action,
    required String fieldsJson,
    required DateTime clientUpdatedAt,
    this.error = const Value.absent(),
  }) : opId = Value(opId),
       entity = Value(entity),
       rowId = Value(rowId),
       action = Value(action),
       fieldsJson = Value(fieldsJson),
       clientUpdatedAt = Value(clientUpdatedAt);
  static Insertable<OutboxOp> custom({
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? entity,
    Expression<String>? rowId,
    Expression<String>? action,
    Expression<String>? fieldsJson,
    Expression<DateTime>? clientUpdatedAt,
    Expression<String>? error,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (entity != null) 'table_name': entity,
      if (rowId != null) 'row_id': rowId,
      if (action != null) 'action': action,
      if (fieldsJson != null) 'fields_json': fieldsJson,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (error != null) 'error': error,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? opId,
    Value<String>? entity,
    Value<String>? rowId,
    Value<String>? action,
    Value<String>? fieldsJson,
    Value<DateTime>? clientUpdatedAt,
    Value<String?>? error,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      entity: entity ?? this.entity,
      rowId: rowId ?? this.rowId,
      action: action ?? this.action,
      fieldsJson: fieldsJson ?? this.fieldsJson,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      error: error ?? this.error,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (entity.present) {
      map['table_name'] = Variable<String>(entity.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (fieldsJson.present) {
      map['fields_json'] = Variable<String>(fieldsJson.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('action: $action, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }
}

class $KvTable extends Kv with TableInfo<$KvTable, KvEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(
    Insertable<KvEntry> instance, {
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
  KvEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvEntry(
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
  $KvTable createAlias(String alias) {
    return $KvTable(attachedDatabase, alias);
  }
}

class KvEntry extends DataClass implements Insertable<KvEntry> {
  final String key;
  final String value;
  const KvEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvEntry(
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

  KvEntry copyWith({String? key, String? value}) =>
      KvEntry(key: key ?? this.key, value: value ?? this.value);
  KvEntry copyWithCompanion(KvCompanion data) {
    return KvEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KvEntry(')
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
      (other is KvEntry && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KvCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KvEntry> custom({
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

  KvCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KvCompanion(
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
    return (StringBuffer('KvCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShiftsTable extends Shifts with TableInfo<$ShiftsTable, LocalShift> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShiftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _startSentMeta = const VerificationMeta(
    'startSent',
  );
  @override
  late final GeneratedColumn<bool> startSent = GeneratedColumn<bool>(
    'start_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("start_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _endSentMeta = const VerificationMeta(
    'endSent',
  );
  @override
  late final GeneratedColumn<bool> endSent = GeneratedColumn<bool>(
    'end_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("end_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    endedAt,
    startSent,
    endSent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalShift> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('start_sent')) {
      context.handle(
        _startSentMeta,
        startSent.isAcceptableOrUnknown(data['start_sent']!, _startSentMeta),
      );
    }
    if (data.containsKey('end_sent')) {
      context.handle(
        _endSentMeta,
        endSent.isAcceptableOrUnknown(data['end_sent']!, _endSentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalShift map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalShift(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      startSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}start_sent'],
      )!,
      endSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}end_sent'],
      )!,
    );
  }

  @override
  $ShiftsTable createAlias(String alias) {
    return $ShiftsTable(attachedDatabase, alias);
  }
}

class LocalShift extends DataClass implements Insertable<LocalShift> {
  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool startSent;
  final bool endSent;
  const LocalShift({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.startSent,
    required this.endSent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['start_sent'] = Variable<bool>(startSent);
    map['end_sent'] = Variable<bool>(endSent);
    return map;
  }

  ShiftsCompanion toCompanion(bool nullToAbsent) {
    return ShiftsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      startSent: Value(startSent),
      endSent: Value(endSent),
    );
  }

  factory LocalShift.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalShift(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      startSent: serializer.fromJson<bool>(json['startSent']),
      endSent: serializer.fromJson<bool>(json['endSent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'startSent': serializer.toJson<bool>(startSent),
      'endSent': serializer.toJson<bool>(endSent),
    };
  }

  LocalShift copyWith({
    String? id,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    bool? startSent,
    bool? endSent,
  }) => LocalShift(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    startSent: startSent ?? this.startSent,
    endSent: endSent ?? this.endSent,
  );
  LocalShift copyWithCompanion(ShiftsCompanion data) {
    return LocalShift(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      startSent: data.startSent.present ? data.startSent.value : this.startSent,
      endSent: data.endSent.present ? data.endSent.value : this.endSent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalShift(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('startSent: $startSent, ')
          ..write('endSent: $endSent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, startedAt, endedAt, startSent, endSent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalShift &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.startSent == this.startSent &&
          other.endSent == this.endSent);
}

class ShiftsCompanion extends UpdateCompanion<LocalShift> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<bool> startSent;
  final Value<bool> endSent;
  final Value<int> rowid;
  const ShiftsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.startSent = const Value.absent(),
    this.endSent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShiftsCompanion.insert({
    required String id,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.startSent = const Value.absent(),
    this.endSent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt);
  static Insertable<LocalShift> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<bool>? startSent,
    Expression<bool>? endSent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (startSent != null) 'start_sent': startSent,
      if (endSent != null) 'end_sent': endSent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShiftsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<bool>? startSent,
    Value<bool>? endSent,
    Value<int>? rowid,
  }) {
    return ShiftsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      startSent: startSent ?? this.startSent,
      endSent: endSent ?? this.endSent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (startSent.present) {
      map['start_sent'] = Variable<bool>(startSent.value);
    }
    if (endSent.present) {
      map['end_sent'] = Variable<bool>(endSent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShiftsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('startSent: $startSent, ')
          ..write('endSent: $endSent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocationPointsTable extends LocationPoints
    with TableInfo<$LocationPointsTable, LocalPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _batteryPctMeta = const VerificationMeta(
    'batteryPct',
  );
  @override
  late final GeneratedColumn<int> batteryPct = GeneratedColumn<int>(
    'battery_pct',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMockedMeta = const VerificationMeta(
    'isMocked',
  );
  @override
  late final GeneratedColumn<bool> isMocked = GeneratedColumn<bool>(
    'is_mocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    shiftId,
    recordedAt,
    lat,
    lng,
    accuracyM,
    speedMps,
    batteryPct,
    isMocked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'location_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('battery_pct')) {
      context.handle(
        _batteryPctMeta,
        batteryPct.isAcceptableOrUnknown(data['battery_pct']!, _batteryPctMeta),
      );
    }
    if (data.containsKey('is_mocked')) {
      context.handle(
        _isMockedMeta,
        isMocked.isAcceptableOrUnknown(data['is_mocked']!, _isMockedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      ),
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      batteryPct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battery_pct'],
      ),
      isMocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mocked'],
      )!,
    );
  }

  @override
  $LocationPointsTable createAlias(String alias) {
    return $LocationPointsTable(attachedDatabase, alias);
  }
}

class LocalPoint extends DataClass implements Insertable<LocalPoint> {
  final String id;
  final String? shiftId;
  final DateTime recordedAt;
  final double lat;
  final double lng;
  final double? accuracyM;
  final double? speedMps;
  final int? batteryPct;
  final bool isMocked;
  const LocalPoint({
    required this.id,
    this.shiftId,
    required this.recordedAt,
    required this.lat,
    required this.lng,
    this.accuracyM,
    this.speedMps,
    this.batteryPct,
    required this.isMocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || batteryPct != null) {
      map['battery_pct'] = Variable<int>(batteryPct);
    }
    map['is_mocked'] = Variable<bool>(isMocked);
    return map;
  }

  LocationPointsCompanion toCompanion(bool nullToAbsent) {
    return LocationPointsCompanion(
      id: Value(id),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      recordedAt: Value(recordedAt),
      lat: Value(lat),
      lng: Value(lng),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      batteryPct: batteryPct == null && nullToAbsent
          ? const Value.absent()
          : Value(batteryPct),
      isMocked: Value(isMocked),
    );
  }

  factory LocalPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPoint(
      id: serializer.fromJson<String>(json['id']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      batteryPct: serializer.fromJson<int?>(json['batteryPct']),
      isMocked: serializer.fromJson<bool>(json['isMocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'shiftId': serializer.toJson<String?>(shiftId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'speedMps': serializer.toJson<double?>(speedMps),
      'batteryPct': serializer.toJson<int?>(batteryPct),
      'isMocked': serializer.toJson<bool>(isMocked),
    };
  }

  LocalPoint copyWith({
    String? id,
    Value<String?> shiftId = const Value.absent(),
    DateTime? recordedAt,
    double? lat,
    double? lng,
    Value<double?> accuracyM = const Value.absent(),
    Value<double?> speedMps = const Value.absent(),
    Value<int?> batteryPct = const Value.absent(),
    bool? isMocked,
  }) => LocalPoint(
    id: id ?? this.id,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    recordedAt: recordedAt ?? this.recordedAt,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    batteryPct: batteryPct.present ? batteryPct.value : this.batteryPct,
    isMocked: isMocked ?? this.isMocked,
  );
  LocalPoint copyWithCompanion(LocationPointsCompanion data) {
    return LocalPoint(
      id: data.id.present ? data.id.value : this.id,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      batteryPct: data.batteryPct.present
          ? data.batteryPct.value
          : this.batteryPct,
      isMocked: data.isMocked.present ? data.isMocked.value : this.isMocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPoint(')
          ..write('id: $id, ')
          ..write('shiftId: $shiftId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('batteryPct: $batteryPct, ')
          ..write('isMocked: $isMocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    shiftId,
    recordedAt,
    lat,
    lng,
    accuracyM,
    speedMps,
    batteryPct,
    isMocked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPoint &&
          other.id == this.id &&
          other.shiftId == this.shiftId &&
          other.recordedAt == this.recordedAt &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracyM == this.accuracyM &&
          other.speedMps == this.speedMps &&
          other.batteryPct == this.batteryPct &&
          other.isMocked == this.isMocked);
}

class LocationPointsCompanion extends UpdateCompanion<LocalPoint> {
  final Value<String> id;
  final Value<String?> shiftId;
  final Value<DateTime> recordedAt;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double?> accuracyM;
  final Value<double?> speedMps;
  final Value<int?> batteryPct;
  final Value<bool> isMocked;
  final Value<int> rowid;
  const LocationPointsCompanion({
    this.id = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.batteryPct = const Value.absent(),
    this.isMocked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocationPointsCompanion.insert({
    required String id,
    this.shiftId = const Value.absent(),
    required DateTime recordedAt,
    required double lat,
    required double lng,
    this.accuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.batteryPct = const Value.absent(),
    this.isMocked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordedAt = Value(recordedAt),
       lat = Value(lat),
       lng = Value(lng);
  static Insertable<LocalPoint> custom({
    Expression<String>? id,
    Expression<String>? shiftId,
    Expression<DateTime>? recordedAt,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracyM,
    Expression<double>? speedMps,
    Expression<int>? batteryPct,
    Expression<bool>? isMocked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (shiftId != null) 'shift_id': shiftId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (speedMps != null) 'speed_mps': speedMps,
      if (batteryPct != null) 'battery_pct': batteryPct,
      if (isMocked != null) 'is_mocked': isMocked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocationPointsCompanion copyWith({
    Value<String>? id,
    Value<String?>? shiftId,
    Value<DateTime>? recordedAt,
    Value<double>? lat,
    Value<double>? lng,
    Value<double?>? accuracyM,
    Value<double?>? speedMps,
    Value<int?>? batteryPct,
    Value<bool>? isMocked,
    Value<int>? rowid,
  }) {
    return LocationPointsCompanion(
      id: id ?? this.id,
      shiftId: shiftId ?? this.shiftId,
      recordedAt: recordedAt ?? this.recordedAt,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      speedMps: speedMps ?? this.speedMps,
      batteryPct: batteryPct ?? this.batteryPct,
      isMocked: isMocked ?? this.isMocked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (batteryPct.present) {
      map['battery_pct'] = Variable<int>(batteryPct.value);
    }
    if (isMocked.present) {
      map['is_mocked'] = Variable<bool>(isMocked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationPointsCompanion(')
          ..write('id: $id, ')
          ..write('shiftId: $shiftId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('batteryPct: $batteryPct, ')
          ..write('isMocked: $isMocked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackingEventsTable extends TrackingEvents
    with TableInfo<$TrackingEventsTable, LocalTrackingEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackingEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailJsonMeta = const VerificationMeta(
    'detailJson',
  );
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
    'detail_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, occurredAt, detailJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracking_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTrackingEvent> instance, {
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
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('detail_json')) {
      context.handle(
        _detailJsonMeta,
        detailJson.isAcceptableOrUnknown(data['detail_json']!, _detailJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTrackingEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTrackingEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      detailJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_json'],
      ),
    );
  }

  @override
  $TrackingEventsTable createAlias(String alias) {
    return $TrackingEventsTable(attachedDatabase, alias);
  }
}

class LocalTrackingEvent extends DataClass
    implements Insertable<LocalTrackingEvent> {
  final String id;
  final String kind;
  final DateTime occurredAt;
  final String? detailJson;
  const LocalTrackingEvent({
    required this.id,
    required this.kind,
    required this.occurredAt,
    this.detailJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || detailJson != null) {
      map['detail_json'] = Variable<String>(detailJson);
    }
    return map;
  }

  TrackingEventsCompanion toCompanion(bool nullToAbsent) {
    return TrackingEventsCompanion(
      id: Value(id),
      kind: Value(kind),
      occurredAt: Value(occurredAt),
      detailJson: detailJson == null && nullToAbsent
          ? const Value.absent()
          : Value(detailJson),
    );
  }

  factory LocalTrackingEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTrackingEvent(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      detailJson: serializer.fromJson<String?>(json['detailJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'detailJson': serializer.toJson<String?>(detailJson),
    };
  }

  LocalTrackingEvent copyWith({
    String? id,
    String? kind,
    DateTime? occurredAt,
    Value<String?> detailJson = const Value.absent(),
  }) => LocalTrackingEvent(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    occurredAt: occurredAt ?? this.occurredAt,
    detailJson: detailJson.present ? detailJson.value : this.detailJson,
  );
  LocalTrackingEvent copyWithCompanion(TrackingEventsCompanion data) {
    return LocalTrackingEvent(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      detailJson: data.detailJson.present
          ? data.detailJson.value
          : this.detailJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTrackingEvent(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('detailJson: $detailJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, occurredAt, detailJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTrackingEvent &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.occurredAt == this.occurredAt &&
          other.detailJson == this.detailJson);
}

class TrackingEventsCompanion extends UpdateCompanion<LocalTrackingEvent> {
  final Value<String> id;
  final Value<String> kind;
  final Value<DateTime> occurredAt;
  final Value<String?> detailJson;
  final Value<int> rowid;
  const TrackingEventsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackingEventsCompanion.insert({
    required String id,
    required String kind,
    required DateTime occurredAt,
    this.detailJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       occurredAt = Value(occurredAt);
  static Insertable<LocalTrackingEvent> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<DateTime>? occurredAt,
    Expression<String>? detailJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (detailJson != null) 'detail_json': detailJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackingEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<DateTime>? occurredAt,
    Value<String?>? detailJson,
    Value<int>? rowid,
  }) {
    return TrackingEventsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      occurredAt: occurredAt ?? this.occurredAt,
      detailJson: detailJson ?? this.detailJson,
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
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackingEventsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('detailJson: $detailJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $StoreContactsTable storeContacts = $StoreContactsTable(this);
  late final $VisitsTable visits = $VisitsTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $TargetsTable targets = $TargetsTable(this);
  late final $LookupOptionsTable lookupOptions = $LookupOptionsTable(this);
  late final $TerritoriesTable territories = $TerritoriesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $KvTable kv = $KvTable(this);
  late final $ShiftsTable shifts = $ShiftsTable(this);
  late final $LocationPointsTable locationPoints = $LocationPointsTable(this);
  late final $TrackingEventsTable trackingEvents = $TrackingEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stores,
    storeContacts,
    visits,
    photos,
    tasks,
    targets,
    lookupOptions,
    territories,
    settings,
    outbox,
    kv,
    shifts,
    locationPoints,
    trackingEvents,
  ];
}

typedef $$StoresTableCreateCompanionBuilder = StoresCompanion Function({
  required String id,
  required String name,
  required String territoryId,
  Value<String?> address,
  required double lat,
  required double lng,
  Value<double?> gpsAccuracyM,
  Value<bool> locationAdjustedManually,
  required String sizeCode,
  required String categoryCode,
  Value<bool> hasWarehouse,
  Value<bool> isBenchmark,
  Value<int?> businessRating,
  Value<String?> notes,
  Value<String> status,
  Value<String?> reviewNote,
  Value<String?> ownerRepId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$StoresTableUpdateCompanionBuilder = StoresCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> territoryId,
  Value<String?> address,
  Value<double> lat,
  Value<double> lng,
  Value<double?> gpsAccuracyM,
  Value<bool> locationAdjustedManually,
  Value<String> sizeCode,
  Value<String> categoryCode,
  Value<bool> hasWarehouse,
  Value<bool> isBenchmark,
  Value<int?> businessRating,
  Value<String?> notes,
  Value<String> status,
  Value<String?> reviewNote,
  Value<String?> ownerRepId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$StoresTableFilterComposer extends Composer<_$LocalDb, $StoresTable> {
  $$StoresTableFilterComposer({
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

  ColumnFilters<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gpsAccuracyM => $composableBuilder(
    column: $table.gpsAccuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locationAdjustedManually => $composableBuilder(
    column: $table.locationAdjustedManually,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sizeCode => $composableBuilder(
    column: $table.sizeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasWarehouse => $composableBuilder(
    column: $table.hasWarehouse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBenchmark => $composableBuilder(
    column: $table.isBenchmark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get businessRating => $composableBuilder(
    column: $table.businessRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerRepId => $composableBuilder(
    column: $table.ownerRepId,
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

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoresTableOrderingComposer extends Composer<_$LocalDb, $StoresTable> {
  $$StoresTableOrderingComposer({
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

  ColumnOrderings<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gpsAccuracyM => $composableBuilder(
    column: $table.gpsAccuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locationAdjustedManually => $composableBuilder(
    column: $table.locationAdjustedManually,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sizeCode => $composableBuilder(
    column: $table.sizeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasWarehouse => $composableBuilder(
    column: $table.hasWarehouse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBenchmark => $composableBuilder(
    column: $table.isBenchmark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get businessRating => $composableBuilder(
    column: $table.businessRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerRepId => $composableBuilder(
    column: $table.ownerRepId,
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

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$LocalDb, $StoresTable> {
  $$StoresTableAnnotationComposer({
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

  GeneratedColumn<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get gpsAccuracyM => $composableBuilder(
    column: $table.gpsAccuracyM,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locationAdjustedManually => $composableBuilder(
    column: $table.locationAdjustedManually,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sizeCode =>
      $composableBuilder(column: $table.sizeCode, builder: (column) => column);

  GeneratedColumn<String> get categoryCode => $composableBuilder(
    column: $table.categoryCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasWarehouse => $composableBuilder(
    column: $table.hasWarehouse,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBenchmark => $composableBuilder(
    column: $table.isBenchmark,
    builder: (column) => column,
  );

  GeneratedColumn<int> get businessRating => $composableBuilder(
    column: $table.businessRating,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reviewNote => $composableBuilder(
    column: $table.reviewNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerRepId => $composableBuilder(
    column: $table.ownerRepId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $StoresTable,
          LocalStore,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (LocalStore, BaseReferences<_$LocalDb, $StoresTable, LocalStore>),
          LocalStore,
          PrefetchHooks Function()
        > {
  $$StoresTableTableManager(_$LocalDb db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> territoryId = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double?> gpsAccuracyM = const Value.absent(),
                Value<bool> locationAdjustedManually = const Value.absent(),
                Value<String> sizeCode = const Value.absent(),
                Value<String> categoryCode = const Value.absent(),
                Value<bool> hasWarehouse = const Value.absent(),
                Value<bool> isBenchmark = const Value.absent(),
                Value<int?> businessRating = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reviewNote = const Value.absent(),
                Value<String?> ownerRepId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                name: name,
                territoryId: territoryId,
                address: address,
                lat: lat,
                lng: lng,
                gpsAccuracyM: gpsAccuracyM,
                locationAdjustedManually: locationAdjustedManually,
                sizeCode: sizeCode,
                categoryCode: categoryCode,
                hasWarehouse: hasWarehouse,
                isBenchmark: isBenchmark,
                businessRating: businessRating,
                notes: notes,
                status: status,
                reviewNote: reviewNote,
                ownerRepId: ownerRepId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String territoryId,
                Value<String?> address = const Value.absent(),
                required double lat,
                required double lng,
                Value<double?> gpsAccuracyM = const Value.absent(),
                Value<bool> locationAdjustedManually = const Value.absent(),
                required String sizeCode,
                required String categoryCode,
                Value<bool> hasWarehouse = const Value.absent(),
                Value<bool> isBenchmark = const Value.absent(),
                Value<int?> businessRating = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reviewNote = const Value.absent(),
                Value<String?> ownerRepId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                name: name,
                territoryId: territoryId,
                address: address,
                lat: lat,
                lng: lng,
                gpsAccuracyM: gpsAccuracyM,
                locationAdjustedManually: locationAdjustedManually,
                sizeCode: sizeCode,
                categoryCode: categoryCode,
                hasWarehouse: hasWarehouse,
                isBenchmark: isBenchmark,
                businessRating: businessRating,
                notes: notes,
                status: status,
                reviewNote: reviewNote,
                ownerRepId: ownerRepId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoresTable, LocalStore>(table),
                  BaseReferences<_$LocalDb, $StoresTable, LocalStore>(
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

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $StoresTable,
      LocalStore,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (LocalStore, BaseReferences<_$LocalDb, $StoresTable, LocalStore>),
      LocalStore,
      PrefetchHooks Function()
    >;
typedef $$StoreContactsTableCreateCompanionBuilder =
    StoreContactsCompanion Function({
      required String id,
      required String storeId,
      required String fullName,
      required String phone,
      required String roleCode,
      Value<bool> isPrimary,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$StoreContactsTableUpdateCompanionBuilder =
    StoreContactsCompanion Function({
      Value<String> id,
      Value<String> storeId,
      Value<String> fullName,
      Value<String> phone,
      Value<String> roleCode,
      Value<bool> isPrimary,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$StoreContactsTableFilterComposer
    extends Composer<_$LocalDb, $StoreContactsTable> {
  $$StoreContactsTableFilterComposer({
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

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleCode => $composableBuilder(
    column: $table.roleCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoreContactsTableOrderingComposer
    extends Composer<_$LocalDb, $StoreContactsTable> {
  $$StoreContactsTableOrderingComposer({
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

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleCode => $composableBuilder(
    column: $table.roleCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoreContactsTableAnnotationComposer
    extends Composer<_$LocalDb, $StoreContactsTable> {
  $$StoreContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get roleCode =>
      $composableBuilder(column: $table.roleCode, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$StoreContactsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $StoreContactsTable,
          LocalContact,
          $$StoreContactsTableFilterComposer,
          $$StoreContactsTableOrderingComposer,
          $$StoreContactsTableAnnotationComposer,
          $$StoreContactsTableCreateCompanionBuilder,
          $$StoreContactsTableUpdateCompanionBuilder,
          (
            LocalContact,
            BaseReferences<_$LocalDb, $StoreContactsTable, LocalContact>,
          ),
          LocalContact,
          PrefetchHooks Function()
        > {
  $$StoreContactsTableTableManager(_$LocalDb db, $StoreContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String> roleCode = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreContactsCompanion(
                id: id,
                storeId: storeId,
                fullName: fullName,
                phone: phone,
                roleCode: roleCode,
                isPrimary: isPrimary,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String fullName,
                required String phone,
                required String roleCode,
                Value<bool> isPrimary = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoreContactsCompanion.insert(
                id: id,
                storeId: storeId,
                fullName: fullName,
                phone: phone,
                roleCode: roleCode,
                isPrimary: isPrimary,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoreContactsTable, LocalContact>(table),
                  BaseReferences<_$LocalDb, $StoreContactsTable, LocalContact>(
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

typedef $$StoreContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $StoreContactsTable,
      LocalContact,
      $$StoreContactsTableFilterComposer,
      $$StoreContactsTableOrderingComposer,
      $$StoreContactsTableAnnotationComposer,
      $$StoreContactsTableCreateCompanionBuilder,
      $$StoreContactsTableUpdateCompanionBuilder,
      (
        LocalContact,
        BaseReferences<_$LocalDb, $StoreContactsTable, LocalContact>,
      ),
      LocalContact,
      PrefetchHooks Function()
    >;
typedef $$VisitsTableCreateCompanionBuilder = VisitsCompanion Function({
  required String id,
  required String storeId,
  required String repId,
  Value<String?> repName,
  required DateTime checkInAt,
  required double checkInLat,
  required double checkInLng,
  Value<double?> checkInAccuracyM,
  Value<double?> checkInDistanceM,
  Value<DateTime?> checkOutAt,
  Value<double?> checkOutLat,
  Value<double?> checkOutLng,
  Value<int?> cooperationLevel,
  Value<String?> summary,
  Value<bool> autoClosed,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$VisitsTableUpdateCompanionBuilder = VisitsCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String> repId,
  Value<String?> repName,
  Value<DateTime> checkInAt,
  Value<double> checkInLat,
  Value<double> checkInLng,
  Value<double?> checkInAccuracyM,
  Value<double?> checkInDistanceM,
  Value<DateTime?> checkOutAt,
  Value<double?> checkOutLat,
  Value<double?> checkOutLng,
  Value<int?> cooperationLevel,
  Value<String?> summary,
  Value<bool> autoClosed,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$VisitsTableFilterComposer extends Composer<_$LocalDb, $VisitsTable> {
  $$VisitsTableFilterComposer({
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

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repId => $composableBuilder(
    column: $table.repId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repName => $composableBuilder(
    column: $table.repName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInAt => $composableBuilder(
    column: $table.checkInAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkInLat => $composableBuilder(
    column: $table.checkInLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkInLng => $composableBuilder(
    column: $table.checkInLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkInAccuracyM => $composableBuilder(
    column: $table.checkInAccuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkInDistanceM => $composableBuilder(
    column: $table.checkInDistanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkOutLat => $composableBuilder(
    column: $table.checkOutLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkOutLng => $composableBuilder(
    column: $table.checkOutLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cooperationLevel => $composableBuilder(
    column: $table.cooperationLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoClosed => $composableBuilder(
    column: $table.autoClosed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VisitsTableOrderingComposer extends Composer<_$LocalDb, $VisitsTable> {
  $$VisitsTableOrderingComposer({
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

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repId => $composableBuilder(
    column: $table.repId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repName => $composableBuilder(
    column: $table.repName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInAt => $composableBuilder(
    column: $table.checkInAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkInLat => $composableBuilder(
    column: $table.checkInLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkInLng => $composableBuilder(
    column: $table.checkInLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkInAccuracyM => $composableBuilder(
    column: $table.checkInAccuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkInDistanceM => $composableBuilder(
    column: $table.checkInDistanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkOutLat => $composableBuilder(
    column: $table.checkOutLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkOutLng => $composableBuilder(
    column: $table.checkOutLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cooperationLevel => $composableBuilder(
    column: $table.cooperationLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoClosed => $composableBuilder(
    column: $table.autoClosed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisitsTableAnnotationComposer
    extends Composer<_$LocalDb, $VisitsTable> {
  $$VisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get repId =>
      $composableBuilder(column: $table.repId, builder: (column) => column);

  GeneratedColumn<String> get repName =>
      $composableBuilder(column: $table.repName, builder: (column) => column);

  GeneratedColumn<DateTime> get checkInAt =>
      $composableBuilder(column: $table.checkInAt, builder: (column) => column);

  GeneratedColumn<double> get checkInLat => $composableBuilder(
    column: $table.checkInLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkInLng => $composableBuilder(
    column: $table.checkInLng,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkInAccuracyM => $composableBuilder(
    column: $table.checkInAccuracyM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkInDistanceM => $composableBuilder(
    column: $table.checkInDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkOutLat => $composableBuilder(
    column: $table.checkOutLat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkOutLng => $composableBuilder(
    column: $table.checkOutLng,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cooperationLevel => $composableBuilder(
    column: $table.cooperationLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<bool> get autoClosed => $composableBuilder(
    column: $table.autoClosed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$VisitsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $VisitsTable,
          LocalVisit,
          $$VisitsTableFilterComposer,
          $$VisitsTableOrderingComposer,
          $$VisitsTableAnnotationComposer,
          $$VisitsTableCreateCompanionBuilder,
          $$VisitsTableUpdateCompanionBuilder,
          (LocalVisit, BaseReferences<_$LocalDb, $VisitsTable, LocalVisit>),
          LocalVisit,
          PrefetchHooks Function()
        > {
  $$VisitsTableTableManager(_$LocalDb db, $VisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String> repId = const Value.absent(),
                Value<String?> repName = const Value.absent(),
                Value<DateTime> checkInAt = const Value.absent(),
                Value<double> checkInLat = const Value.absent(),
                Value<double> checkInLng = const Value.absent(),
                Value<double?> checkInAccuracyM = const Value.absent(),
                Value<double?> checkInDistanceM = const Value.absent(),
                Value<DateTime?> checkOutAt = const Value.absent(),
                Value<double?> checkOutLat = const Value.absent(),
                Value<double?> checkOutLng = const Value.absent(),
                Value<int?> cooperationLevel = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<bool> autoClosed = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion(
                id: id,
                storeId: storeId,
                repId: repId,
                repName: repName,
                checkInAt: checkInAt,
                checkInLat: checkInLat,
                checkInLng: checkInLng,
                checkInAccuracyM: checkInAccuracyM,
                checkInDistanceM: checkInDistanceM,
                checkOutAt: checkOutAt,
                checkOutLat: checkOutLat,
                checkOutLng: checkOutLng,
                cooperationLevel: cooperationLevel,
                summary: summary,
                autoClosed: autoClosed,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                required String repId,
                Value<String?> repName = const Value.absent(),
                required DateTime checkInAt,
                required double checkInLat,
                required double checkInLng,
                Value<double?> checkInAccuracyM = const Value.absent(),
                Value<double?> checkInDistanceM = const Value.absent(),
                Value<DateTime?> checkOutAt = const Value.absent(),
                Value<double?> checkOutLat = const Value.absent(),
                Value<double?> checkOutLng = const Value.absent(),
                Value<int?> cooperationLevel = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<bool> autoClosed = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion.insert(
                id: id,
                storeId: storeId,
                repId: repId,
                repName: repName,
                checkInAt: checkInAt,
                checkInLat: checkInLat,
                checkInLng: checkInLng,
                checkInAccuracyM: checkInAccuracyM,
                checkInDistanceM: checkInDistanceM,
                checkOutAt: checkOutAt,
                checkOutLat: checkOutLat,
                checkOutLng: checkOutLng,
                cooperationLevel: cooperationLevel,
                summary: summary,
                autoClosed: autoClosed,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitsTable, LocalVisit>(table),
                  BaseReferences<_$LocalDb, $VisitsTable, LocalVisit>(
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

typedef $$VisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $VisitsTable,
      LocalVisit,
      $$VisitsTableFilterComposer,
      $$VisitsTableOrderingComposer,
      $$VisitsTableAnnotationComposer,
      $$VisitsTableCreateCompanionBuilder,
      $$VisitsTableUpdateCompanionBuilder,
      (LocalVisit, BaseReferences<_$LocalDb, $VisitsTable, LocalVisit>),
      LocalVisit,
      PrefetchHooks Function()
    >;
typedef $$PhotosTableCreateCompanionBuilder = PhotosCompanion Function({
  required String id,
  required String storeId,
  Value<String?> visitId,
  required String kind,
  required DateTime takenAt,
  Value<double?> takenLat,
  Value<double?> takenLng,
  Value<int?> width,
  Value<int?> height,
  Value<int?> bytes,
  Value<String?> localPath,
  Value<bool> uploaded,
  Value<String?> uploadError,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$PhotosTableUpdateCompanionBuilder = PhotosCompanion Function({
  Value<String> id,
  Value<String> storeId,
  Value<String?> visitId,
  Value<String> kind,
  Value<DateTime> takenAt,
  Value<double?> takenLat,
  Value<double?> takenLng,
  Value<int?> width,
  Value<int?> height,
  Value<int?> bytes,
  Value<String?> localPath,
  Value<bool> uploaded,
  Value<String?> uploadError,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$PhotosTableFilterComposer extends Composer<_$LocalDb, $PhotosTable> {
  $$PhotosTableFilterComposer({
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

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get takenLat => $composableBuilder(
    column: $table.takenLat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get takenLng => $composableBuilder(
    column: $table.takenLng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadError => $composableBuilder(
    column: $table.uploadError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhotosTableOrderingComposer extends Composer<_$LocalDb, $PhotosTable> {
  $$PhotosTableOrderingComposer({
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

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get takenLat => $composableBuilder(
    column: $table.takenLat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get takenLng => $composableBuilder(
    column: $table.takenLng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploaded => $composableBuilder(
    column: $table.uploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadError => $composableBuilder(
    column: $table.uploadError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhotosTableAnnotationComposer
    extends Composer<_$LocalDb, $PhotosTable> {
  $$PhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<double> get takenLat =>
      $composableBuilder(column: $table.takenLat, builder: (column) => column);

  GeneratedColumn<double> get takenLng =>
      $composableBuilder(column: $table.takenLng, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<bool> get uploaded =>
      $composableBuilder(column: $table.uploaded, builder: (column) => column);

  GeneratedColumn<String> get uploadError => $composableBuilder(
    column: $table.uploadError,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PhotosTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $PhotosTable,
          LocalPhoto,
          $$PhotosTableFilterComposer,
          $$PhotosTableOrderingComposer,
          $$PhotosTableAnnotationComposer,
          $$PhotosTableCreateCompanionBuilder,
          $$PhotosTableUpdateCompanionBuilder,
          (LocalPhoto, BaseReferences<_$LocalDb, $PhotosTable, LocalPhoto>),
          LocalPhoto,
          PrefetchHooks Function()
        > {
  $$PhotosTableTableManager(_$LocalDb db, $PhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> storeId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<double?> takenLat = const Value.absent(),
                Value<double?> takenLng = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> bytes = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<String?> uploadError = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotosCompanion(
                id: id,
                storeId: storeId,
                visitId: visitId,
                kind: kind,
                takenAt: takenAt,
                takenLat: takenLat,
                takenLng: takenLng,
                width: width,
                height: height,
                bytes: bytes,
                localPath: localPath,
                uploaded: uploaded,
                uploadError: uploadError,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String storeId,
                Value<String?> visitId = const Value.absent(),
                required String kind,
                required DateTime takenAt,
                Value<double?> takenLat = const Value.absent(),
                Value<double?> takenLng = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<int?> bytes = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<bool> uploaded = const Value.absent(),
                Value<String?> uploadError = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotosCompanion.insert(
                id: id,
                storeId: storeId,
                visitId: visitId,
                kind: kind,
                takenAt: takenAt,
                takenLat: takenLat,
                takenLng: takenLng,
                width: width,
                height: height,
                bytes: bytes,
                localPath: localPath,
                uploaded: uploaded,
                uploadError: uploadError,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotosTable, LocalPhoto>(table),
                  BaseReferences<_$LocalDb, $PhotosTable, LocalPhoto>(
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

typedef $$PhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $PhotosTable,
      LocalPhoto,
      $$PhotosTableFilterComposer,
      $$PhotosTableOrderingComposer,
      $$PhotosTableAnnotationComposer,
      $$PhotosTableCreateCompanionBuilder,
      $$PhotosTableUpdateCompanionBuilder,
      (LocalPhoto, BaseReferences<_$LocalDb, $PhotosTable, LocalPhoto>),
      LocalPhoto,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String type,
  required String title,
  Value<String?> description,
  Value<String?> storeId,
  Value<String?> territoryId,
  Value<String> priority,
  Value<String?> dueDate,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<String?> completedVisitId,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String> title,
  Value<String?> description,
  Value<String?> storeId,
  Value<String?> territoryId,
  Value<String> priority,
  Value<String?> dueDate,
  Value<String> status,
  Value<DateTime?> completedAt,
  Value<String?> completedVisitId,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$LocalDb, $TasksTable> {
  $$TasksTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedVisitId => $composableBuilder(
    column: $table.completedVisitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer extends Composer<_$LocalDb, $TasksTable> {
  $$TasksTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedVisitId => $composableBuilder(
    column: $table.completedVisitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer extends Composer<_$LocalDb, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get territoryId => $composableBuilder(
    column: $table.territoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedVisitId => $composableBuilder(
    column: $table.completedVisitId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TasksTable,
          LocalTask,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (LocalTask, BaseReferences<_$LocalDb, $TasksTable, LocalTask>),
          LocalTask,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$LocalDb db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> storeId = const Value.absent(),
                Value<String?> territoryId = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> completedVisitId = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                type: type,
                title: title,
                description: description,
                storeId: storeId,
                territoryId: territoryId,
                priority: priority,
                dueDate: dueDate,
                status: status,
                completedAt: completedAt,
                completedVisitId: completedVisitId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String title,
                Value<String?> description = const Value.absent(),
                Value<String?> storeId = const Value.absent(),
                Value<String?> territoryId = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> completedVisitId = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                type: type,
                title: title,
                description: description,
                storeId: storeId,
                territoryId: territoryId,
                priority: priority,
                dueDate: dueDate,
                status: status,
                completedAt: completedAt,
                completedVisitId: completedVisitId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, LocalTask>(table),
                  BaseReferences<_$LocalDb, $TasksTable, LocalTask>(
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

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TasksTable,
      LocalTask,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (LocalTask, BaseReferences<_$LocalDb, $TasksTable, LocalTask>),
      LocalTask,
      PrefetchHooks Function()
    >;
typedef $$TargetsTableCreateCompanionBuilder = TargetsCompanion Function({
  required String id,
  required String metric,
  required String period,
  required int targetValue,
  required String startsOn,
  Value<String?> endsOn,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$TargetsTableUpdateCompanionBuilder = TargetsCompanion Function({
  Value<String> id,
  Value<String> metric,
  Value<String> period,
  Value<int> targetValue,
  Value<String> startsOn,
  Value<String?> endsOn,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$TargetsTableFilterComposer extends Composer<_$LocalDb, $TargetsTable> {
  $$TargetsTableFilterComposer({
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

  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TargetsTableOrderingComposer
    extends Composer<_$LocalDb, $TargetsTable> {
  $$TargetsTableOrderingComposer({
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

  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TargetsTableAnnotationComposer
    extends Composer<_$LocalDb, $TargetsTable> {
  $$TargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TargetsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TargetsTable,
          LocalTarget,
          $$TargetsTableFilterComposer,
          $$TargetsTableOrderingComposer,
          $$TargetsTableAnnotationComposer,
          $$TargetsTableCreateCompanionBuilder,
          $$TargetsTableUpdateCompanionBuilder,
          (LocalTarget, BaseReferences<_$LocalDb, $TargetsTable, LocalTarget>),
          LocalTarget,
          PrefetchHooks Function()
        > {
  $$TargetsTableTableManager(_$LocalDb db, $TargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> metric = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<int> targetValue = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String?> endsOn = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetsCompanion(
                id: id,
                metric: metric,
                period: period,
                targetValue: targetValue,
                startsOn: startsOn,
                endsOn: endsOn,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String metric,
                required String period,
                required int targetValue,
                required String startsOn,
                Value<String?> endsOn = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetsCompanion.insert(
                id: id,
                metric: metric,
                period: period,
                targetValue: targetValue,
                startsOn: startsOn,
                endsOn: endsOn,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TargetsTable, LocalTarget>(table),
                  BaseReferences<_$LocalDb, $TargetsTable, LocalTarget>(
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

typedef $$TargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TargetsTable,
      LocalTarget,
      $$TargetsTableFilterComposer,
      $$TargetsTableOrderingComposer,
      $$TargetsTableAnnotationComposer,
      $$TargetsTableCreateCompanionBuilder,
      $$TargetsTableUpdateCompanionBuilder,
      (LocalTarget, BaseReferences<_$LocalDb, $TargetsTable, LocalTarget>),
      LocalTarget,
      PrefetchHooks Function()
    >;
typedef $$LookupOptionsTableCreateCompanionBuilder =
    LookupOptionsCompanion Function({
      required String id,
      required String kind,
      required String code,
      required String labelAr,
      required String labelEn,
      Value<int> sortOrder,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$LookupOptionsTableUpdateCompanionBuilder =
    LookupOptionsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> code,
      Value<String> labelAr,
      Value<String> labelEn,
      Value<int> sortOrder,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$LookupOptionsTableFilterComposer
    extends Composer<_$LocalDb, $LookupOptionsTable> {
  $$LookupOptionsTableFilterComposer({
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

  ColumnFilters<String> get labelAr => $composableBuilder(
    column: $table.labelAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelEn => $composableBuilder(
    column: $table.labelEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LookupOptionsTableOrderingComposer
    extends Composer<_$LocalDb, $LookupOptionsTable> {
  $$LookupOptionsTableOrderingComposer({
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

  ColumnOrderings<String> get labelAr => $composableBuilder(
    column: $table.labelAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelEn => $composableBuilder(
    column: $table.labelEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LookupOptionsTableAnnotationComposer
    extends Composer<_$LocalDb, $LookupOptionsTable> {
  $$LookupOptionsTableAnnotationComposer({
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

  GeneratedColumn<String> get labelAr =>
      $composableBuilder(column: $table.labelAr, builder: (column) => column);

  GeneratedColumn<String> get labelEn =>
      $composableBuilder(column: $table.labelEn, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$LookupOptionsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $LookupOptionsTable,
          LocalLookup,
          $$LookupOptionsTableFilterComposer,
          $$LookupOptionsTableOrderingComposer,
          $$LookupOptionsTableAnnotationComposer,
          $$LookupOptionsTableCreateCompanionBuilder,
          $$LookupOptionsTableUpdateCompanionBuilder,
          (
            LocalLookup,
            BaseReferences<_$LocalDb, $LookupOptionsTable, LocalLookup>,
          ),
          LocalLookup,
          PrefetchHooks Function()
        > {
  $$LookupOptionsTableTableManager(_$LocalDb db, $LookupOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LookupOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LookupOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LookupOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> labelAr = const Value.absent(),
                Value<String> labelEn = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LookupOptionsCompanion(
                id: id,
                kind: kind,
                code: code,
                labelAr: labelAr,
                labelEn: labelEn,
                sortOrder: sortOrder,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String code,
                required String labelAr,
                required String labelEn,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LookupOptionsCompanion.insert(
                id: id,
                kind: kind,
                code: code,
                labelAr: labelAr,
                labelEn: labelEn,
                sortOrder: sortOrder,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LookupOptionsTable, LocalLookup>(table),
                  BaseReferences<_$LocalDb, $LookupOptionsTable, LocalLookup>(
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

typedef $$LookupOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $LookupOptionsTable,
      LocalLookup,
      $$LookupOptionsTableFilterComposer,
      $$LookupOptionsTableOrderingComposer,
      $$LookupOptionsTableAnnotationComposer,
      $$LookupOptionsTableCreateCompanionBuilder,
      $$LookupOptionsTableUpdateCompanionBuilder,
      (
        LocalLookup,
        BaseReferences<_$LocalDb, $LookupOptionsTable, LocalLookup>,
      ),
      LocalLookup,
      PrefetchHooks Function()
    >;
typedef $$TerritoriesTableCreateCompanionBuilder =
    TerritoriesCompanion Function({
      required String id,
      required String nameAr,
      Value<String?> nameEn,
      required String governorate,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TerritoriesTableUpdateCompanionBuilder =
    TerritoriesCompanion Function({
      Value<String> id,
      Value<String> nameAr,
      Value<String?> nameEn,
      Value<String> governorate,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$TerritoriesTableFilterComposer
    extends Composer<_$LocalDb, $TerritoriesTable> {
  $$TerritoriesTableFilterComposer({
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

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get governorate => $composableBuilder(
    column: $table.governorate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TerritoriesTableOrderingComposer
    extends Composer<_$LocalDb, $TerritoriesTable> {
  $$TerritoriesTableOrderingComposer({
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

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get governorate => $composableBuilder(
    column: $table.governorate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TerritoriesTableAnnotationComposer
    extends Composer<_$LocalDb, $TerritoriesTable> {
  $$TerritoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get governorate => $composableBuilder(
    column: $table.governorate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TerritoriesTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TerritoriesTable,
          LocalTerritory,
          $$TerritoriesTableFilterComposer,
          $$TerritoriesTableOrderingComposer,
          $$TerritoriesTableAnnotationComposer,
          $$TerritoriesTableCreateCompanionBuilder,
          $$TerritoriesTableUpdateCompanionBuilder,
          (
            LocalTerritory,
            BaseReferences<_$LocalDb, $TerritoriesTable, LocalTerritory>,
          ),
          LocalTerritory,
          PrefetchHooks Function()
        > {
  $$TerritoriesTableTableManager(_$LocalDb db, $TerritoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TerritoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TerritoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TerritoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String> governorate = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TerritoriesCompanion(
                id: id,
                nameAr: nameAr,
                nameEn: nameEn,
                governorate: governorate,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nameAr,
                Value<String?> nameEn = const Value.absent(),
                required String governorate,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TerritoriesCompanion.insert(
                id: id,
                nameAr: nameAr,
                nameEn: nameEn,
                governorate: governorate,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TerritoriesTable, LocalTerritory>(table),
                  BaseReferences<_$LocalDb, $TerritoriesTable, LocalTerritory>(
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

typedef $$TerritoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TerritoriesTable,
      LocalTerritory,
      $$TerritoriesTableFilterComposer,
      $$TerritoriesTableOrderingComposer,
      $$TerritoriesTableAnnotationComposer,
      $$TerritoriesTableCreateCompanionBuilder,
      $$TerritoriesTableUpdateCompanionBuilder,
      (
        LocalTerritory,
        BaseReferences<_$LocalDb, $TerritoriesTable, LocalTerritory>,
      ),
      LocalTerritory,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required double value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<double> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$LocalDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$LocalDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$LocalDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $SettingsTable,
          LocalSetting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            LocalSetting,
            BaseReferences<_$LocalDb, $SettingsTable, LocalSetting>,
          ),
          LocalSetting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$LocalDb db, $SettingsTable table)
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
            Value<String> key = const Value.absent(),
            Value<double> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required double value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, LocalSetting>(table),
                  BaseReferences<_$LocalDb, $SettingsTable, LocalSetting>(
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
      _$LocalDb,
      $SettingsTable,
      LocalSetting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (LocalSetting, BaseReferences<_$LocalDb, $SettingsTable, LocalSetting>),
      LocalSetting,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String opId,
  required String entity,
  required String rowId,
  required String action,
  required String fieldsJson,
  required DateTime clientUpdatedAt,
  Value<String?> error,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> opId,
  Value<String> entity,
  Value<String> rowId,
  Value<String> action,
  Value<String> fieldsJson,
  Value<DateTime> clientUpdatedAt,
  Value<String?> error,
});

class $$OutboxTableFilterComposer extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LocalDb, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $OutboxTable,
          OutboxOp,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxOp, BaseReferences<_$LocalDb, $OutboxTable, OutboxOp>),
          OutboxOp,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDb db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> fieldsJson = const Value.absent(),
                Value<DateTime> clientUpdatedAt = const Value.absent(),
                Value<String?> error = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                opId: opId,
                entity: entity,
                rowId: rowId,
                action: action,
                fieldsJson: fieldsJson,
                clientUpdatedAt: clientUpdatedAt,
                error: error,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String opId,
                required String entity,
                required String rowId,
                required String action,
                required String fieldsJson,
                required DateTime clientUpdatedAt,
                Value<String?> error = const Value.absent(),
              }) => OutboxCompanion.insert(
                seq: seq,
                opId: opId,
                entity: entity,
                rowId: rowId,
                action: action,
                fieldsJson: fieldsJson,
                clientUpdatedAt: clientUpdatedAt,
                error: error,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxOp>(table),
                  BaseReferences<_$LocalDb, $OutboxTable, OutboxOp>(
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

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $OutboxTable,
      OutboxOp,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxOp, BaseReferences<_$LocalDb, $OutboxTable, OutboxOp>),
      OutboxOp,
      PrefetchHooks Function()
    >;
typedef $$KvTableCreateCompanionBuilder = KvCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KvTableUpdateCompanionBuilder = KvCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KvTableFilterComposer extends Composer<_$LocalDb, $KvTable> {
  $$KvTableFilterComposer({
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

class $$KvTableOrderingComposer extends Composer<_$LocalDb, $KvTable> {
  $$KvTableOrderingComposer({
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

class $$KvTableAnnotationComposer extends Composer<_$LocalDb, $KvTable> {
  $$KvTableAnnotationComposer({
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

class $$KvTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $KvTable,
          KvEntry,
          $$KvTableFilterComposer,
          $$KvTableOrderingComposer,
          $$KvTableAnnotationComposer,
          $$KvTableCreateCompanionBuilder,
          $$KvTableUpdateCompanionBuilder,
          (KvEntry, BaseReferences<_$LocalDb, $KvTable, KvEntry>),
          KvEntry,
          PrefetchHooks Function()
        > {
  $$KvTableTableManager(_$LocalDb db, $KvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KvTable, KvEntry>(table),
                  BaseReferences<_$LocalDb, $KvTable, KvEntry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $KvTable,
      KvEntry,
      $$KvTableFilterComposer,
      $$KvTableOrderingComposer,
      $$KvTableAnnotationComposer,
      $$KvTableCreateCompanionBuilder,
      $$KvTableUpdateCompanionBuilder,
      (KvEntry, BaseReferences<_$LocalDb, $KvTable, KvEntry>),
      KvEntry,
      PrefetchHooks Function()
    >;
typedef $$ShiftsTableCreateCompanionBuilder = ShiftsCompanion Function({
  required String id,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  Value<bool> startSent,
  Value<bool> endSent,
  Value<int> rowid,
});
typedef $$ShiftsTableUpdateCompanionBuilder = ShiftsCompanion Function({
  Value<String> id,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<bool> startSent,
  Value<bool> endSent,
  Value<int> rowid,
});

class $$ShiftsTableFilterComposer extends Composer<_$LocalDb, $ShiftsTable> {
  $$ShiftsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get startSent => $composableBuilder(
    column: $table.startSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get endSent => $composableBuilder(
    column: $table.endSent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShiftsTableOrderingComposer extends Composer<_$LocalDb, $ShiftsTable> {
  $$ShiftsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get startSent => $composableBuilder(
    column: $table.startSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get endSent => $composableBuilder(
    column: $table.endSent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShiftsTableAnnotationComposer
    extends Composer<_$LocalDb, $ShiftsTable> {
  $$ShiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<bool> get startSent =>
      $composableBuilder(column: $table.startSent, builder: (column) => column);

  GeneratedColumn<bool> get endSent =>
      $composableBuilder(column: $table.endSent, builder: (column) => column);
}

class $$ShiftsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $ShiftsTable,
          LocalShift,
          $$ShiftsTableFilterComposer,
          $$ShiftsTableOrderingComposer,
          $$ShiftsTableAnnotationComposer,
          $$ShiftsTableCreateCompanionBuilder,
          $$ShiftsTableUpdateCompanionBuilder,
          (LocalShift, BaseReferences<_$LocalDb, $ShiftsTable, LocalShift>),
          LocalShift,
          PrefetchHooks Function()
        > {
  $$ShiftsTableTableManager(_$LocalDb db, $ShiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<bool> startSent = const Value.absent(),
                Value<bool> endSent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                startSent: startSent,
                endSent: endSent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<bool> startSent = const Value.absent(),
                Value<bool> endSent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShiftsCompanion.insert(
                id: id,
                startedAt: startedAt,
                endedAt: endedAt,
                startSent: startSent,
                endSent: endSent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShiftsTable, LocalShift>(table),
                  BaseReferences<_$LocalDb, $ShiftsTable, LocalShift>(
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

typedef $$ShiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $ShiftsTable,
      LocalShift,
      $$ShiftsTableFilterComposer,
      $$ShiftsTableOrderingComposer,
      $$ShiftsTableAnnotationComposer,
      $$ShiftsTableCreateCompanionBuilder,
      $$ShiftsTableUpdateCompanionBuilder,
      (LocalShift, BaseReferences<_$LocalDb, $ShiftsTable, LocalShift>),
      LocalShift,
      PrefetchHooks Function()
    >;
typedef $$LocationPointsTableCreateCompanionBuilder =
    LocationPointsCompanion Function({
      required String id,
      Value<String?> shiftId,
      required DateTime recordedAt,
      required double lat,
      required double lng,
      Value<double?> accuracyM,
      Value<double?> speedMps,
      Value<int?> batteryPct,
      Value<bool> isMocked,
      Value<int> rowid,
    });
typedef $$LocationPointsTableUpdateCompanionBuilder =
    LocationPointsCompanion Function({
      Value<String> id,
      Value<String?> shiftId,
      Value<DateTime> recordedAt,
      Value<double> lat,
      Value<double> lng,
      Value<double?> accuracyM,
      Value<double?> speedMps,
      Value<int?> batteryPct,
      Value<bool> isMocked,
      Value<int> rowid,
    });

class $$LocationPointsTableFilterComposer
    extends Composer<_$LocalDb, $LocationPointsTable> {
  $$LocationPointsTableFilterComposer({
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

  ColumnFilters<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batteryPct => $composableBuilder(
    column: $table.batteryPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMocked => $composableBuilder(
    column: $table.isMocked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocationPointsTableOrderingComposer
    extends Composer<_$LocalDb, $LocationPointsTable> {
  $$LocationPointsTableOrderingComposer({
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

  ColumnOrderings<String> get shiftId => $composableBuilder(
    column: $table.shiftId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batteryPct => $composableBuilder(
    column: $table.batteryPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMocked => $composableBuilder(
    column: $table.isMocked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocationPointsTableAnnotationComposer
    extends Composer<_$LocalDb, $LocationPointsTable> {
  $$LocationPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get shiftId =>
      $composableBuilder(column: $table.shiftId, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<int> get batteryPct => $composableBuilder(
    column: $table.batteryPct,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMocked =>
      $composableBuilder(column: $table.isMocked, builder: (column) => column);
}

class $$LocationPointsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $LocationPointsTable,
          LocalPoint,
          $$LocationPointsTableFilterComposer,
          $$LocationPointsTableOrderingComposer,
          $$LocationPointsTableAnnotationComposer,
          $$LocationPointsTableCreateCompanionBuilder,
          $$LocationPointsTableUpdateCompanionBuilder,
          (
            LocalPoint,
            BaseReferences<_$LocalDb, $LocationPointsTable, LocalPoint>,
          ),
          LocalPoint,
          PrefetchHooks Function()
        > {
  $$LocationPointsTableTableManager(_$LocalDb db, $LocationPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> shiftId = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double?> accuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<int?> batteryPct = const Value.absent(),
                Value<bool> isMocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocationPointsCompanion(
                id: id,
                shiftId: shiftId,
                recordedAt: recordedAt,
                lat: lat,
                lng: lng,
                accuracyM: accuracyM,
                speedMps: speedMps,
                batteryPct: batteryPct,
                isMocked: isMocked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> shiftId = const Value.absent(),
                required DateTime recordedAt,
                required double lat,
                required double lng,
                Value<double?> accuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<int?> batteryPct = const Value.absent(),
                Value<bool> isMocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocationPointsCompanion.insert(
                id: id,
                shiftId: shiftId,
                recordedAt: recordedAt,
                lat: lat,
                lng: lng,
                accuracyM: accuracyM,
                speedMps: speedMps,
                batteryPct: batteryPct,
                isMocked: isMocked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocationPointsTable, LocalPoint>(table),
                  BaseReferences<_$LocalDb, $LocationPointsTable, LocalPoint>(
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

typedef $$LocationPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $LocationPointsTable,
      LocalPoint,
      $$LocationPointsTableFilterComposer,
      $$LocationPointsTableOrderingComposer,
      $$LocationPointsTableAnnotationComposer,
      $$LocationPointsTableCreateCompanionBuilder,
      $$LocationPointsTableUpdateCompanionBuilder,
      (LocalPoint, BaseReferences<_$LocalDb, $LocationPointsTable, LocalPoint>),
      LocalPoint,
      PrefetchHooks Function()
    >;
typedef $$TrackingEventsTableCreateCompanionBuilder =
    TrackingEventsCompanion Function({
      required String id,
      required String kind,
      required DateTime occurredAt,
      Value<String?> detailJson,
      Value<int> rowid,
    });
typedef $$TrackingEventsTableUpdateCompanionBuilder =
    TrackingEventsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<DateTime> occurredAt,
      Value<String?> detailJson,
      Value<int> rowid,
    });

class $$TrackingEventsTableFilterComposer
    extends Composer<_$LocalDb, $TrackingEventsTable> {
  $$TrackingEventsTableFilterComposer({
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

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackingEventsTableOrderingComposer
    extends Composer<_$LocalDb, $TrackingEventsTable> {
  $$TrackingEventsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackingEventsTableAnnotationComposer
    extends Composer<_$LocalDb, $TrackingEventsTable> {
  $$TrackingEventsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detailJson => $composableBuilder(
    column: $table.detailJson,
    builder: (column) => column,
  );
}

class $$TrackingEventsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $TrackingEventsTable,
          LocalTrackingEvent,
          $$TrackingEventsTableFilterComposer,
          $$TrackingEventsTableOrderingComposer,
          $$TrackingEventsTableAnnotationComposer,
          $$TrackingEventsTableCreateCompanionBuilder,
          $$TrackingEventsTableUpdateCompanionBuilder,
          (
            LocalTrackingEvent,
            BaseReferences<_$LocalDb, $TrackingEventsTable, LocalTrackingEvent>,
          ),
          LocalTrackingEvent,
          PrefetchHooks Function()
        > {
  $$TrackingEventsTableTableManager(_$LocalDb db, $TrackingEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackingEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackingEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackingEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String?> detailJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackingEventsCompanion(
                id: id,
                kind: kind,
                occurredAt: occurredAt,
                detailJson: detailJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required DateTime occurredAt,
                Value<String?> detailJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrackingEventsCompanion.insert(
                id: id,
                kind: kind,
                occurredAt: occurredAt,
                detailJson: detailJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrackingEventsTable, LocalTrackingEvent>(table),
                  BaseReferences<
                    _$LocalDb,
                    $TrackingEventsTable,
                    LocalTrackingEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackingEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $TrackingEventsTable,
      LocalTrackingEvent,
      $$TrackingEventsTableFilterComposer,
      $$TrackingEventsTableOrderingComposer,
      $$TrackingEventsTableAnnotationComposer,
      $$TrackingEventsTableCreateCompanionBuilder,
      $$TrackingEventsTableUpdateCompanionBuilder,
      (
        LocalTrackingEvent,
        BaseReferences<_$LocalDb, $TrackingEventsTable, LocalTrackingEvent>,
      ),
      LocalTrackingEvent,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$StoreContactsTableTableManager get storeContacts =>
      $$StoreContactsTableTableManager(_db, _db.storeContacts);
  $$VisitsTableTableManager get visits =>
      $$VisitsTableTableManager(_db, _db.visits);
  $$PhotosTableTableManager get photos =>
      $$PhotosTableTableManager(_db, _db.photos);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$TargetsTableTableManager get targets =>
      $$TargetsTableTableManager(_db, _db.targets);
  $$LookupOptionsTableTableManager get lookupOptions =>
      $$LookupOptionsTableTableManager(_db, _db.lookupOptions);
  $$TerritoriesTableTableManager get territories =>
      $$TerritoriesTableTableManager(_db, _db.territories);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$KvTableTableManager get kv => $$KvTableTableManager(_db, _db.kv);
  $$ShiftsTableTableManager get shifts =>
      $$ShiftsTableTableManager(_db, _db.shifts);
  $$LocationPointsTableTableManager get locationPoints =>
      $$LocationPointsTableTableManager(_db, _db.locationPoints);
  $$TrackingEventsTableTableManager get trackingEvents =>
      $$TrackingEventsTableTableManager(_db, _db.trackingEvents);
}
