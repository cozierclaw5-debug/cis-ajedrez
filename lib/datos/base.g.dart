// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base.dart';

// ignore_for_file: type=lint
class $BookEditionsTable extends BookEditions
    with TableInfo<$BookEditionsTable, Edicion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookEditionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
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
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicationVersionMeta =
      const VerificationMeta('publicationVersion');
  @override
  late final GeneratedColumn<String> publicationVersion =
      GeneratedColumn<String>(
        'publication_version',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _fileUriMeta = const VerificationMeta(
    'fileUri',
  );
  @override
  late final GeneratedColumn<String> fileUri = GeneratedColumn<String>(
    'file_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    editionId,
    title,
    language,
    format,
    publicationVersion,
    fileUri,
    checksum,
    pages,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_editions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Edicion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_editionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('publication_version')) {
      context.handle(
        _publicationVersionMeta,
        publicationVersion.isAcceptableOrUnknown(
          data['publication_version']!,
          _publicationVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicationVersionMeta);
    }
    if (data.containsKey('file_uri')) {
      context.handle(
        _fileUriMeta,
        fileUri.isAcceptableOrUnknown(data['file_uri']!, _fileUriMeta),
      );
    } else if (isInserting) {
      context.missing(_fileUriMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    } else if (isInserting) {
      context.missing(_pagesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {editionId};
  @override
  Edicion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Edicion(
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      publicationVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publication_version'],
      )!,
      fileUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_uri'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      )!,
    );
  }

  @override
  $BookEditionsTable createAlias(String alias) {
    return $BookEditionsTable(attachedDatabase, alias);
  }
}

class Edicion extends DataClass implements Insertable<Edicion> {
  final String editionId;
  final String title;
  final String language;
  final String format;
  final String publicationVersion;
  final String fileUri;
  final String checksum;
  final int pages;
  const Edicion({
    required this.editionId,
    required this.title,
    required this.language,
    required this.format,
    required this.publicationVersion,
    required this.fileUri,
    required this.checksum,
    required this.pages,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['edition_id'] = Variable<String>(editionId);
    map['title'] = Variable<String>(title);
    map['language'] = Variable<String>(language);
    map['format'] = Variable<String>(format);
    map['publication_version'] = Variable<String>(publicationVersion);
    map['file_uri'] = Variable<String>(fileUri);
    map['checksum'] = Variable<String>(checksum);
    map['pages'] = Variable<int>(pages);
    return map;
  }

  BookEditionsCompanion toCompanion(bool nullToAbsent) {
    return BookEditionsCompanion(
      editionId: Value(editionId),
      title: Value(title),
      language: Value(language),
      format: Value(format),
      publicationVersion: Value(publicationVersion),
      fileUri: Value(fileUri),
      checksum: Value(checksum),
      pages: Value(pages),
    );
  }

  factory Edicion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Edicion(
      editionId: serializer.fromJson<String>(json['editionId']),
      title: serializer.fromJson<String>(json['title']),
      language: serializer.fromJson<String>(json['language']),
      format: serializer.fromJson<String>(json['format']),
      publicationVersion: serializer.fromJson<String>(
        json['publicationVersion'],
      ),
      fileUri: serializer.fromJson<String>(json['fileUri']),
      checksum: serializer.fromJson<String>(json['checksum']),
      pages: serializer.fromJson<int>(json['pages']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'editionId': serializer.toJson<String>(editionId),
      'title': serializer.toJson<String>(title),
      'language': serializer.toJson<String>(language),
      'format': serializer.toJson<String>(format),
      'publicationVersion': serializer.toJson<String>(publicationVersion),
      'fileUri': serializer.toJson<String>(fileUri),
      'checksum': serializer.toJson<String>(checksum),
      'pages': serializer.toJson<int>(pages),
    };
  }

  Edicion copyWith({
    String? editionId,
    String? title,
    String? language,
    String? format,
    String? publicationVersion,
    String? fileUri,
    String? checksum,
    int? pages,
  }) => Edicion(
    editionId: editionId ?? this.editionId,
    title: title ?? this.title,
    language: language ?? this.language,
    format: format ?? this.format,
    publicationVersion: publicationVersion ?? this.publicationVersion,
    fileUri: fileUri ?? this.fileUri,
    checksum: checksum ?? this.checksum,
    pages: pages ?? this.pages,
  );
  Edicion copyWithCompanion(BookEditionsCompanion data) {
    return Edicion(
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
      title: data.title.present ? data.title.value : this.title,
      language: data.language.present ? data.language.value : this.language,
      format: data.format.present ? data.format.value : this.format,
      publicationVersion: data.publicationVersion.present
          ? data.publicationVersion.value
          : this.publicationVersion,
      fileUri: data.fileUri.present ? data.fileUri.value : this.fileUri,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      pages: data.pages.present ? data.pages.value : this.pages,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Edicion(')
          ..write('editionId: $editionId, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('format: $format, ')
          ..write('publicationVersion: $publicationVersion, ')
          ..write('fileUri: $fileUri, ')
          ..write('checksum: $checksum, ')
          ..write('pages: $pages')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    editionId,
    title,
    language,
    format,
    publicationVersion,
    fileUri,
    checksum,
    pages,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Edicion &&
          other.editionId == this.editionId &&
          other.title == this.title &&
          other.language == this.language &&
          other.format == this.format &&
          other.publicationVersion == this.publicationVersion &&
          other.fileUri == this.fileUri &&
          other.checksum == this.checksum &&
          other.pages == this.pages);
}

class BookEditionsCompanion extends UpdateCompanion<Edicion> {
  final Value<String> editionId;
  final Value<String> title;
  final Value<String> language;
  final Value<String> format;
  final Value<String> publicationVersion;
  final Value<String> fileUri;
  final Value<String> checksum;
  final Value<int> pages;
  final Value<int> rowid;
  const BookEditionsCompanion({
    this.editionId = const Value.absent(),
    this.title = const Value.absent(),
    this.language = const Value.absent(),
    this.format = const Value.absent(),
    this.publicationVersion = const Value.absent(),
    this.fileUri = const Value.absent(),
    this.checksum = const Value.absent(),
    this.pages = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookEditionsCompanion.insert({
    required String editionId,
    required String title,
    required String language,
    required String format,
    required String publicationVersion,
    required String fileUri,
    required String checksum,
    required int pages,
    this.rowid = const Value.absent(),
  }) : editionId = Value(editionId),
       title = Value(title),
       language = Value(language),
       format = Value(format),
       publicationVersion = Value(publicationVersion),
       fileUri = Value(fileUri),
       checksum = Value(checksum),
       pages = Value(pages);
  static Insertable<Edicion> custom({
    Expression<String>? editionId,
    Expression<String>? title,
    Expression<String>? language,
    Expression<String>? format,
    Expression<String>? publicationVersion,
    Expression<String>? fileUri,
    Expression<String>? checksum,
    Expression<int>? pages,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (editionId != null) 'edition_id': editionId,
      if (title != null) 'title': title,
      if (language != null) 'language': language,
      if (format != null) 'format': format,
      if (publicationVersion != null) 'publication_version': publicationVersion,
      if (fileUri != null) 'file_uri': fileUri,
      if (checksum != null) 'checksum': checksum,
      if (pages != null) 'pages': pages,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookEditionsCompanion copyWith({
    Value<String>? editionId,
    Value<String>? title,
    Value<String>? language,
    Value<String>? format,
    Value<String>? publicationVersion,
    Value<String>? fileUri,
    Value<String>? checksum,
    Value<int>? pages,
    Value<int>? rowid,
  }) {
    return BookEditionsCompanion(
      editionId: editionId ?? this.editionId,
      title: title ?? this.title,
      language: language ?? this.language,
      format: format ?? this.format,
      publicationVersion: publicationVersion ?? this.publicationVersion,
      fileUri: fileUri ?? this.fileUri,
      checksum: checksum ?? this.checksum,
      pages: pages ?? this.pages,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (publicationVersion.present) {
      map['publication_version'] = Variable<String>(publicationVersion.value);
    }
    if (fileUri.present) {
      map['file_uri'] = Variable<String>(fileUri.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookEditionsCompanion(')
          ..write('editionId: $editionId, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('format: $format, ')
          ..write('publicationVersion: $publicationVersion, ')
          ..write('fileUri: $fileUri, ')
          ..write('checksum: $checksum, ')
          ..write('pages: $pages, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookLocationsTable extends BookLocations
    with TableInfo<$BookLocationsTable, Ubicacion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_editions (edition_id)',
    ),
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<int> volume = GeneratedColumn<int>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partMeta = const VerificationMeta('part');
  @override
  late final GeneratedColumn<String> part = GeneratedColumn<String>(
    'part',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<int> chapter = GeneratedColumn<int>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageStartMeta = const VerificationMeta(
    'pageStart',
  );
  @override
  late final GeneratedColumn<int> pageStart = GeneratedColumn<int>(
    'page_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageEndMeta = const VerificationMeta(
    'pageEnd',
  );
  @override
  late final GeneratedColumn<int> pageEnd = GeneratedColumn<int>(
    'page_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    locationId,
    editionId,
    volume,
    part,
    chapter,
    topic,
    pageStart,
    pageEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ubicacion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_editionIdMeta);
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMeta);
    }
    if (data.containsKey('part')) {
      context.handle(
        _partMeta,
        part.isAcceptableOrUnknown(data['part']!, _partMeta),
      );
    } else if (isInserting) {
      context.missing(_partMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('page_start')) {
      context.handle(
        _pageStartMeta,
        pageStart.isAcceptableOrUnknown(data['page_start']!, _pageStartMeta),
      );
    } else if (isInserting) {
      context.missing(_pageStartMeta);
    }
    if (data.containsKey('page_end')) {
      context.handle(
        _pageEndMeta,
        pageEnd.isAcceptableOrUnknown(data['page_end']!, _pageEndMeta),
      );
    } else if (isInserting) {
      context.missing(_pageEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locationId};
  @override
  Ubicacion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ubicacion(
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume'],
      )!,
      part: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      pageStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_start'],
      )!,
      pageEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_end'],
      )!,
    );
  }

  @override
  $BookLocationsTable createAlias(String alias) {
    return $BookLocationsTable(attachedDatabase, alias);
  }
}

class Ubicacion extends DataClass implements Insertable<Ubicacion> {
  final String locationId;
  final String editionId;
  final int volume;
  final String part;
  final int chapter;
  final String topic;
  final int pageStart;
  final int pageEnd;
  const Ubicacion({
    required this.locationId,
    required this.editionId,
    required this.volume,
    required this.part,
    required this.chapter,
    required this.topic,
    required this.pageStart,
    required this.pageEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['location_id'] = Variable<String>(locationId);
    map['edition_id'] = Variable<String>(editionId);
    map['volume'] = Variable<int>(volume);
    map['part'] = Variable<String>(part);
    map['chapter'] = Variable<int>(chapter);
    map['topic'] = Variable<String>(topic);
    map['page_start'] = Variable<int>(pageStart);
    map['page_end'] = Variable<int>(pageEnd);
    return map;
  }

  BookLocationsCompanion toCompanion(bool nullToAbsent) {
    return BookLocationsCompanion(
      locationId: Value(locationId),
      editionId: Value(editionId),
      volume: Value(volume),
      part: Value(part),
      chapter: Value(chapter),
      topic: Value(topic),
      pageStart: Value(pageStart),
      pageEnd: Value(pageEnd),
    );
  }

  factory Ubicacion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ubicacion(
      locationId: serializer.fromJson<String>(json['locationId']),
      editionId: serializer.fromJson<String>(json['editionId']),
      volume: serializer.fromJson<int>(json['volume']),
      part: serializer.fromJson<String>(json['part']),
      chapter: serializer.fromJson<int>(json['chapter']),
      topic: serializer.fromJson<String>(json['topic']),
      pageStart: serializer.fromJson<int>(json['pageStart']),
      pageEnd: serializer.fromJson<int>(json['pageEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locationId': serializer.toJson<String>(locationId),
      'editionId': serializer.toJson<String>(editionId),
      'volume': serializer.toJson<int>(volume),
      'part': serializer.toJson<String>(part),
      'chapter': serializer.toJson<int>(chapter),
      'topic': serializer.toJson<String>(topic),
      'pageStart': serializer.toJson<int>(pageStart),
      'pageEnd': serializer.toJson<int>(pageEnd),
    };
  }

  Ubicacion copyWith({
    String? locationId,
    String? editionId,
    int? volume,
    String? part,
    int? chapter,
    String? topic,
    int? pageStart,
    int? pageEnd,
  }) => Ubicacion(
    locationId: locationId ?? this.locationId,
    editionId: editionId ?? this.editionId,
    volume: volume ?? this.volume,
    part: part ?? this.part,
    chapter: chapter ?? this.chapter,
    topic: topic ?? this.topic,
    pageStart: pageStart ?? this.pageStart,
    pageEnd: pageEnd ?? this.pageEnd,
  );
  Ubicacion copyWithCompanion(BookLocationsCompanion data) {
    return Ubicacion(
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
      volume: data.volume.present ? data.volume.value : this.volume,
      part: data.part.present ? data.part.value : this.part,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      topic: data.topic.present ? data.topic.value : this.topic,
      pageStart: data.pageStart.present ? data.pageStart.value : this.pageStart,
      pageEnd: data.pageEnd.present ? data.pageEnd.value : this.pageEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ubicacion(')
          ..write('locationId: $locationId, ')
          ..write('editionId: $editionId, ')
          ..write('volume: $volume, ')
          ..write('part: $part, ')
          ..write('chapter: $chapter, ')
          ..write('topic: $topic, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    locationId,
    editionId,
    volume,
    part,
    chapter,
    topic,
    pageStart,
    pageEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ubicacion &&
          other.locationId == this.locationId &&
          other.editionId == this.editionId &&
          other.volume == this.volume &&
          other.part == this.part &&
          other.chapter == this.chapter &&
          other.topic == this.topic &&
          other.pageStart == this.pageStart &&
          other.pageEnd == this.pageEnd);
}

class BookLocationsCompanion extends UpdateCompanion<Ubicacion> {
  final Value<String> locationId;
  final Value<String> editionId;
  final Value<int> volume;
  final Value<String> part;
  final Value<int> chapter;
  final Value<String> topic;
  final Value<int> pageStart;
  final Value<int> pageEnd;
  final Value<int> rowid;
  const BookLocationsCompanion({
    this.locationId = const Value.absent(),
    this.editionId = const Value.absent(),
    this.volume = const Value.absent(),
    this.part = const Value.absent(),
    this.chapter = const Value.absent(),
    this.topic = const Value.absent(),
    this.pageStart = const Value.absent(),
    this.pageEnd = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookLocationsCompanion.insert({
    required String locationId,
    required String editionId,
    required int volume,
    required String part,
    required int chapter,
    required String topic,
    required int pageStart,
    required int pageEnd,
    this.rowid = const Value.absent(),
  }) : locationId = Value(locationId),
       editionId = Value(editionId),
       volume = Value(volume),
       part = Value(part),
       chapter = Value(chapter),
       topic = Value(topic),
       pageStart = Value(pageStart),
       pageEnd = Value(pageEnd);
  static Insertable<Ubicacion> custom({
    Expression<String>? locationId,
    Expression<String>? editionId,
    Expression<int>? volume,
    Expression<String>? part,
    Expression<int>? chapter,
    Expression<String>? topic,
    Expression<int>? pageStart,
    Expression<int>? pageEnd,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (locationId != null) 'location_id': locationId,
      if (editionId != null) 'edition_id': editionId,
      if (volume != null) 'volume': volume,
      if (part != null) 'part': part,
      if (chapter != null) 'chapter': chapter,
      if (topic != null) 'topic': topic,
      if (pageStart != null) 'page_start': pageStart,
      if (pageEnd != null) 'page_end': pageEnd,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookLocationsCompanion copyWith({
    Value<String>? locationId,
    Value<String>? editionId,
    Value<int>? volume,
    Value<String>? part,
    Value<int>? chapter,
    Value<String>? topic,
    Value<int>? pageStart,
    Value<int>? pageEnd,
    Value<int>? rowid,
  }) {
    return BookLocationsCompanion(
      locationId: locationId ?? this.locationId,
      editionId: editionId ?? this.editionId,
      volume: volume ?? this.volume,
      part: part ?? this.part,
      chapter: chapter ?? this.chapter,
      topic: topic ?? this.topic,
      pageStart: pageStart ?? this.pageStart,
      pageEnd: pageEnd ?? this.pageEnd,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    if (volume.present) {
      map['volume'] = Variable<int>(volume.value);
    }
    if (part.present) {
      map['part'] = Variable<String>(part.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<int>(chapter.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (pageStart.present) {
      map['page_start'] = Variable<int>(pageStart.value);
    }
    if (pageEnd.present) {
      map['page_end'] = Variable<int>(pageEnd.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookLocationsCompanion(')
          ..write('locationId: $locationId, ')
          ..write('editionId: $editionId, ')
          ..write('volume: $volume, ')
          ..write('part: $part, ')
          ..write('chapter: $chapter, ')
          ..write('topic: $topic, ')
          ..write('pageStart: $pageStart, ')
          ..write('pageEnd: $pageEnd, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Ejercicio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_locations (location_id)',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mateInMeta = const VerificationMeta('mateIn');
  @override
  late final GeneratedColumn<int> mateIn = GeneratedColumn<int>(
    'mate_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sideToMoveMeta = const VerificationMeta(
    'sideToMove',
  );
  @override
  late final GeneratedColumn<String> sideToMove = GeneratedColumn<String>(
    'side_to_move',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionFenMeta = const VerificationMeta(
    'positionFen',
  );
  @override
  late final GeneratedColumn<String> positionFen = GeneratedColumn<String>(
    'position_fen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionDescriptionMeta =
      const VerificationMeta('positionDescription');
  @override
  late final GeneratedColumn<String> positionDescription =
      GeneratedColumn<String>(
        'position_description',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _solutionDataMeta = const VerificationMeta(
    'solutionData',
  );
  @override
  late final GeneratedColumn<String> solutionData = GeneratedColumn<String>(
    'solution_data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _solutionExplanationMeta =
      const VerificationMeta('solutionExplanation');
  @override
  late final GeneratedColumn<String> solutionExplanation =
      GeneratedColumn<String>(
        'solution_explanation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>(
        'verification_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceReferenceMeta = const VerificationMeta(
    'sourceReference',
  );
  @override
  late final GeneratedColumn<String> sourceReference = GeneratedColumn<String>(
    'source_reference',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('mate'),
  );
  static const VerificationMeta _statementMeta = const VerificationMeta(
    'statement',
  );
  @override
  late final GeneratedColumn<String> statement = GeneratedColumn<String>(
    'statement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    exerciseId,
    locationId,
    number,
    title,
    pattern,
    mateIn,
    page,
    sideToMove,
    positionFen,
    positionDescription,
    solutionData,
    solutionExplanation,
    verificationStatus,
    sourceReference,
    kind,
    statement,
    data,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ejercicio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('mate_in')) {
      context.handle(
        _mateInMeta,
        mateIn.isAcceptableOrUnknown(data['mate_in']!, _mateInMeta),
      );
    } else if (isInserting) {
      context.missing(_mateInMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('side_to_move')) {
      context.handle(
        _sideToMoveMeta,
        sideToMove.isAcceptableOrUnknown(
          data['side_to_move']!,
          _sideToMoveMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sideToMoveMeta);
    }
    if (data.containsKey('position_fen')) {
      context.handle(
        _positionFenMeta,
        positionFen.isAcceptableOrUnknown(
          data['position_fen']!,
          _positionFenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionFenMeta);
    }
    if (data.containsKey('position_description')) {
      context.handle(
        _positionDescriptionMeta,
        positionDescription.isAcceptableOrUnknown(
          data['position_description']!,
          _positionDescriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionDescriptionMeta);
    }
    if (data.containsKey('solution_data')) {
      context.handle(
        _solutionDataMeta,
        solutionData.isAcceptableOrUnknown(
          data['solution_data']!,
          _solutionDataMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_solutionDataMeta);
    }
    if (data.containsKey('solution_explanation')) {
      context.handle(
        _solutionExplanationMeta,
        solutionExplanation.isAcceptableOrUnknown(
          data['solution_explanation']!,
          _solutionExplanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_solutionExplanationMeta);
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationStatusMeta);
    }
    if (data.containsKey('source_reference')) {
      context.handle(
        _sourceReferenceMeta,
        sourceReference.isAcceptableOrUnknown(
          data['source_reference']!,
          _sourceReferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceReferenceMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('statement')) {
      context.handle(
        _statementMeta,
        statement.isAcceptableOrUnknown(data['statement']!, _statementMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseId};
  @override
  Ejercicio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ejercicio(
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      mateIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mate_in'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      sideToMove: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side_to_move'],
      )!,
      positionFen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position_fen'],
      )!,
      positionDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}position_description'],
      )!,
      solutionData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}solution_data'],
      )!,
      solutionExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}solution_explanation'],
      )!,
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      sourceReference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_reference'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      statement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statement'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }
}

class Ejercicio extends DataClass implements Insertable<Ejercicio> {
  final String exerciseId;
  final String locationId;
  final int number;
  final String title;
  final String pattern;

  /// 0 si no es un ejercicio de mate.
  final int mateIn;
  final int page;
  final String sideToMove;
  final String positionFen;
  final String positionDescription;

  /// Línea principal en UCI, separada por espacios.
  final String solutionData;
  final String solutionExplanation;
  final String verificationStatus;
  final String sourceReference;

  /// Tipo de ejercicio: «mate» o uno de los demás del libro.
  final String kind;
  final String statement;

  /// Ejercicio original completo en JSON, con la respuesta y los datos propios de cada tipo.
  final String data;
  const Ejercicio({
    required this.exerciseId,
    required this.locationId,
    required this.number,
    required this.title,
    required this.pattern,
    required this.mateIn,
    required this.page,
    required this.sideToMove,
    required this.positionFen,
    required this.positionDescription,
    required this.solutionData,
    required this.solutionExplanation,
    required this.verificationStatus,
    required this.sourceReference,
    required this.kind,
    required this.statement,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_id'] = Variable<String>(exerciseId);
    map['location_id'] = Variable<String>(locationId);
    map['number'] = Variable<int>(number);
    map['title'] = Variable<String>(title);
    map['pattern'] = Variable<String>(pattern);
    map['mate_in'] = Variable<int>(mateIn);
    map['page'] = Variable<int>(page);
    map['side_to_move'] = Variable<String>(sideToMove);
    map['position_fen'] = Variable<String>(positionFen);
    map['position_description'] = Variable<String>(positionDescription);
    map['solution_data'] = Variable<String>(solutionData);
    map['solution_explanation'] = Variable<String>(solutionExplanation);
    map['verification_status'] = Variable<String>(verificationStatus);
    map['source_reference'] = Variable<String>(sourceReference);
    map['kind'] = Variable<String>(kind);
    map['statement'] = Variable<String>(statement);
    map['data'] = Variable<String>(data);
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      exerciseId: Value(exerciseId),
      locationId: Value(locationId),
      number: Value(number),
      title: Value(title),
      pattern: Value(pattern),
      mateIn: Value(mateIn),
      page: Value(page),
      sideToMove: Value(sideToMove),
      positionFen: Value(positionFen),
      positionDescription: Value(positionDescription),
      solutionData: Value(solutionData),
      solutionExplanation: Value(solutionExplanation),
      verificationStatus: Value(verificationStatus),
      sourceReference: Value(sourceReference),
      kind: Value(kind),
      statement: Value(statement),
      data: Value(data),
    );
  }

  factory Ejercicio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ejercicio(
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      number: serializer.fromJson<int>(json['number']),
      title: serializer.fromJson<String>(json['title']),
      pattern: serializer.fromJson<String>(json['pattern']),
      mateIn: serializer.fromJson<int>(json['mateIn']),
      page: serializer.fromJson<int>(json['page']),
      sideToMove: serializer.fromJson<String>(json['sideToMove']),
      positionFen: serializer.fromJson<String>(json['positionFen']),
      positionDescription: serializer.fromJson<String>(
        json['positionDescription'],
      ),
      solutionData: serializer.fromJson<String>(json['solutionData']),
      solutionExplanation: serializer.fromJson<String>(
        json['solutionExplanation'],
      ),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      sourceReference: serializer.fromJson<String>(json['sourceReference']),
      kind: serializer.fromJson<String>(json['kind']),
      statement: serializer.fromJson<String>(json['statement']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseId': serializer.toJson<String>(exerciseId),
      'locationId': serializer.toJson<String>(locationId),
      'number': serializer.toJson<int>(number),
      'title': serializer.toJson<String>(title),
      'pattern': serializer.toJson<String>(pattern),
      'mateIn': serializer.toJson<int>(mateIn),
      'page': serializer.toJson<int>(page),
      'sideToMove': serializer.toJson<String>(sideToMove),
      'positionFen': serializer.toJson<String>(positionFen),
      'positionDescription': serializer.toJson<String>(positionDescription),
      'solutionData': serializer.toJson<String>(solutionData),
      'solutionExplanation': serializer.toJson<String>(solutionExplanation),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'sourceReference': serializer.toJson<String>(sourceReference),
      'kind': serializer.toJson<String>(kind),
      'statement': serializer.toJson<String>(statement),
      'data': serializer.toJson<String>(data),
    };
  }

  Ejercicio copyWith({
    String? exerciseId,
    String? locationId,
    int? number,
    String? title,
    String? pattern,
    int? mateIn,
    int? page,
    String? sideToMove,
    String? positionFen,
    String? positionDescription,
    String? solutionData,
    String? solutionExplanation,
    String? verificationStatus,
    String? sourceReference,
    String? kind,
    String? statement,
    String? data,
  }) => Ejercicio(
    exerciseId: exerciseId ?? this.exerciseId,
    locationId: locationId ?? this.locationId,
    number: number ?? this.number,
    title: title ?? this.title,
    pattern: pattern ?? this.pattern,
    mateIn: mateIn ?? this.mateIn,
    page: page ?? this.page,
    sideToMove: sideToMove ?? this.sideToMove,
    positionFen: positionFen ?? this.positionFen,
    positionDescription: positionDescription ?? this.positionDescription,
    solutionData: solutionData ?? this.solutionData,
    solutionExplanation: solutionExplanation ?? this.solutionExplanation,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    sourceReference: sourceReference ?? this.sourceReference,
    kind: kind ?? this.kind,
    statement: statement ?? this.statement,
    data: data ?? this.data,
  );
  Ejercicio copyWithCompanion(ExercisesCompanion data) {
    return Ejercicio(
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      mateIn: data.mateIn.present ? data.mateIn.value : this.mateIn,
      page: data.page.present ? data.page.value : this.page,
      sideToMove: data.sideToMove.present
          ? data.sideToMove.value
          : this.sideToMove,
      positionFen: data.positionFen.present
          ? data.positionFen.value
          : this.positionFen,
      positionDescription: data.positionDescription.present
          ? data.positionDescription.value
          : this.positionDescription,
      solutionData: data.solutionData.present
          ? data.solutionData.value
          : this.solutionData,
      solutionExplanation: data.solutionExplanation.present
          ? data.solutionExplanation.value
          : this.solutionExplanation,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      sourceReference: data.sourceReference.present
          ? data.sourceReference.value
          : this.sourceReference,
      kind: data.kind.present ? data.kind.value : this.kind,
      statement: data.statement.present ? data.statement.value : this.statement,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ejercicio(')
          ..write('exerciseId: $exerciseId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('pattern: $pattern, ')
          ..write('mateIn: $mateIn, ')
          ..write('page: $page, ')
          ..write('sideToMove: $sideToMove, ')
          ..write('positionFen: $positionFen, ')
          ..write('positionDescription: $positionDescription, ')
          ..write('solutionData: $solutionData, ')
          ..write('solutionExplanation: $solutionExplanation, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('kind: $kind, ')
          ..write('statement: $statement, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    exerciseId,
    locationId,
    number,
    title,
    pattern,
    mateIn,
    page,
    sideToMove,
    positionFen,
    positionDescription,
    solutionData,
    solutionExplanation,
    verificationStatus,
    sourceReference,
    kind,
    statement,
    data,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ejercicio &&
          other.exerciseId == this.exerciseId &&
          other.locationId == this.locationId &&
          other.number == this.number &&
          other.title == this.title &&
          other.pattern == this.pattern &&
          other.mateIn == this.mateIn &&
          other.page == this.page &&
          other.sideToMove == this.sideToMove &&
          other.positionFen == this.positionFen &&
          other.positionDescription == this.positionDescription &&
          other.solutionData == this.solutionData &&
          other.solutionExplanation == this.solutionExplanation &&
          other.verificationStatus == this.verificationStatus &&
          other.sourceReference == this.sourceReference &&
          other.kind == this.kind &&
          other.statement == this.statement &&
          other.data == this.data);
}

class ExercisesCompanion extends UpdateCompanion<Ejercicio> {
  final Value<String> exerciseId;
  final Value<String> locationId;
  final Value<int> number;
  final Value<String> title;
  final Value<String> pattern;
  final Value<int> mateIn;
  final Value<int> page;
  final Value<String> sideToMove;
  final Value<String> positionFen;
  final Value<String> positionDescription;
  final Value<String> solutionData;
  final Value<String> solutionExplanation;
  final Value<String> verificationStatus;
  final Value<String> sourceReference;
  final Value<String> kind;
  final Value<String> statement;
  final Value<String> data;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.exerciseId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.pattern = const Value.absent(),
    this.mateIn = const Value.absent(),
    this.page = const Value.absent(),
    this.sideToMove = const Value.absent(),
    this.positionFen = const Value.absent(),
    this.positionDescription = const Value.absent(),
    this.solutionData = const Value.absent(),
    this.solutionExplanation = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.sourceReference = const Value.absent(),
    this.kind = const Value.absent(),
    this.statement = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    required String exerciseId,
    required String locationId,
    required int number,
    required String title,
    required String pattern,
    required int mateIn,
    required int page,
    required String sideToMove,
    required String positionFen,
    required String positionDescription,
    required String solutionData,
    required String solutionExplanation,
    required String verificationStatus,
    required String sourceReference,
    this.kind = const Value.absent(),
    this.statement = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : exerciseId = Value(exerciseId),
       locationId = Value(locationId),
       number = Value(number),
       title = Value(title),
       pattern = Value(pattern),
       mateIn = Value(mateIn),
       page = Value(page),
       sideToMove = Value(sideToMove),
       positionFen = Value(positionFen),
       positionDescription = Value(positionDescription),
       solutionData = Value(solutionData),
       solutionExplanation = Value(solutionExplanation),
       verificationStatus = Value(verificationStatus),
       sourceReference = Value(sourceReference);
  static Insertable<Ejercicio> custom({
    Expression<String>? exerciseId,
    Expression<String>? locationId,
    Expression<int>? number,
    Expression<String>? title,
    Expression<String>? pattern,
    Expression<int>? mateIn,
    Expression<int>? page,
    Expression<String>? sideToMove,
    Expression<String>? positionFen,
    Expression<String>? positionDescription,
    Expression<String>? solutionData,
    Expression<String>? solutionExplanation,
    Expression<String>? verificationStatus,
    Expression<String>? sourceReference,
    Expression<String>? kind,
    Expression<String>? statement,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (locationId != null) 'location_id': locationId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (pattern != null) 'pattern': pattern,
      if (mateIn != null) 'mate_in': mateIn,
      if (page != null) 'page': page,
      if (sideToMove != null) 'side_to_move': sideToMove,
      if (positionFen != null) 'position_fen': positionFen,
      if (positionDescription != null)
        'position_description': positionDescription,
      if (solutionData != null) 'solution_data': solutionData,
      if (solutionExplanation != null)
        'solution_explanation': solutionExplanation,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (sourceReference != null) 'source_reference': sourceReference,
      if (kind != null) 'kind': kind,
      if (statement != null) 'statement': statement,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<String>? exerciseId,
    Value<String>? locationId,
    Value<int>? number,
    Value<String>? title,
    Value<String>? pattern,
    Value<int>? mateIn,
    Value<int>? page,
    Value<String>? sideToMove,
    Value<String>? positionFen,
    Value<String>? positionDescription,
    Value<String>? solutionData,
    Value<String>? solutionExplanation,
    Value<String>? verificationStatus,
    Value<String>? sourceReference,
    Value<String>? kind,
    Value<String>? statement,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      exerciseId: exerciseId ?? this.exerciseId,
      locationId: locationId ?? this.locationId,
      number: number ?? this.number,
      title: title ?? this.title,
      pattern: pattern ?? this.pattern,
      mateIn: mateIn ?? this.mateIn,
      page: page ?? this.page,
      sideToMove: sideToMove ?? this.sideToMove,
      positionFen: positionFen ?? this.positionFen,
      positionDescription: positionDescription ?? this.positionDescription,
      solutionData: solutionData ?? this.solutionData,
      solutionExplanation: solutionExplanation ?? this.solutionExplanation,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      sourceReference: sourceReference ?? this.sourceReference,
      kind: kind ?? this.kind,
      statement: statement ?? this.statement,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (mateIn.present) {
      map['mate_in'] = Variable<int>(mateIn.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (sideToMove.present) {
      map['side_to_move'] = Variable<String>(sideToMove.value);
    }
    if (positionFen.present) {
      map['position_fen'] = Variable<String>(positionFen.value);
    }
    if (positionDescription.present) {
      map['position_description'] = Variable<String>(positionDescription.value);
    }
    if (solutionData.present) {
      map['solution_data'] = Variable<String>(solutionData.value);
    }
    if (solutionExplanation.present) {
      map['solution_explanation'] = Variable<String>(solutionExplanation.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (sourceReference.present) {
      map['source_reference'] = Variable<String>(sourceReference.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (statement.present) {
      map['statement'] = Variable<String>(statement.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('exerciseId: $exerciseId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('pattern: $pattern, ')
          ..write('mateIn: $mateIn, ')
          ..write('page: $page, ')
          ..write('sideToMove: $sideToMove, ')
          ..write('positionFen: $positionFen, ')
          ..write('positionDescription: $positionDescription, ')
          ..write('solutionData: $solutionData, ')
          ..write('solutionExplanation: $solutionExplanation, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('sourceReference: $sourceReference, ')
          ..write('kind: $kind, ')
          ..write('statement: $statement, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrainingAttemptsTable extends TrainingAttempts
    with TableInfo<$TrainingAttemptsTable, Intento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrainingAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<String> attemptId = GeneratedColumn<String>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (exercise_id)',
    ),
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
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Modo, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Modo>($TrainingAttemptsTable.$convertermode);
  @override
  late final GeneratedColumnWithTypeConverter<Estado, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Estado>($TrainingAttemptsTable.$converterstatus);
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<String> moves = GeneratedColumn<String>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorsMeta = const VerificationMeta('errors');
  @override
  late final GeneratedColumn<int> errors = GeneratedColumn<int>(
    'errors',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selfAssessedMeta = const VerificationMeta(
    'selfAssessed',
  );
  @override
  late final GeneratedColumn<bool> selfAssessed = GeneratedColumn<bool>(
    'self_assessed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("self_assessed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    attemptId,
    exerciseId,
    startedAt,
    finishedAt,
    seconds,
    mode,
    status,
    moves,
    hintsUsed,
    errors,
    selfAssessed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'training_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Intento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_hintsUsedMeta);
    }
    if (data.containsKey('errors')) {
      context.handle(
        _errorsMeta,
        errors.isAcceptableOrUnknown(data['errors']!, _errorsMeta),
      );
    } else if (isInserting) {
      context.missing(_errorsMeta);
    }
    if (data.containsKey('self_assessed')) {
      context.handle(
        _selfAssessedMeta,
        selfAssessed.isAcceptableOrUnknown(
          data['self_assessed']!,
          _selfAssessedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selfAssessedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attemptId};
  @override
  Intento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Intento(
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attempt_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      mode: $TrainingAttemptsTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      status: $TrainingAttemptsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moves'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      errors: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errors'],
      )!,
      selfAssessed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}self_assessed'],
      )!,
    );
  }

  @override
  $TrainingAttemptsTable createAlias(String alias) {
    return $TrainingAttemptsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Modo, String, String> $convertermode =
      const EnumNameConverter<Modo>(Modo.values);
  static JsonTypeConverter2<Estado, String, String> $converterstatus =
      const EnumNameConverter<Estado>(Estado.values);
}

class Intento extends DataClass implements Insertable<Intento> {
  final String attemptId;
  final String exerciseId;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// Tiempo activo, sin contar las pausas.
  final int seconds;
  final Modo mode;
  final Estado status;
  final String moves;
  final int hintsUsed;
  final int errors;
  final bool selfAssessed;
  const Intento({
    required this.attemptId,
    required this.exerciseId,
    required this.startedAt,
    required this.finishedAt,
    required this.seconds,
    required this.mode,
    required this.status,
    required this.moves,
    required this.hintsUsed,
    required this.errors,
    required this.selfAssessed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attempt_id'] = Variable<String>(attemptId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    map['seconds'] = Variable<int>(seconds);
    {
      map['mode'] = Variable<String>(
        $TrainingAttemptsTable.$convertermode.toSql(mode),
      );
    }
    {
      map['status'] = Variable<String>(
        $TrainingAttemptsTable.$converterstatus.toSql(status),
      );
    }
    map['moves'] = Variable<String>(moves);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['errors'] = Variable<int>(errors);
    map['self_assessed'] = Variable<bool>(selfAssessed);
    return map;
  }

  TrainingAttemptsCompanion toCompanion(bool nullToAbsent) {
    return TrainingAttemptsCompanion(
      attemptId: Value(attemptId),
      exerciseId: Value(exerciseId),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      seconds: Value(seconds),
      mode: Value(mode),
      status: Value(status),
      moves: Value(moves),
      hintsUsed: Value(hintsUsed),
      errors: Value(errors),
      selfAssessed: Value(selfAssessed),
    );
  }

  factory Intento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Intento(
      attemptId: serializer.fromJson<String>(json['attemptId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
      seconds: serializer.fromJson<int>(json['seconds']),
      mode: $TrainingAttemptsTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      status: $TrainingAttemptsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      moves: serializer.fromJson<String>(json['moves']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      errors: serializer.fromJson<int>(json['errors']),
      selfAssessed: serializer.fromJson<bool>(json['selfAssessed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attemptId': serializer.toJson<String>(attemptId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
      'seconds': serializer.toJson<int>(seconds),
      'mode': serializer.toJson<String>(
        $TrainingAttemptsTable.$convertermode.toJson(mode),
      ),
      'status': serializer.toJson<String>(
        $TrainingAttemptsTable.$converterstatus.toJson(status),
      ),
      'moves': serializer.toJson<String>(moves),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'errors': serializer.toJson<int>(errors),
      'selfAssessed': serializer.toJson<bool>(selfAssessed),
    };
  }

  Intento copyWith({
    String? attemptId,
    String? exerciseId,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? seconds,
    Modo? mode,
    Estado? status,
    String? moves,
    int? hintsUsed,
    int? errors,
    bool? selfAssessed,
  }) => Intento(
    attemptId: attemptId ?? this.attemptId,
    exerciseId: exerciseId ?? this.exerciseId,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    seconds: seconds ?? this.seconds,
    mode: mode ?? this.mode,
    status: status ?? this.status,
    moves: moves ?? this.moves,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    errors: errors ?? this.errors,
    selfAssessed: selfAssessed ?? this.selfAssessed,
  );
  Intento copyWithCompanion(TrainingAttemptsCompanion data) {
    return Intento(
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      moves: data.moves.present ? data.moves.value : this.moves,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      errors: data.errors.present ? data.errors.value : this.errors,
      selfAssessed: data.selfAssessed.present
          ? data.selfAssessed.value
          : this.selfAssessed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Intento(')
          ..write('attemptId: $attemptId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seconds: $seconds, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('moves: $moves, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('errors: $errors, ')
          ..write('selfAssessed: $selfAssessed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    attemptId,
    exerciseId,
    startedAt,
    finishedAt,
    seconds,
    mode,
    status,
    moves,
    hintsUsed,
    errors,
    selfAssessed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Intento &&
          other.attemptId == this.attemptId &&
          other.exerciseId == this.exerciseId &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.seconds == this.seconds &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.moves == this.moves &&
          other.hintsUsed == this.hintsUsed &&
          other.errors == this.errors &&
          other.selfAssessed == this.selfAssessed);
}

class TrainingAttemptsCompanion extends UpdateCompanion<Intento> {
  final Value<String> attemptId;
  final Value<String> exerciseId;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<int> seconds;
  final Value<Modo> mode;
  final Value<Estado> status;
  final Value<String> moves;
  final Value<int> hintsUsed;
  final Value<int> errors;
  final Value<bool> selfAssessed;
  final Value<int> rowid;
  const TrainingAttemptsCompanion({
    this.attemptId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.moves = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.errors = const Value.absent(),
    this.selfAssessed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrainingAttemptsCompanion.insert({
    required String attemptId,
    required String exerciseId,
    required DateTime startedAt,
    required DateTime finishedAt,
    required int seconds,
    required Modo mode,
    required Estado status,
    required String moves,
    required int hintsUsed,
    required int errors,
    required bool selfAssessed,
    this.rowid = const Value.absent(),
  }) : attemptId = Value(attemptId),
       exerciseId = Value(exerciseId),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       seconds = Value(seconds),
       mode = Value(mode),
       status = Value(status),
       moves = Value(moves),
       hintsUsed = Value(hintsUsed),
       errors = Value(errors),
       selfAssessed = Value(selfAssessed);
  static Insertable<Intento> custom({
    Expression<String>? attemptId,
    Expression<String>? exerciseId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? seconds,
    Expression<String>? mode,
    Expression<String>? status,
    Expression<String>? moves,
    Expression<int>? hintsUsed,
    Expression<int>? errors,
    Expression<bool>? selfAssessed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attemptId != null) 'attempt_id': attemptId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (seconds != null) 'seconds': seconds,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (moves != null) 'moves': moves,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (errors != null) 'errors': errors,
      if (selfAssessed != null) 'self_assessed': selfAssessed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrainingAttemptsCompanion copyWith({
    Value<String>? attemptId,
    Value<String>? exerciseId,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<int>? seconds,
    Value<Modo>? mode,
    Value<Estado>? status,
    Value<String>? moves,
    Value<int>? hintsUsed,
    Value<int>? errors,
    Value<bool>? selfAssessed,
    Value<int>? rowid,
  }) {
    return TrainingAttemptsCompanion(
      attemptId: attemptId ?? this.attemptId,
      exerciseId: exerciseId ?? this.exerciseId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      seconds: seconds ?? this.seconds,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      moves: moves ?? this.moves,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      errors: errors ?? this.errors,
      selfAssessed: selfAssessed ?? this.selfAssessed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attemptId.present) {
      map['attempt_id'] = Variable<String>(attemptId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $TrainingAttemptsTable.$convertermode.toSql(mode.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TrainingAttemptsTable.$converterstatus.toSql(status.value),
      );
    }
    if (moves.present) {
      map['moves'] = Variable<String>(moves.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (errors.present) {
      map['errors'] = Variable<int>(errors.value);
    }
    if (selfAssessed.present) {
      map['self_assessed'] = Variable<bool>(selfAssessed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrainingAttemptsCompanion(')
          ..write('attemptId: $attemptId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seconds: $seconds, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('moves: $moves, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('errors: $errors, ')
          ..write('selfAssessed: $selfAssessed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Nota> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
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
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_editions (edition_id)',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (exercise_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    noteId,
    content,
    createdAt,
    updatedAt,
    editionId,
    page,
    exerciseId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nota> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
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
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  Nota map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nota(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      ),
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      ),
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      ),
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Nota extends DataClass implements Insertable<Nota> {
  final String noteId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? editionId;
  final int? page;
  final String? exerciseId;
  const Nota({
    required this.noteId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.editionId,
    this.page,
    this.exerciseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || editionId != null) {
      map['edition_id'] = Variable<String>(editionId);
    }
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<String>(exerciseId);
    }
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      noteId: Value(noteId),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      editionId: editionId == null && nullToAbsent
          ? const Value.absent()
          : Value(editionId),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
    );
  }

  factory Nota.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nota(
      noteId: serializer.fromJson<String>(json['noteId']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      editionId: serializer.fromJson<String?>(json['editionId']),
      page: serializer.fromJson<int?>(json['page']),
      exerciseId: serializer.fromJson<String?>(json['exerciseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'editionId': serializer.toJson<String?>(editionId),
      'page': serializer.toJson<int?>(page),
      'exerciseId': serializer.toJson<String?>(exerciseId),
    };
  }

  Nota copyWith({
    String? noteId,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> editionId = const Value.absent(),
    Value<int?> page = const Value.absent(),
    Value<String?> exerciseId = const Value.absent(),
  }) => Nota(
    noteId: noteId ?? this.noteId,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    editionId: editionId.present ? editionId.value : this.editionId,
    page: page.present ? page.value : this.page,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
  );
  Nota copyWithCompanion(NotesCompanion data) {
    return Nota(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
      page: data.page.present ? data.page.value : this.page,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nota(')
          ..write('noteId: $noteId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editionId: $editionId, ')
          ..write('page: $page, ')
          ..write('exerciseId: $exerciseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noteId,
    content,
    createdAt,
    updatedAt,
    editionId,
    page,
    exerciseId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nota &&
          other.noteId == this.noteId &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.editionId == this.editionId &&
          other.page == this.page &&
          other.exerciseId == this.exerciseId);
}

class NotesCompanion extends UpdateCompanion<Nota> {
  final Value<String> noteId;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> editionId;
  final Value<int?> page;
  final Value<String?> exerciseId;
  final Value<int> rowid;
  const NotesCompanion({
    this.noteId = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.editionId = const Value.absent(),
    this.page = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String noteId,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.editionId = const Value.absent(),
    this.page = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       content = Value(content),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Nota> custom({
    Expression<String>? noteId,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? editionId,
    Expression<int>? page,
    Expression<String>? exerciseId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (editionId != null) 'edition_id': editionId,
      if (page != null) 'page': page,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? noteId,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? editionId,
    Value<int?>? page,
    Value<String?>? exerciseId,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      noteId: noteId ?? this.noteId,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      editionId: editionId ?? this.editionId,
      page: page ?? this.page,
      exerciseId: exerciseId ?? this.exerciseId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('noteId: $noteId, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('editionId: $editionId, ')
          ..write('page: $page, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressTable extends ReadingProgress
    with TableInfo<$ReadingProgressTable, AvanceLectura> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_editions (edition_id)',
    ),
  );
  static const VerificationMeta _lastPageMeta = const VerificationMeta(
    'lastPage',
  );
  @override
  late final GeneratedColumn<int> lastPage = GeneratedColumn<int>(
    'last_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _furthestPageMeta = const VerificationMeta(
    'furthestPage',
  );
  @override
  late final GeneratedColumn<int> furthestPage = GeneratedColumn<int>(
    'furthest_page',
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
  @override
  List<GeneratedColumn> get $columns => [
    editionId,
    lastPage,
    furthestPage,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<AvanceLectura> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_editionIdMeta);
    }
    if (data.containsKey('last_page')) {
      context.handle(
        _lastPageMeta,
        lastPage.isAcceptableOrUnknown(data['last_page']!, _lastPageMeta),
      );
    } else if (isInserting) {
      context.missing(_lastPageMeta);
    }
    if (data.containsKey('furthest_page')) {
      context.handle(
        _furthestPageMeta,
        furthestPage.isAcceptableOrUnknown(
          data['furthest_page']!,
          _furthestPageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_furthestPageMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {editionId};
  @override
  AvanceLectura map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvanceLectura(
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      )!,
      lastPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_page'],
      )!,
      furthestPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}furthest_page'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingProgressTable createAlias(String alias) {
    return $ReadingProgressTable(attachedDatabase, alias);
  }
}

class AvanceLectura extends DataClass implements Insertable<AvanceLectura> {
  final String editionId;
  final int lastPage;
  final int furthestPage;
  final DateTime updatedAt;
  const AvanceLectura({
    required this.editionId,
    required this.lastPage,
    required this.furthestPage,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['edition_id'] = Variable<String>(editionId);
    map['last_page'] = Variable<int>(lastPage);
    map['furthest_page'] = Variable<int>(furthestPage);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressCompanion(
      editionId: Value(editionId),
      lastPage: Value(lastPage),
      furthestPage: Value(furthestPage),
      updatedAt: Value(updatedAt),
    );
  }

  factory AvanceLectura.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvanceLectura(
      editionId: serializer.fromJson<String>(json['editionId']),
      lastPage: serializer.fromJson<int>(json['lastPage']),
      furthestPage: serializer.fromJson<int>(json['furthestPage']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'editionId': serializer.toJson<String>(editionId),
      'lastPage': serializer.toJson<int>(lastPage),
      'furthestPage': serializer.toJson<int>(furthestPage),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AvanceLectura copyWith({
    String? editionId,
    int? lastPage,
    int? furthestPage,
    DateTime? updatedAt,
  }) => AvanceLectura(
    editionId: editionId ?? this.editionId,
    lastPage: lastPage ?? this.lastPage,
    furthestPage: furthestPage ?? this.furthestPage,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AvanceLectura copyWithCompanion(ReadingProgressCompanion data) {
    return AvanceLectura(
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
      lastPage: data.lastPage.present ? data.lastPage.value : this.lastPage,
      furthestPage: data.furthestPage.present
          ? data.furthestPage.value
          : this.furthestPage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvanceLectura(')
          ..write('editionId: $editionId, ')
          ..write('lastPage: $lastPage, ')
          ..write('furthestPage: $furthestPage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(editionId, lastPage, furthestPage, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvanceLectura &&
          other.editionId == this.editionId &&
          other.lastPage == this.lastPage &&
          other.furthestPage == this.furthestPage &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressCompanion extends UpdateCompanion<AvanceLectura> {
  final Value<String> editionId;
  final Value<int> lastPage;
  final Value<int> furthestPage;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReadingProgressCompanion({
    this.editionId = const Value.absent(),
    this.lastPage = const Value.absent(),
    this.furthestPage = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingProgressCompanion.insert({
    required String editionId,
    required int lastPage,
    required int furthestPage,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : editionId = Value(editionId),
       lastPage = Value(lastPage),
       furthestPage = Value(furthestPage),
       updatedAt = Value(updatedAt);
  static Insertable<AvanceLectura> custom({
    Expression<String>? editionId,
    Expression<int>? lastPage,
    Expression<int>? furthestPage,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (editionId != null) 'edition_id': editionId,
      if (lastPage != null) 'last_page': lastPage,
      if (furthestPage != null) 'furthest_page': furthestPage,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingProgressCompanion copyWith({
    Value<String>? editionId,
    Value<int>? lastPage,
    Value<int>? furthestPage,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingProgressCompanion(
      editionId: editionId ?? this.editionId,
      lastPage: lastPage ?? this.lastPage,
      furthestPage: furthestPage ?? this.furthestPage,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    if (lastPage.present) {
      map['last_page'] = Variable<int>(lastPage.value);
    }
    if (furthestPage.present) {
      map['furthest_page'] = Variable<int>(furthestPage.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressCompanion(')
          ..write('editionId: $editionId, ')
          ..write('lastPage: $lastPage, ')
          ..write('furthestPage: $furthestPage, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Marcador> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _editionIdMeta = const VerificationMeta(
    'editionId',
  );
  @override
  late final GeneratedColumn<String> editionId = GeneratedColumn<String>(
    'edition_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_editions (edition_id)',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [editionId, page, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Marcador> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('edition_id')) {
      context.handle(
        _editionIdMeta,
        editionId.isAcceptableOrUnknown(data['edition_id']!, _editionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_editionIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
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
  Set<GeneratedColumn> get $primaryKey => {editionId, page};
  @override
  Marcador map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Marcador(
      editionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Marcador extends DataClass implements Insertable<Marcador> {
  final String editionId;
  final int page;
  final DateTime createdAt;
  const Marcador({
    required this.editionId,
    required this.page,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['edition_id'] = Variable<String>(editionId);
    map['page'] = Variable<int>(page);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      editionId: Value(editionId),
      page: Value(page),
      createdAt: Value(createdAt),
    );
  }

  factory Marcador.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Marcador(
      editionId: serializer.fromJson<String>(json['editionId']),
      page: serializer.fromJson<int>(json['page']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'editionId': serializer.toJson<String>(editionId),
      'page': serializer.toJson<int>(page),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Marcador copyWith({String? editionId, int? page, DateTime? createdAt}) =>
      Marcador(
        editionId: editionId ?? this.editionId,
        page: page ?? this.page,
        createdAt: createdAt ?? this.createdAt,
      );
  Marcador copyWithCompanion(BookmarksCompanion data) {
    return Marcador(
      editionId: data.editionId.present ? data.editionId.value : this.editionId,
      page: data.page.present ? data.page.value : this.page,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Marcador(')
          ..write('editionId: $editionId, ')
          ..write('page: $page, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(editionId, page, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Marcador &&
          other.editionId == this.editionId &&
          other.page == this.page &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Marcador> {
  final Value<String> editionId;
  final Value<int> page;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookmarksCompanion({
    this.editionId = const Value.absent(),
    this.page = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksCompanion.insert({
    required String editionId,
    required int page,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : editionId = Value(editionId),
       page = Value(page),
       createdAt = Value(createdAt);
  static Insertable<Marcador> custom({
    Expression<String>? editionId,
    Expression<int>? page,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (editionId != null) 'edition_id': editionId,
      if (page != null) 'page': page,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksCompanion copyWith({
    Value<String>? editionId,
    Value<int>? page,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BookmarksCompanion(
      editionId: editionId ?? this.editionId,
      page: page ?? this.page,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (editionId.present) {
      map['edition_id'] = Variable<String>(editionId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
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
    return (StringBuffer('BookmarksCompanion(')
          ..write('editionId: $editionId, ')
          ..write('page: $page, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedAnalysesTable extends SavedAnalyses
    with TableInfo<$SavedAnalysesTable, AnalisisGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedAnalysesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _analysisIdMeta = const VerificationMeta(
    'analysisId',
  );
  @override
  late final GeneratedColumn<String> analysisId = GeneratedColumn<String>(
    'analysis_id',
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
  static const VerificationMeta _startFenMeta = const VerificationMeta(
    'startFen',
  );
  @override
  late final GeneratedColumn<String> startFen = GeneratedColumn<String>(
    'start_fen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<String> moves = GeneratedColumn<String>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plyMeta = const VerificationMeta('ply');
  @override
  late final GeneratedColumn<int> ply = GeneratedColumn<int>(
    'ply',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreCpMeta = const VerificationMeta(
    'scoreCp',
  );
  @override
  late final GeneratedColumn<int> scoreCp = GeneratedColumn<int>(
    'score_cp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMateMeta = const VerificationMeta(
    'scoreMate',
  );
  @override
  late final GeneratedColumn<int> scoreMate = GeneratedColumn<int>(
    'score_mate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _depthMeta = const VerificationMeta('depth');
  @override
  late final GeneratedColumn<int> depth = GeneratedColumn<int>(
    'depth',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    analysisId,
    title,
    createdAt,
    startFen,
    moves,
    ply,
    engine,
    scoreCp,
    scoreMate,
    depth,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_analyses';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalisisGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('analysis_id')) {
      context.handle(
        _analysisIdMeta,
        analysisId.isAcceptableOrUnknown(data['analysis_id']!, _analysisIdMeta),
      );
    } else if (isInserting) {
      context.missing(_analysisIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('start_fen')) {
      context.handle(
        _startFenMeta,
        startFen.isAcceptableOrUnknown(data['start_fen']!, _startFenMeta),
      );
    } else if (isInserting) {
      context.missing(_startFenMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('ply')) {
      context.handle(
        _plyMeta,
        ply.isAcceptableOrUnknown(data['ply']!, _plyMeta),
      );
    } else if (isInserting) {
      context.missing(_plyMeta);
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    }
    if (data.containsKey('score_cp')) {
      context.handle(
        _scoreCpMeta,
        scoreCp.isAcceptableOrUnknown(data['score_cp']!, _scoreCpMeta),
      );
    }
    if (data.containsKey('score_mate')) {
      context.handle(
        _scoreMateMeta,
        scoreMate.isAcceptableOrUnknown(data['score_mate']!, _scoreMateMeta),
      );
    }
    if (data.containsKey('depth')) {
      context.handle(
        _depthMeta,
        depth.isAcceptableOrUnknown(data['depth']!, _depthMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {analysisId};
  @override
  AnalisisGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalisisGuardado(
      analysisId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}analysis_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      startFen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_fen'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moves'],
      )!,
      ply: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ply'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      ),
      scoreCp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_cp'],
      ),
      scoreMate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_mate'],
      ),
      depth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}depth'],
      ),
    );
  }

  @override
  $SavedAnalysesTable createAlias(String alias) {
    return $SavedAnalysesTable(attachedDatabase, alias);
  }
}

class AnalisisGuardado extends DataClass
    implements Insertable<AnalisisGuardado> {
  final String analysisId;
  final String title;
  final DateTime createdAt;
  final String startFen;

  /// Jugadas en UCI, separadas por espacios.
  final String moves;

  /// Jugadas ya hechas en la posición que se estaba mirando.
  final int ply;
  final String? engine;
  final int? scoreCp;
  final int? scoreMate;
  final int? depth;
  const AnalisisGuardado({
    required this.analysisId,
    required this.title,
    required this.createdAt,
    required this.startFen,
    required this.moves,
    required this.ply,
    this.engine,
    this.scoreCp,
    this.scoreMate,
    this.depth,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['analysis_id'] = Variable<String>(analysisId);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['start_fen'] = Variable<String>(startFen);
    map['moves'] = Variable<String>(moves);
    map['ply'] = Variable<int>(ply);
    if (!nullToAbsent || engine != null) {
      map['engine'] = Variable<String>(engine);
    }
    if (!nullToAbsent || scoreCp != null) {
      map['score_cp'] = Variable<int>(scoreCp);
    }
    if (!nullToAbsent || scoreMate != null) {
      map['score_mate'] = Variable<int>(scoreMate);
    }
    if (!nullToAbsent || depth != null) {
      map['depth'] = Variable<int>(depth);
    }
    return map;
  }

  SavedAnalysesCompanion toCompanion(bool nullToAbsent) {
    return SavedAnalysesCompanion(
      analysisId: Value(analysisId),
      title: Value(title),
      createdAt: Value(createdAt),
      startFen: Value(startFen),
      moves: Value(moves),
      ply: Value(ply),
      engine: engine == null && nullToAbsent
          ? const Value.absent()
          : Value(engine),
      scoreCp: scoreCp == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreCp),
      scoreMate: scoreMate == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreMate),
      depth: depth == null && nullToAbsent
          ? const Value.absent()
          : Value(depth),
    );
  }

  factory AnalisisGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalisisGuardado(
      analysisId: serializer.fromJson<String>(json['analysisId']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      startFen: serializer.fromJson<String>(json['startFen']),
      moves: serializer.fromJson<String>(json['moves']),
      ply: serializer.fromJson<int>(json['ply']),
      engine: serializer.fromJson<String?>(json['engine']),
      scoreCp: serializer.fromJson<int?>(json['scoreCp']),
      scoreMate: serializer.fromJson<int?>(json['scoreMate']),
      depth: serializer.fromJson<int?>(json['depth']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'analysisId': serializer.toJson<String>(analysisId),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'startFen': serializer.toJson<String>(startFen),
      'moves': serializer.toJson<String>(moves),
      'ply': serializer.toJson<int>(ply),
      'engine': serializer.toJson<String?>(engine),
      'scoreCp': serializer.toJson<int?>(scoreCp),
      'scoreMate': serializer.toJson<int?>(scoreMate),
      'depth': serializer.toJson<int?>(depth),
    };
  }

  AnalisisGuardado copyWith({
    String? analysisId,
    String? title,
    DateTime? createdAt,
    String? startFen,
    String? moves,
    int? ply,
    Value<String?> engine = const Value.absent(),
    Value<int?> scoreCp = const Value.absent(),
    Value<int?> scoreMate = const Value.absent(),
    Value<int?> depth = const Value.absent(),
  }) => AnalisisGuardado(
    analysisId: analysisId ?? this.analysisId,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    startFen: startFen ?? this.startFen,
    moves: moves ?? this.moves,
    ply: ply ?? this.ply,
    engine: engine.present ? engine.value : this.engine,
    scoreCp: scoreCp.present ? scoreCp.value : this.scoreCp,
    scoreMate: scoreMate.present ? scoreMate.value : this.scoreMate,
    depth: depth.present ? depth.value : this.depth,
  );
  AnalisisGuardado copyWithCompanion(SavedAnalysesCompanion data) {
    return AnalisisGuardado(
      analysisId: data.analysisId.present
          ? data.analysisId.value
          : this.analysisId,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      startFen: data.startFen.present ? data.startFen.value : this.startFen,
      moves: data.moves.present ? data.moves.value : this.moves,
      ply: data.ply.present ? data.ply.value : this.ply,
      engine: data.engine.present ? data.engine.value : this.engine,
      scoreCp: data.scoreCp.present ? data.scoreCp.value : this.scoreCp,
      scoreMate: data.scoreMate.present ? data.scoreMate.value : this.scoreMate,
      depth: data.depth.present ? data.depth.value : this.depth,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalisisGuardado(')
          ..write('analysisId: $analysisId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('startFen: $startFen, ')
          ..write('moves: $moves, ')
          ..write('ply: $ply, ')
          ..write('engine: $engine, ')
          ..write('scoreCp: $scoreCp, ')
          ..write('scoreMate: $scoreMate, ')
          ..write('depth: $depth')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    analysisId,
    title,
    createdAt,
    startFen,
    moves,
    ply,
    engine,
    scoreCp,
    scoreMate,
    depth,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalisisGuardado &&
          other.analysisId == this.analysisId &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.startFen == this.startFen &&
          other.moves == this.moves &&
          other.ply == this.ply &&
          other.engine == this.engine &&
          other.scoreCp == this.scoreCp &&
          other.scoreMate == this.scoreMate &&
          other.depth == this.depth);
}

class SavedAnalysesCompanion extends UpdateCompanion<AnalisisGuardado> {
  final Value<String> analysisId;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<String> startFen;
  final Value<String> moves;
  final Value<int> ply;
  final Value<String?> engine;
  final Value<int?> scoreCp;
  final Value<int?> scoreMate;
  final Value<int?> depth;
  final Value<int> rowid;
  const SavedAnalysesCompanion({
    this.analysisId = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.startFen = const Value.absent(),
    this.moves = const Value.absent(),
    this.ply = const Value.absent(),
    this.engine = const Value.absent(),
    this.scoreCp = const Value.absent(),
    this.scoreMate = const Value.absent(),
    this.depth = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedAnalysesCompanion.insert({
    required String analysisId,
    required String title,
    required DateTime createdAt,
    required String startFen,
    required String moves,
    required int ply,
    this.engine = const Value.absent(),
    this.scoreCp = const Value.absent(),
    this.scoreMate = const Value.absent(),
    this.depth = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : analysisId = Value(analysisId),
       title = Value(title),
       createdAt = Value(createdAt),
       startFen = Value(startFen),
       moves = Value(moves),
       ply = Value(ply);
  static Insertable<AnalisisGuardado> custom({
    Expression<String>? analysisId,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<String>? startFen,
    Expression<String>? moves,
    Expression<int>? ply,
    Expression<String>? engine,
    Expression<int>? scoreCp,
    Expression<int>? scoreMate,
    Expression<int>? depth,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (analysisId != null) 'analysis_id': analysisId,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (startFen != null) 'start_fen': startFen,
      if (moves != null) 'moves': moves,
      if (ply != null) 'ply': ply,
      if (engine != null) 'engine': engine,
      if (scoreCp != null) 'score_cp': scoreCp,
      if (scoreMate != null) 'score_mate': scoreMate,
      if (depth != null) 'depth': depth,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedAnalysesCompanion copyWith({
    Value<String>? analysisId,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<String>? startFen,
    Value<String>? moves,
    Value<int>? ply,
    Value<String?>? engine,
    Value<int?>? scoreCp,
    Value<int?>? scoreMate,
    Value<int?>? depth,
    Value<int>? rowid,
  }) {
    return SavedAnalysesCompanion(
      analysisId: analysisId ?? this.analysisId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      startFen: startFen ?? this.startFen,
      moves: moves ?? this.moves,
      ply: ply ?? this.ply,
      engine: engine ?? this.engine,
      scoreCp: scoreCp ?? this.scoreCp,
      scoreMate: scoreMate ?? this.scoreMate,
      depth: depth ?? this.depth,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (analysisId.present) {
      map['analysis_id'] = Variable<String>(analysisId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (startFen.present) {
      map['start_fen'] = Variable<String>(startFen.value);
    }
    if (moves.present) {
      map['moves'] = Variable<String>(moves.value);
    }
    if (ply.present) {
      map['ply'] = Variable<int>(ply.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (scoreCp.present) {
      map['score_cp'] = Variable<int>(scoreCp.value);
    }
    if (scoreMate.present) {
      map['score_mate'] = Variable<int>(scoreMate.value);
    }
    if (depth.present) {
      map['depth'] = Variable<int>(depth.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedAnalysesCompanion(')
          ..write('analysisId: $analysisId, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('startFen: $startFen, ')
          ..write('moves: $moves, ')
          ..write('ply: $ply, ')
          ..write('engine: $engine, ')
          ..write('scoreCp: $scoreCp, ')
          ..write('scoreMate: $scoreMate, ')
          ..write('depth: $depth, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preferencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preferencia> instance, {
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
  Preferencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preferencia(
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
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preferencia extends DataClass implements Insertable<Preferencia> {
  final String key;
  final String value;
  const Preferencia({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory Preferencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preferencia(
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

  Preferencia copyWith({String? key, String? value}) =>
      Preferencia(key: key ?? this.key, value: value ?? this.value);
  Preferencia copyWithCompanion(PreferencesCompanion data) {
    return Preferencia(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preferencia(')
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
      (other is Preferencia &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preferencia> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Preferencia> custom({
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

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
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
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StepProgressTable extends StepProgress
    with TableInfo<$StepProgressTable, Paso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<String> stepId = GeneratedColumn<String>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [stepId, completedAt, stars];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<Paso> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stepId};
  @override
  Paso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paso(
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
    );
  }

  @override
  $StepProgressTable createAlias(String alias) {
    return $StepProgressTable(attachedDatabase, alias);
  }
}

class Paso extends DataClass implements Insertable<Paso> {
  final String stepId;
  final DateTime completedAt;

  /// De 1 a 3 según los errores del reto final.
  final int stars;
  const Paso({
    required this.stepId,
    required this.completedAt,
    required this.stars,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['step_id'] = Variable<String>(stepId);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['stars'] = Variable<int>(stars);
    return map;
  }

  StepProgressCompanion toCompanion(bool nullToAbsent) {
    return StepProgressCompanion(
      stepId: Value(stepId),
      completedAt: Value(completedAt),
      stars: Value(stars),
    );
  }

  factory Paso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paso(
      stepId: serializer.fromJson<String>(json['stepId']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      stars: serializer.fromJson<int>(json['stars']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stepId': serializer.toJson<String>(stepId),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'stars': serializer.toJson<int>(stars),
    };
  }

  Paso copyWith({String? stepId, DateTime? completedAt, int? stars}) => Paso(
    stepId: stepId ?? this.stepId,
    completedAt: completedAt ?? this.completedAt,
    stars: stars ?? this.stars,
  );
  Paso copyWithCompanion(StepProgressCompanion data) {
    return Paso(
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      stars: data.stars.present ? data.stars.value : this.stars,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paso(')
          ..write('stepId: $stepId, ')
          ..write('completedAt: $completedAt, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stepId, completedAt, stars);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paso &&
          other.stepId == this.stepId &&
          other.completedAt == this.completedAt &&
          other.stars == this.stars);
}

class StepProgressCompanion extends UpdateCompanion<Paso> {
  final Value<String> stepId;
  final Value<DateTime> completedAt;
  final Value<int> stars;
  final Value<int> rowid;
  const StepProgressCompanion({
    this.stepId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.stars = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StepProgressCompanion.insert({
    required String stepId,
    required DateTime completedAt,
    required int stars,
    this.rowid = const Value.absent(),
  }) : stepId = Value(stepId),
       completedAt = Value(completedAt),
       stars = Value(stars);
  static Insertable<Paso> custom({
    Expression<String>? stepId,
    Expression<DateTime>? completedAt,
    Expression<int>? stars,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stepId != null) 'step_id': stepId,
      if (completedAt != null) 'completed_at': completedAt,
      if (stars != null) 'stars': stars,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StepProgressCompanion copyWith({
    Value<String>? stepId,
    Value<DateTime>? completedAt,
    Value<int>? stars,
    Value<int>? rowid,
  }) {
    return StepProgressCompanion(
      stepId: stepId ?? this.stepId,
      completedAt: completedAt ?? this.completedAt,
      stars: stars ?? this.stars,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stepId.present) {
      map['step_id'] = Variable<String>(stepId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepProgressCompanion(')
          ..write('stepId: $stepId, ')
          ..write('completedAt: $completedAt, ')
          ..write('stars: $stars, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeLogsTable extends PracticeLogs
    with TableInfo<$PracticeLogsTable, Practica> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _practiceIdMeta = const VerificationMeta(
    'practiceId',
  );
  @override
  late final GeneratedColumn<String> practiceId = GeneratedColumn<String>(
    'practice_id',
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
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    practiceId,
    kind,
    startedAt,
    finishedAt,
    seconds,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Practica> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('practice_id')) {
      context.handle(
        _practiceIdMeta,
        practiceId.isAcceptableOrUnknown(data['practice_id']!, _practiceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_practiceIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {practiceId};
  @override
  Practica map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Practica(
      practiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}practice_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  $PracticeLogsTable createAlias(String alias) {
    return $PracticeLogsTable(attachedDatabase, alias);
  }
}

class Practica extends DataClass implements Insertable<Practica> {
  final String practiceId;
  final String kind;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int seconds;
  final String detail;
  const Practica({
    required this.practiceId,
    required this.kind,
    required this.startedAt,
    required this.finishedAt,
    required this.seconds,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['practice_id'] = Variable<String>(practiceId);
    map['kind'] = Variable<String>(kind);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    map['seconds'] = Variable<int>(seconds);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  PracticeLogsCompanion toCompanion(bool nullToAbsent) {
    return PracticeLogsCompanion(
      practiceId: Value(practiceId),
      kind: Value(kind),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      seconds: Value(seconds),
      detail: Value(detail),
    );
  }

  factory Practica.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Practica(
      practiceId: serializer.fromJson<String>(json['practiceId']),
      kind: serializer.fromJson<String>(json['kind']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
      seconds: serializer.fromJson<int>(json['seconds']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'practiceId': serializer.toJson<String>(practiceId),
      'kind': serializer.toJson<String>(kind),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
      'seconds': serializer.toJson<int>(seconds),
      'detail': serializer.toJson<String>(detail),
    };
  }

  Practica copyWith({
    String? practiceId,
    String? kind,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? seconds,
    String? detail,
  }) => Practica(
    practiceId: practiceId ?? this.practiceId,
    kind: kind ?? this.kind,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    seconds: seconds ?? this.seconds,
    detail: detail ?? this.detail,
  );
  Practica copyWithCompanion(PracticeLogsCompanion data) {
    return Practica(
      practiceId: data.practiceId.present
          ? data.practiceId.value
          : this.practiceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Practica(')
          ..write('practiceId: $practiceId, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seconds: $seconds, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(practiceId, kind, startedAt, finishedAt, seconds, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Practica &&
          other.practiceId == this.practiceId &&
          other.kind == this.kind &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.seconds == this.seconds &&
          other.detail == this.detail);
}

class PracticeLogsCompanion extends UpdateCompanion<Practica> {
  final Value<String> practiceId;
  final Value<String> kind;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<int> seconds;
  final Value<String> detail;
  final Value<int> rowid;
  const PracticeLogsCompanion({
    this.practiceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeLogsCompanion.insert({
    required String practiceId,
    required String kind,
    required DateTime startedAt,
    required DateTime finishedAt,
    required int seconds,
    required String detail,
    this.rowid = const Value.absent(),
  }) : practiceId = Value(practiceId),
       kind = Value(kind),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       seconds = Value(seconds),
       detail = Value(detail);
  static Insertable<Practica> custom({
    Expression<String>? practiceId,
    Expression<String>? kind,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? seconds,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (practiceId != null) 'practice_id': practiceId,
      if (kind != null) 'kind': kind,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (seconds != null) 'seconds': seconds,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeLogsCompanion copyWith({
    Value<String>? practiceId,
    Value<String>? kind,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<int>? seconds,
    Value<String>? detail,
    Value<int>? rowid,
  }) {
    return PracticeLogsCompanion(
      practiceId: practiceId ?? this.practiceId,
      kind: kind ?? this.kind,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      seconds: seconds ?? this.seconds,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (practiceId.present) {
      map['practice_id'] = Variable<String>(practiceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeLogsCompanion(')
          ..write('practiceId: $practiceId, ')
          ..write('kind: $kind, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('seconds: $seconds, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GamesTable extends Games with TableInfo<$GamesTable, PartidaGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<String> gameId = GeneratedColumn<String>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whiteMeta = const VerificationMeta('white');
  @override
  late final GeneratedColumn<String> white = GeneratedColumn<String>(
    'white',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blackMeta = const VerificationMeta('black');
  @override
  late final GeneratedColumn<String> black = GeneratedColumn<String>(
    'black',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startFenMeta = const VerificationMeta(
    'startFen',
  );
  @override
  late final GeneratedColumn<String> startFen = GeneratedColumn<String>(
    'start_fen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movesMeta = const VerificationMeta('moves');
  @override
  late final GeneratedColumn<String> moves = GeneratedColumn<String>(
    'moves',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    gameId,
    source,
    white,
    black,
    result,
    playedAt,
    startFen,
    moves,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'games';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartidaGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('white')) {
      context.handle(
        _whiteMeta,
        white.isAcceptableOrUnknown(data['white']!, _whiteMeta),
      );
    } else if (isInserting) {
      context.missing(_whiteMeta);
    }
    if (data.containsKey('black')) {
      context.handle(
        _blackMeta,
        black.isAcceptableOrUnknown(data['black']!, _blackMeta),
      );
    } else if (isInserting) {
      context.missing(_blackMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_playedAtMeta);
    }
    if (data.containsKey('start_fen')) {
      context.handle(
        _startFenMeta,
        startFen.isAcceptableOrUnknown(data['start_fen']!, _startFenMeta),
      );
    } else if (isInserting) {
      context.missing(_startFenMeta);
    }
    if (data.containsKey('moves')) {
      context.handle(
        _movesMeta,
        moves.isAcceptableOrUnknown(data['moves']!, _movesMeta),
      );
    } else if (isInserting) {
      context.missing(_movesMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {gameId};
  @override
  PartidaGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartidaGuardada(
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      white: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}white'],
      )!,
      black: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}black'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      )!,
      startFen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_fen'],
      )!,
      moves: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moves'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  $GamesTable createAlias(String alias) {
    return $GamesTable(attachedDatabase, alias);
  }
}

class PartidaGuardada extends DataClass implements Insertable<PartidaGuardada> {
  final String gameId;

  /// «nieve» o «chesscom».
  final String source;
  final String white;
  final String black;
  final String result;
  final DateTime playedAt;
  final String startFen;
  final String moves;

  /// Datos propios del origen, en JSON.
  final String detail;
  const PartidaGuardada({
    required this.gameId,
    required this.source,
    required this.white,
    required this.black,
    required this.result,
    required this.playedAt,
    required this.startFen,
    required this.moves,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['game_id'] = Variable<String>(gameId);
    map['source'] = Variable<String>(source);
    map['white'] = Variable<String>(white);
    map['black'] = Variable<String>(black);
    map['result'] = Variable<String>(result);
    map['played_at'] = Variable<DateTime>(playedAt);
    map['start_fen'] = Variable<String>(startFen);
    map['moves'] = Variable<String>(moves);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  GamesCompanion toCompanion(bool nullToAbsent) {
    return GamesCompanion(
      gameId: Value(gameId),
      source: Value(source),
      white: Value(white),
      black: Value(black),
      result: Value(result),
      playedAt: Value(playedAt),
      startFen: Value(startFen),
      moves: Value(moves),
      detail: Value(detail),
    );
  }

  factory PartidaGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartidaGuardada(
      gameId: serializer.fromJson<String>(json['gameId']),
      source: serializer.fromJson<String>(json['source']),
      white: serializer.fromJson<String>(json['white']),
      black: serializer.fromJson<String>(json['black']),
      result: serializer.fromJson<String>(json['result']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
      startFen: serializer.fromJson<String>(json['startFen']),
      moves: serializer.fromJson<String>(json['moves']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'gameId': serializer.toJson<String>(gameId),
      'source': serializer.toJson<String>(source),
      'white': serializer.toJson<String>(white),
      'black': serializer.toJson<String>(black),
      'result': serializer.toJson<String>(result),
      'playedAt': serializer.toJson<DateTime>(playedAt),
      'startFen': serializer.toJson<String>(startFen),
      'moves': serializer.toJson<String>(moves),
      'detail': serializer.toJson<String>(detail),
    };
  }

  PartidaGuardada copyWith({
    String? gameId,
    String? source,
    String? white,
    String? black,
    String? result,
    DateTime? playedAt,
    String? startFen,
    String? moves,
    String? detail,
  }) => PartidaGuardada(
    gameId: gameId ?? this.gameId,
    source: source ?? this.source,
    white: white ?? this.white,
    black: black ?? this.black,
    result: result ?? this.result,
    playedAt: playedAt ?? this.playedAt,
    startFen: startFen ?? this.startFen,
    moves: moves ?? this.moves,
    detail: detail ?? this.detail,
  );
  PartidaGuardada copyWithCompanion(GamesCompanion data) {
    return PartidaGuardada(
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      source: data.source.present ? data.source.value : this.source,
      white: data.white.present ? data.white.value : this.white,
      black: data.black.present ? data.black.value : this.black,
      result: data.result.present ? data.result.value : this.result,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
      startFen: data.startFen.present ? data.startFen.value : this.startFen,
      moves: data.moves.present ? data.moves.value : this.moves,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartidaGuardada(')
          ..write('gameId: $gameId, ')
          ..write('source: $source, ')
          ..write('white: $white, ')
          ..write('black: $black, ')
          ..write('result: $result, ')
          ..write('playedAt: $playedAt, ')
          ..write('startFen: $startFen, ')
          ..write('moves: $moves, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    gameId,
    source,
    white,
    black,
    result,
    playedAt,
    startFen,
    moves,
    detail,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartidaGuardada &&
          other.gameId == this.gameId &&
          other.source == this.source &&
          other.white == this.white &&
          other.black == this.black &&
          other.result == this.result &&
          other.playedAt == this.playedAt &&
          other.startFen == this.startFen &&
          other.moves == this.moves &&
          other.detail == this.detail);
}

class GamesCompanion extends UpdateCompanion<PartidaGuardada> {
  final Value<String> gameId;
  final Value<String> source;
  final Value<String> white;
  final Value<String> black;
  final Value<String> result;
  final Value<DateTime> playedAt;
  final Value<String> startFen;
  final Value<String> moves;
  final Value<String> detail;
  final Value<int> rowid;
  const GamesCompanion({
    this.gameId = const Value.absent(),
    this.source = const Value.absent(),
    this.white = const Value.absent(),
    this.black = const Value.absent(),
    this.result = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.startFen = const Value.absent(),
    this.moves = const Value.absent(),
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GamesCompanion.insert({
    required String gameId,
    required String source,
    required String white,
    required String black,
    required String result,
    required DateTime playedAt,
    required String startFen,
    required String moves,
    this.detail = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : gameId = Value(gameId),
       source = Value(source),
       white = Value(white),
       black = Value(black),
       result = Value(result),
       playedAt = Value(playedAt),
       startFen = Value(startFen),
       moves = Value(moves);
  static Insertable<PartidaGuardada> custom({
    Expression<String>? gameId,
    Expression<String>? source,
    Expression<String>? white,
    Expression<String>? black,
    Expression<String>? result,
    Expression<DateTime>? playedAt,
    Expression<String>? startFen,
    Expression<String>? moves,
    Expression<String>? detail,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (gameId != null) 'game_id': gameId,
      if (source != null) 'source': source,
      if (white != null) 'white': white,
      if (black != null) 'black': black,
      if (result != null) 'result': result,
      if (playedAt != null) 'played_at': playedAt,
      if (startFen != null) 'start_fen': startFen,
      if (moves != null) 'moves': moves,
      if (detail != null) 'detail': detail,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GamesCompanion copyWith({
    Value<String>? gameId,
    Value<String>? source,
    Value<String>? white,
    Value<String>? black,
    Value<String>? result,
    Value<DateTime>? playedAt,
    Value<String>? startFen,
    Value<String>? moves,
    Value<String>? detail,
    Value<int>? rowid,
  }) {
    return GamesCompanion(
      gameId: gameId ?? this.gameId,
      source: source ?? this.source,
      white: white ?? this.white,
      black: black ?? this.black,
      result: result ?? this.result,
      playedAt: playedAt ?? this.playedAt,
      startFen: startFen ?? this.startFen,
      moves: moves ?? this.moves,
      detail: detail ?? this.detail,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (gameId.present) {
      map['game_id'] = Variable<String>(gameId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (white.present) {
      map['white'] = Variable<String>(white.value);
    }
    if (black.present) {
      map['black'] = Variable<String>(black.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    if (startFen.present) {
      map['start_fen'] = Variable<String>(startFen.value);
    }
    if (moves.present) {
      map['moves'] = Variable<String>(moves.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GamesCompanion(')
          ..write('gameId: $gameId, ')
          ..write('source: $source, ')
          ..write('white: $white, ')
          ..write('black: $black, ')
          ..write('result: $result, ')
          ..write('playedAt: $playedAt, ')
          ..write('startFen: $startFen, ')
          ..write('moves: $moves, ')
          ..write('detail: $detail, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Base extends GeneratedDatabase {
  _$Base(QueryExecutor e) : super(e);
  $BaseManager get managers => $BaseManager(this);
  late final $BookEditionsTable bookEditions = $BookEditionsTable(this);
  late final $BookLocationsTable bookLocations = $BookLocationsTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $TrainingAttemptsTable trainingAttempts = $TrainingAttemptsTable(
    this,
  );
  late final $NotesTable notes = $NotesTable(this);
  late final $ReadingProgressTable readingProgress = $ReadingProgressTable(
    this,
  );
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $SavedAnalysesTable savedAnalyses = $SavedAnalysesTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $StepProgressTable stepProgress = $StepProgressTable(this);
  late final $PracticeLogsTable practiceLogs = $PracticeLogsTable(this);
  late final $GamesTable games = $GamesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookEditions,
    bookLocations,
    exercises,
    trainingAttempts,
    notes,
    readingProgress,
    bookmarks,
    savedAnalyses,
    preferences,
    stepProgress,
    practiceLogs,
    games,
  ];
}

typedef $$BookEditionsTableCreateCompanionBuilder =
    BookEditionsCompanion Function({
      required String editionId,
      required String title,
      required String language,
      required String format,
      required String publicationVersion,
      required String fileUri,
      required String checksum,
      required int pages,
      Value<int> rowid,
    });
typedef $$BookEditionsTableUpdateCompanionBuilder =
    BookEditionsCompanion Function({
      Value<String> editionId,
      Value<String> title,
      Value<String> language,
      Value<String> format,
      Value<String> publicationVersion,
      Value<String> fileUri,
      Value<String> checksum,
      Value<int> pages,
      Value<int> rowid,
    });

final class $$BookEditionsTableReferences
    extends BaseReferences<_$Base, $BookEditionsTable, Edicion> {
  $$BookEditionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookLocationsTable, List<Ubicacion>>
  _bookLocationsRefsTable(_$Base db) => MultiTypedResultKey.fromTable(
    db.bookLocations,
    aliasName: 'book_editions__edition_id__book_locations__edition_id',
  );

  $$BookLocationsTableProcessedTableManager get bookLocationsRefs {
    final manager = $$BookLocationsTableTableManager($_db, $_db.bookLocations)
        .filter(
          (f) => f.editionId.editionId.sqlEquals(
            $_itemColumn<String>('edition_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_bookLocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Nota>> _notesRefsTable(
    _$Base db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'book_editions__edition_id__notes__edition_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager($_db, $_db.notes).filter(
      (f) =>
          f.editionId.editionId.sqlEquals($_itemColumn<String>('edition_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingProgressTable, List<AvanceLectura>>
  _readingProgressRefsTable(_$Base db) => MultiTypedResultKey.fromTable(
    db.readingProgress,
    aliasName: 'book_editions__edition_id__reading_progress__edition_id',
  );

  $$ReadingProgressTableProcessedTableManager get readingProgressRefs {
    final manager =
        $$ReadingProgressTableTableManager($_db, $_db.readingProgress).filter(
          (f) => f.editionId.editionId.sqlEquals(
            $_itemColumn<String>('edition_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _readingProgressRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookmarksTable, List<Marcador>>
  _bookmarksRefsTable(_$Base db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'book_editions__edition_id__bookmarks__edition_id',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager($_db, $_db.bookmarks).filter(
      (f) =>
          f.editionId.editionId.sqlEquals($_itemColumn<String>('edition_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BookEditionsTableFilterComposer
    extends Composer<_$Base, $BookEditionsTable> {
  $$BookEditionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get editionId => $composableBuilder(
    column: $table.editionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicationVersion => $composableBuilder(
    column: $table.publicationVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileUri => $composableBuilder(
    column: $table.fileUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookLocationsRefs(
    Expression<bool> Function($$BookLocationsTableFilterComposer f) f,
  ) {
    final $$BookLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookLocations,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLocationsTableFilterComposer(
            $db: $db,
            $table: $db.bookLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingProgressRefs(
    Expression<bool> Function($$ReadingProgressTableFilterComposer f) f,
  ) {
    final $$ReadingProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableFilterComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookEditionsTableOrderingComposer
    extends Composer<_$Base, $BookEditionsTable> {
  $$BookEditionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get editionId => $composableBuilder(
    column: $table.editionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicationVersion => $composableBuilder(
    column: $table.publicationVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileUri => $composableBuilder(
    column: $table.fileUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookEditionsTableAnnotationComposer
    extends Composer<_$Base, $BookEditionsTable> {
  $$BookEditionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get editionId =>
      $composableBuilder(column: $table.editionId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get publicationVersion => $composableBuilder(
    column: $table.publicationVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileUri =>
      $composableBuilder(column: $table.fileUri, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  Expression<T> bookLocationsRefs<T extends Object>(
    Expression<T> Function($$BookLocationsTableAnnotationComposer a) f,
  ) {
    final $$BookLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookLocations,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingProgressRefs<T extends Object>(
    Expression<T> Function($$ReadingProgressTableAnnotationComposer a) f,
  ) {
    final $$ReadingProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.readingProgress,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.readingProgress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookEditionsTableTableManager
    extends
        RootTableManager<
          _$Base,
          $BookEditionsTable,
          Edicion,
          $$BookEditionsTableFilterComposer,
          $$BookEditionsTableOrderingComposer,
          $$BookEditionsTableAnnotationComposer,
          $$BookEditionsTableCreateCompanionBuilder,
          $$BookEditionsTableUpdateCompanionBuilder,
          (Edicion, $$BookEditionsTableReferences),
          Edicion,
          PrefetchHooks Function({
            bool bookLocationsRefs,
            bool notesRefs,
            bool readingProgressRefs,
            bool bookmarksRefs,
          })
        > {
  $$BookEditionsTableTableManager(_$Base db, $BookEditionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookEditionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookEditionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookEditionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> editionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> publicationVersion = const Value.absent(),
                Value<String> fileUri = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<int> pages = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookEditionsCompanion(
                editionId: editionId,
                title: title,
                language: language,
                format: format,
                publicationVersion: publicationVersion,
                fileUri: fileUri,
                checksum: checksum,
                pages: pages,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String editionId,
                required String title,
                required String language,
                required String format,
                required String publicationVersion,
                required String fileUri,
                required String checksum,
                required int pages,
                Value<int> rowid = const Value.absent(),
              }) => BookEditionsCompanion.insert(
                editionId: editionId,
                title: title,
                language: language,
                format: format,
                publicationVersion: publicationVersion,
                fileUri: fileUri,
                checksum: checksum,
                pages: pages,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookEditionsTable, Edicion>(table),
                  $$BookEditionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bookLocationsRefs = false,
                notesRefs = false,
                readingProgressRefs = false,
                bookmarksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bookLocationsRefs) db.bookLocations,
                    if (notesRefs) db.notes,
                    if (readingProgressRefs) db.readingProgress,
                    if (bookmarksRefs) db.bookmarks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bookLocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Edicion,
                          $BookEditionsTable,
                          Ubicacion,
                          $BookLocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BookEditionsTableReferences
                              ._bookLocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BookEditionsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookLocationsRefs,
                          currentColumn: 'edition_id',
                          referencedColumn: 'edition_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Edicion,
                          $BookEditionsTable,
                          Nota,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BookEditionsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BookEditionsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'edition_id',
                          referencedColumn: 'edition_id',
                          typedResults: items,
                        ),
                      if (readingProgressRefs)
                        await $_getPrefetchedDataByColumns<
                          Edicion,
                          $BookEditionsTable,
                          AvanceLectura,
                          $ReadingProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$BookEditionsTableReferences
                              ._readingProgressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BookEditionsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingProgressRefs,
                          currentColumn: 'edition_id',
                          referencedColumn: 'edition_id',
                          typedResults: items,
                        ),
                      if (bookmarksRefs)
                        await $_getPrefetchedDataByColumns<
                          Edicion,
                          $BookEditionsTable,
                          Marcador,
                          $BookmarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$BookEditionsTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BookEditionsTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          currentColumn: 'edition_id',
                          referencedColumn: 'edition_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BookEditionsTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $BookEditionsTable,
      Edicion,
      $$BookEditionsTableFilterComposer,
      $$BookEditionsTableOrderingComposer,
      $$BookEditionsTableAnnotationComposer,
      $$BookEditionsTableCreateCompanionBuilder,
      $$BookEditionsTableUpdateCompanionBuilder,
      (Edicion, $$BookEditionsTableReferences),
      Edicion,
      PrefetchHooks Function({
        bool bookLocationsRefs,
        bool notesRefs,
        bool readingProgressRefs,
        bool bookmarksRefs,
      })
    >;
typedef $$BookLocationsTableCreateCompanionBuilder =
    BookLocationsCompanion Function({
      required String locationId,
      required String editionId,
      required int volume,
      required String part,
      required int chapter,
      required String topic,
      required int pageStart,
      required int pageEnd,
      Value<int> rowid,
    });
typedef $$BookLocationsTableUpdateCompanionBuilder =
    BookLocationsCompanion Function({
      Value<String> locationId,
      Value<String> editionId,
      Value<int> volume,
      Value<String> part,
      Value<int> chapter,
      Value<String> topic,
      Value<int> pageStart,
      Value<int> pageEnd,
      Value<int> rowid,
    });

final class $$BookLocationsTableReferences
    extends BaseReferences<_$Base, $BookLocationsTable, Ubicacion> {
  $$BookLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BookEditionsTable _editionIdTable(_$Base db) => db.bookEditions
      .createAlias('book_locations__edition_id__book_editions__edition_id');

  $$BookEditionsTableProcessedTableManager get editionId {
    final $_column = $_itemColumn<String>('edition_id')!;

    final manager = $$BookEditionsTableTableManager(
      $_db,
      $_db.bookEditions,
    ).filter((f) => f.editionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_editionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExercisesTable, List<Ejercicio>>
  _exercisesRefsTable(_$Base db) => MultiTypedResultKey.fromTable(
    db.exercises,
    aliasName: 'book_locations__location_id__exercises__location_id',
  );

  $$ExercisesTableProcessedTableManager get exercisesRefs {
    final manager = $$ExercisesTableTableManager($_db, $_db.exercises).filter(
      (f) => f.locationId.locationId.sqlEquals(
        $_itemColumn<String>('location_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_exercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BookLocationsTableFilterComposer
    extends Composer<_$Base, $BookLocationsTable> {
  $$BookLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageStart => $composableBuilder(
    column: $table.pageStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageEnd => $composableBuilder(
    column: $table.pageEnd,
    builder: (column) => ColumnFilters(column),
  );

  $$BookEditionsTableFilterComposer get editionId {
    final $$BookEditionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableFilterComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> exercisesRefs(
    Expression<bool> Function($$ExercisesTableFilterComposer f) f,
  ) {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookLocationsTableOrderingComposer
    extends Composer<_$Base, $BookLocationsTable> {
  $$BookLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get part => $composableBuilder(
    column: $table.part,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageStart => $composableBuilder(
    column: $table.pageStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageEnd => $composableBuilder(
    column: $table.pageEnd,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookEditionsTableOrderingComposer get editionId {
    final $$BookEditionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableOrderingComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookLocationsTableAnnotationComposer
    extends Composer<_$Base, $BookLocationsTable> {
  $$BookLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get part =>
      $composableBuilder(column: $table.part, builder: (column) => column);

  GeneratedColumn<int> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<int> get pageStart =>
      $composableBuilder(column: $table.pageStart, builder: (column) => column);

  GeneratedColumn<int> get pageEnd =>
      $composableBuilder(column: $table.pageEnd, builder: (column) => column);

  $$BookEditionsTableAnnotationComposer get editionId {
    final $$BookEditionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> exercisesRefs<T extends Object>(
    Expression<T> Function($$ExercisesTableAnnotationComposer a) f,
  ) {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookLocationsTableTableManager
    extends
        RootTableManager<
          _$Base,
          $BookLocationsTable,
          Ubicacion,
          $$BookLocationsTableFilterComposer,
          $$BookLocationsTableOrderingComposer,
          $$BookLocationsTableAnnotationComposer,
          $$BookLocationsTableCreateCompanionBuilder,
          $$BookLocationsTableUpdateCompanionBuilder,
          (Ubicacion, $$BookLocationsTableReferences),
          Ubicacion,
          PrefetchHooks Function({bool editionId, bool exercisesRefs})
        > {
  $$BookLocationsTableTableManager(_$Base db, $BookLocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> locationId = const Value.absent(),
                Value<String> editionId = const Value.absent(),
                Value<int> volume = const Value.absent(),
                Value<String> part = const Value.absent(),
                Value<int> chapter = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<int> pageStart = const Value.absent(),
                Value<int> pageEnd = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookLocationsCompanion(
                locationId: locationId,
                editionId: editionId,
                volume: volume,
                part: part,
                chapter: chapter,
                topic: topic,
                pageStart: pageStart,
                pageEnd: pageEnd,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String locationId,
                required String editionId,
                required int volume,
                required String part,
                required int chapter,
                required String topic,
                required int pageStart,
                required int pageEnd,
                Value<int> rowid = const Value.absent(),
              }) => BookLocationsCompanion.insert(
                locationId: locationId,
                editionId: editionId,
                volume: volume,
                part: part,
                chapter: chapter,
                topic: topic,
                pageStart: pageStart,
                pageEnd: pageEnd,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookLocationsTable, Ubicacion>(table),
                  $$BookLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({editionId = false, exercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (exercisesRefs) db.exercises],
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
                    if (editionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.editionId,
                        referencedTable: $$BookLocationsTableReferences
                            ._editionIdTable(db),
                        referencedColumn: $$BookLocationsTableReferences
                            ._editionIdTable(db)
                            .editionId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (exercisesRefs)
                    await $_getPrefetchedDataByColumns<
                      Ubicacion,
                      $BookLocationsTable,
                      Ejercicio,
                      $ExercisesTable
                    >(
                      currentTable: table,
                      referencedTable: $$BookLocationsTableReferences
                          ._exercisesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BookLocationsTableReferences(
                            db,
                            table,
                            p0,
                          ).exercisesRefs,
                      currentColumn: 'location_id',
                      referencedColumn: 'location_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BookLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $BookLocationsTable,
      Ubicacion,
      $$BookLocationsTableFilterComposer,
      $$BookLocationsTableOrderingComposer,
      $$BookLocationsTableAnnotationComposer,
      $$BookLocationsTableCreateCompanionBuilder,
      $$BookLocationsTableUpdateCompanionBuilder,
      (Ubicacion, $$BookLocationsTableReferences),
      Ubicacion,
      PrefetchHooks Function({bool editionId, bool exercisesRefs})
    >;
typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  required String exerciseId,
  required String locationId,
  required int number,
  required String title,
  required String pattern,
  required int mateIn,
  required int page,
  required String sideToMove,
  required String positionFen,
  required String positionDescription,
  required String solutionData,
  required String solutionExplanation,
  required String verificationStatus,
  required String sourceReference,
  Value<String> kind,
  Value<String> statement,
  Value<String> data,
  Value<int> rowid,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<String> exerciseId,
  Value<String> locationId,
  Value<int> number,
  Value<String> title,
  Value<String> pattern,
  Value<int> mateIn,
  Value<int> page,
  Value<String> sideToMove,
  Value<String> positionFen,
  Value<String> positionDescription,
  Value<String> solutionData,
  Value<String> solutionExplanation,
  Value<String> verificationStatus,
  Value<String> sourceReference,
  Value<String> kind,
  Value<String> statement,
  Value<String> data,
  Value<int> rowid,
});

final class $$ExercisesTableReferences
    extends BaseReferences<_$Base, $ExercisesTable, Ejercicio> {
  $$ExercisesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BookLocationsTable _locationIdTable(_$Base db) => db.bookLocations
      .createAlias('exercises__location_id__book_locations__location_id');

  $$BookLocationsTableProcessedTableManager get locationId {
    final $_column = $_itemColumn<String>('location_id')!;

    final manager = $$BookLocationsTableTableManager(
      $_db,
      $_db.bookLocations,
    ).filter((f) => f.locationId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TrainingAttemptsTable, List<Intento>>
  _trainingAttemptsRefsTable(_$Base db) => MultiTypedResultKey.fromTable(
    db.trainingAttempts,
    aliasName: 'exercises__exercise_id__training_attempts__exercise_id',
  );

  $$TrainingAttemptsTableProcessedTableManager get trainingAttemptsRefs {
    final manager =
        $$TrainingAttemptsTableTableManager($_db, $_db.trainingAttempts).filter(
          (f) => f.exerciseId.exerciseId.sqlEquals(
            $_itemColumn<String>('exercise_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _trainingAttemptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotesTable, List<Nota>> _notesRefsTable(
    _$Base db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'exercises__exercise_id__notes__exercise_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager($_db, $_db.notes).filter(
      (f) => f.exerciseId.exerciseId.sqlEquals(
        $_itemColumn<String>('exercise_id')!,
      ),
    );

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableFilterComposer extends Composer<_$Base, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mateIn => $composableBuilder(
    column: $table.mateIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sideToMove => $composableBuilder(
    column: $table.sideToMove,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionFen => $composableBuilder(
    column: $table.positionFen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionDescription => $composableBuilder(
    column: $table.positionDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get solutionData => $composableBuilder(
    column: $table.solutionData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get solutionExplanation => $composableBuilder(
    column: $table.solutionExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statement => $composableBuilder(
    column: $table.statement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  $$BookLocationsTableFilterComposer get locationId {
    final $$BookLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.bookLocations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLocationsTableFilterComposer(
            $db: $db,
            $table: $db.bookLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> trainingAttemptsRefs(
    Expression<bool> Function($$TrainingAttemptsTableFilterComposer f) f,
  ) {
    final $$TrainingAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.trainingAttempts,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.trainingAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$Base, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mateIn => $composableBuilder(
    column: $table.mateIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sideToMove => $composableBuilder(
    column: $table.sideToMove,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionFen => $composableBuilder(
    column: $table.positionFen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionDescription => $composableBuilder(
    column: $table.positionDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get solutionData => $composableBuilder(
    column: $table.solutionData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get solutionExplanation => $composableBuilder(
    column: $table.solutionExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statement => $composableBuilder(
    column: $table.statement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookLocationsTableOrderingComposer get locationId {
    final $$BookLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.bookLocations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.bookLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$Base, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<int> get mateIn =>
      $composableBuilder(column: $table.mateIn, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get sideToMove => $composableBuilder(
    column: $table.sideToMove,
    builder: (column) => column,
  );

  GeneratedColumn<String> get positionFen => $composableBuilder(
    column: $table.positionFen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get positionDescription => $composableBuilder(
    column: $table.positionDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get solutionData => $composableBuilder(
    column: $table.solutionData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get solutionExplanation => $composableBuilder(
    column: $table.solutionExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceReference => $composableBuilder(
    column: $table.sourceReference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get statement =>
      $composableBuilder(column: $table.statement, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$BookLocationsTableAnnotationComposer get locationId {
    final $$BookLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.bookLocations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> trainingAttemptsRefs<T extends Object>(
    Expression<T> Function($$TrainingAttemptsTableAnnotationComposer a) f,
  ) {
    final $$TrainingAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.trainingAttempts,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrainingAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.trainingAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$Base,
          $ExercisesTable,
          Ejercicio,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Ejercicio, $$ExercisesTableReferences),
          Ejercicio,
          PrefetchHooks Function({
            bool locationId,
            bool trainingAttemptsRefs,
            bool notesRefs,
          })
        > {
  $$ExercisesTableTableManager(_$Base db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> exerciseId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<int> mateIn = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> sideToMove = const Value.absent(),
                Value<String> positionFen = const Value.absent(),
                Value<String> positionDescription = const Value.absent(),
                Value<String> solutionData = const Value.absent(),
                Value<String> solutionExplanation = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<String> sourceReference = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> statement = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion(
                exerciseId: exerciseId,
                locationId: locationId,
                number: number,
                title: title,
                pattern: pattern,
                mateIn: mateIn,
                page: page,
                sideToMove: sideToMove,
                positionFen: positionFen,
                positionDescription: positionDescription,
                solutionData: solutionData,
                solutionExplanation: solutionExplanation,
                verificationStatus: verificationStatus,
                sourceReference: sourceReference,
                kind: kind,
                statement: statement,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseId,
                required String locationId,
                required int number,
                required String title,
                required String pattern,
                required int mateIn,
                required int page,
                required String sideToMove,
                required String positionFen,
                required String positionDescription,
                required String solutionData,
                required String solutionExplanation,
                required String verificationStatus,
                required String sourceReference,
                Value<String> kind = const Value.absent(),
                Value<String> statement = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion.insert(
                exerciseId: exerciseId,
                locationId: locationId,
                number: number,
                title: title,
                pattern: pattern,
                mateIn: mateIn,
                page: page,
                sideToMove: sideToMove,
                positionFen: positionFen,
                positionDescription: positionDescription,
                solutionData: solutionData,
                solutionExplanation: solutionExplanation,
                verificationStatus: verificationStatus,
                sourceReference: sourceReference,
                kind: kind,
                statement: statement,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Ejercicio>(table),
                  $$ExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                locationId = false,
                trainingAttemptsRefs = false,
                notesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (trainingAttemptsRefs) db.trainingAttempts,
                    if (notesRefs) db.notes,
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
                        if (locationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.locationId,
                            referencedTable: $$ExercisesTableReferences
                                ._locationIdTable(db),
                            referencedColumn: $$ExercisesTableReferences
                                ._locationIdTable(db)
                                .locationId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (trainingAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          Ejercicio,
                          $ExercisesTable,
                          Intento,
                          $TrainingAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._trainingAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).trainingAttemptsRefs,
                          currentColumn: 'exercise_id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Ejercicio,
                          $ExercisesTable,
                          Nota,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'exercise_id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $ExercisesTable,
      Ejercicio,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Ejercicio, $$ExercisesTableReferences),
      Ejercicio,
      PrefetchHooks Function({
        bool locationId,
        bool trainingAttemptsRefs,
        bool notesRefs,
      })
    >;
typedef $$TrainingAttemptsTableCreateCompanionBuilder =
    TrainingAttemptsCompanion Function({
      required String attemptId,
      required String exerciseId,
      required DateTime startedAt,
      required DateTime finishedAt,
      required int seconds,
      required Modo mode,
      required Estado status,
      required String moves,
      required int hintsUsed,
      required int errors,
      required bool selfAssessed,
      Value<int> rowid,
    });
typedef $$TrainingAttemptsTableUpdateCompanionBuilder =
    TrainingAttemptsCompanion Function({
      Value<String> attemptId,
      Value<String> exerciseId,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<int> seconds,
      Value<Modo> mode,
      Value<Estado> status,
      Value<String> moves,
      Value<int> hintsUsed,
      Value<int> errors,
      Value<bool> selfAssessed,
      Value<int> rowid,
    });

final class $$TrainingAttemptsTableReferences
    extends BaseReferences<_$Base, $TrainingAttemptsTable, Intento> {
  $$TrainingAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExercisesTable _exerciseIdTable(_$Base db) => db.exercises
      .createAlias('training_attempts__exercise_id__exercises__exercise_id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.exerciseId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrainingAttemptsTableFilterComposer
    extends Composer<_$Base, $TrainingAttemptsTable> {
  $$TrainingAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Modo, Modo, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Estado, Estado, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errors => $composableBuilder(
    column: $table.errors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get selfAssessed => $composableBuilder(
    column: $table.selfAssessed,
    builder: (column) => ColumnFilters(column),
  );

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingAttemptsTableOrderingComposer
    extends Composer<_$Base, $TrainingAttemptsTable> {
  $$TrainingAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errors => $composableBuilder(
    column: $table.errors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get selfAssessed => $composableBuilder(
    column: $table.selfAssessed,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingAttemptsTableAnnotationComposer
    extends Composer<_$Base, $TrainingAttemptsTable> {
  $$TrainingAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get attemptId =>
      $composableBuilder(column: $table.attemptId, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Modo, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Estado, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get errors =>
      $composableBuilder(column: $table.errors, builder: (column) => column);

  GeneratedColumn<bool> get selfAssessed => $composableBuilder(
    column: $table.selfAssessed,
    builder: (column) => column,
  );

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrainingAttemptsTableTableManager
    extends
        RootTableManager<
          _$Base,
          $TrainingAttemptsTable,
          Intento,
          $$TrainingAttemptsTableFilterComposer,
          $$TrainingAttemptsTableOrderingComposer,
          $$TrainingAttemptsTableAnnotationComposer,
          $$TrainingAttemptsTableCreateCompanionBuilder,
          $$TrainingAttemptsTableUpdateCompanionBuilder,
          (Intento, $$TrainingAttemptsTableReferences),
          Intento,
          PrefetchHooks Function({bool exerciseId})
        > {
  $$TrainingAttemptsTableTableManager(_$Base db, $TrainingAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrainingAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrainingAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrainingAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> attemptId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<Modo> mode = const Value.absent(),
                Value<Estado> status = const Value.absent(),
                Value<String> moves = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> errors = const Value.absent(),
                Value<bool> selfAssessed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TrainingAttemptsCompanion(
                attemptId: attemptId,
                exerciseId: exerciseId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                seconds: seconds,
                mode: mode,
                status: status,
                moves: moves,
                hintsUsed: hintsUsed,
                errors: errors,
                selfAssessed: selfAssessed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String attemptId,
                required String exerciseId,
                required DateTime startedAt,
                required DateTime finishedAt,
                required int seconds,
                required Modo mode,
                required Estado status,
                required String moves,
                required int hintsUsed,
                required int errors,
                required bool selfAssessed,
                Value<int> rowid = const Value.absent(),
              }) => TrainingAttemptsCompanion.insert(
                attemptId: attemptId,
                exerciseId: exerciseId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                seconds: seconds,
                mode: mode,
                status: status,
                moves: moves,
                hintsUsed: hintsUsed,
                errors: errors,
                selfAssessed: selfAssessed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrainingAttemptsTable, Intento>(table),
                  $$TrainingAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exerciseId = false}) {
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
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$TrainingAttemptsTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$TrainingAttemptsTableReferences
                            ._exerciseIdTable(db)
                            .exerciseId,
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

typedef $$TrainingAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $TrainingAttemptsTable,
      Intento,
      $$TrainingAttemptsTableFilterComposer,
      $$TrainingAttemptsTableOrderingComposer,
      $$TrainingAttemptsTableAnnotationComposer,
      $$TrainingAttemptsTableCreateCompanionBuilder,
      $$TrainingAttemptsTableUpdateCompanionBuilder,
      (Intento, $$TrainingAttemptsTableReferences),
      Intento,
      PrefetchHooks Function({bool exerciseId})
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  required String noteId,
  required String content,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> editionId,
  Value<int?> page,
  Value<String?> exerciseId,
  Value<int> rowid,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<String> noteId,
  Value<String> content,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> editionId,
  Value<int?> page,
  Value<String?> exerciseId,
  Value<int> rowid,
});

final class $$NotesTableReferences
    extends BaseReferences<_$Base, $NotesTable, Nota> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BookEditionsTable _editionIdTable(_$Base db) => db.bookEditions
      .createAlias('notes__edition_id__book_editions__edition_id');

  $$BookEditionsTableProcessedTableManager? get editionId {
    final $_column = $_itemColumn<String>('edition_id');
    if ($_column == null) return null;
    final manager = $$BookEditionsTableTableManager(
      $_db,
      $_db.bookEditions,
    ).filter((f) => f.editionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_editionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$Base db) =>
      db.exercises.createAlias('notes__exercise_id__exercises__exercise_id');

  $$ExercisesTableProcessedTableManager? get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id');
    if ($_column == null) return null;
    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.exerciseId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$Base, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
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

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  $$BookEditionsTableFilterComposer get editionId {
    final $$BookEditionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableFilterComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableOrderingComposer extends Composer<_$Base, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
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

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookEditionsTableOrderingComposer get editionId {
    final $$BookEditionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableOrderingComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer extends Composer<_$Base, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  $$BookEditionsTableAnnotationComposer get editionId {
    final $$BookEditionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$Base,
          $NotesTable,
          Nota,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Nota, $$NotesTableReferences),
          Nota,
          PrefetchHooks Function({bool editionId, bool exerciseId})
        > {
  $$NotesTableTableManager(_$Base db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> editionId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                noteId: noteId,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
                editionId: editionId,
                page: page,
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                required String content,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> editionId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                noteId: noteId,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
                editionId: editionId,
                page: page,
                exerciseId: exerciseId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Nota>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({editionId = false, exerciseId = false}) {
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
                    if (editionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.editionId,
                        referencedTable: $$NotesTableReferences._editionIdTable(
                          db,
                        ),
                        referencedColumn: $$NotesTableReferences
                            ._editionIdTable(db)
                            .editionId,
                      ) as T;
                    }
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$NotesTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$NotesTableReferences
                            ._exerciseIdTable(db)
                            .exerciseId,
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

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $NotesTable,
      Nota,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Nota, $$NotesTableReferences),
      Nota,
      PrefetchHooks Function({bool editionId, bool exerciseId})
    >;
typedef $$ReadingProgressTableCreateCompanionBuilder =
    ReadingProgressCompanion Function({
      required String editionId,
      required int lastPage,
      required int furthestPage,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingProgressTableUpdateCompanionBuilder =
    ReadingProgressCompanion Function({
      Value<String> editionId,
      Value<int> lastPage,
      Value<int> furthestPage,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ReadingProgressTableReferences
    extends BaseReferences<_$Base, $ReadingProgressTable, AvanceLectura> {
  $$ReadingProgressTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BookEditionsTable _editionIdTable(_$Base db) => db.bookEditions
      .createAlias('reading_progress__edition_id__book_editions__edition_id');

  $$BookEditionsTableProcessedTableManager get editionId {
    final $_column = $_itemColumn<String>('edition_id')!;

    final manager = $$BookEditionsTableTableManager(
      $_db,
      $_db.bookEditions,
    ).filter((f) => f.editionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_editionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingProgressTableFilterComposer
    extends Composer<_$Base, $ReadingProgressTable> {
  $$ReadingProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get lastPage => $composableBuilder(
    column: $table.lastPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get furthestPage => $composableBuilder(
    column: $table.furthestPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BookEditionsTableFilterComposer get editionId {
    final $$BookEditionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableFilterComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableOrderingComposer
    extends Composer<_$Base, $ReadingProgressTable> {
  $$ReadingProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get lastPage => $composableBuilder(
    column: $table.lastPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get furthestPage => $composableBuilder(
    column: $table.furthestPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookEditionsTableOrderingComposer get editionId {
    final $$BookEditionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableOrderingComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableAnnotationComposer
    extends Composer<_$Base, $ReadingProgressTable> {
  $$ReadingProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get lastPage =>
      $composableBuilder(column: $table.lastPage, builder: (column) => column);

  GeneratedColumn<int> get furthestPage => $composableBuilder(
    column: $table.furthestPage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BookEditionsTableAnnotationComposer get editionId {
    final $$BookEditionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingProgressTableTableManager
    extends
        RootTableManager<
          _$Base,
          $ReadingProgressTable,
          AvanceLectura,
          $$ReadingProgressTableFilterComposer,
          $$ReadingProgressTableOrderingComposer,
          $$ReadingProgressTableAnnotationComposer,
          $$ReadingProgressTableCreateCompanionBuilder,
          $$ReadingProgressTableUpdateCompanionBuilder,
          (AvanceLectura, $$ReadingProgressTableReferences),
          AvanceLectura,
          PrefetchHooks Function({bool editionId})
        > {
  $$ReadingProgressTableTableManager(_$Base db, $ReadingProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> editionId = const Value.absent(),
                Value<int> lastPage = const Value.absent(),
                Value<int> furthestPage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion(
                editionId: editionId,
                lastPage: lastPage,
                furthestPage: furthestPage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String editionId,
                required int lastPage,
                required int furthestPage,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingProgressCompanion.insert(
                editionId: editionId,
                lastPage: lastPage,
                furthestPage: furthestPage,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingProgressTable, AvanceLectura>(table),
                  $$ReadingProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({editionId = false}) {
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
                    if (editionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.editionId,
                        referencedTable: $$ReadingProgressTableReferences
                            ._editionIdTable(db),
                        referencedColumn: $$ReadingProgressTableReferences
                            ._editionIdTable(db)
                            .editionId,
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

typedef $$ReadingProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $ReadingProgressTable,
      AvanceLectura,
      $$ReadingProgressTableFilterComposer,
      $$ReadingProgressTableOrderingComposer,
      $$ReadingProgressTableAnnotationComposer,
      $$ReadingProgressTableCreateCompanionBuilder,
      $$ReadingProgressTableUpdateCompanionBuilder,
      (AvanceLectura, $$ReadingProgressTableReferences),
      AvanceLectura,
      PrefetchHooks Function({bool editionId})
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  required String editionId,
  required int page,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<String> editionId,
  Value<int> page,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$Base, $BookmarksTable, Marcador> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BookEditionsTable _editionIdTable(_$Base db) => db.bookEditions
      .createAlias('bookmarks__edition_id__book_editions__edition_id');

  $$BookEditionsTableProcessedTableManager get editionId {
    final $_column = $_itemColumn<String>('edition_id')!;

    final manager = $$BookEditionsTableTableManager(
      $_db,
      $_db.bookEditions,
    ).filter((f) => f.editionId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_editionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer extends Composer<_$Base, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BookEditionsTableFilterComposer get editionId {
    final $$BookEditionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableFilterComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$Base, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookEditionsTableOrderingComposer get editionId {
    final $$BookEditionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableOrderingComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$Base, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BookEditionsTableAnnotationComposer get editionId {
    final $$BookEditionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.editionId,
      referencedTable: $db.bookEditions,
      getReferencedColumn: (t) => t.editionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookEditionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookEditions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$Base,
          $BookmarksTable,
          Marcador,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Marcador, $$BookmarksTableReferences),
          Marcador,
          PrefetchHooks Function({bool editionId})
        > {
  $$BookmarksTableTableManager(_$Base db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> editionId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion(
                editionId: editionId,
                page: page,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String editionId,
                required int page,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BookmarksCompanion.insert(
                editionId: editionId,
                page: page,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Marcador>(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({editionId = false}) {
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
                    if (editionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.editionId,
                        referencedTable: $$BookmarksTableReferences
                            ._editionIdTable(db),
                        referencedColumn: $$BookmarksTableReferences
                            ._editionIdTable(db)
                            .editionId,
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $BookmarksTable,
      Marcador,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Marcador, $$BookmarksTableReferences),
      Marcador,
      PrefetchHooks Function({bool editionId})
    >;
typedef $$SavedAnalysesTableCreateCompanionBuilder =
    SavedAnalysesCompanion Function({
      required String analysisId,
      required String title,
      required DateTime createdAt,
      required String startFen,
      required String moves,
      required int ply,
      Value<String?> engine,
      Value<int?> scoreCp,
      Value<int?> scoreMate,
      Value<int?> depth,
      Value<int> rowid,
    });
typedef $$SavedAnalysesTableUpdateCompanionBuilder =
    SavedAnalysesCompanion Function({
      Value<String> analysisId,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<String> startFen,
      Value<String> moves,
      Value<int> ply,
      Value<String?> engine,
      Value<int?> scoreCp,
      Value<int?> scoreMate,
      Value<int?> depth,
      Value<int> rowid,
    });

class $$SavedAnalysesTableFilterComposer
    extends Composer<_$Base, $SavedAnalysesTable> {
  $$SavedAnalysesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get analysisId => $composableBuilder(
    column: $table.analysisId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startFen => $composableBuilder(
    column: $table.startFen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreCp => $composableBuilder(
    column: $table.scoreCp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreMate => $composableBuilder(
    column: $table.scoreMate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedAnalysesTableOrderingComposer
    extends Composer<_$Base, $SavedAnalysesTable> {
  $$SavedAnalysesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get analysisId => $composableBuilder(
    column: $table.analysisId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startFen => $composableBuilder(
    column: $table.startFen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ply => $composableBuilder(
    column: $table.ply,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreCp => $composableBuilder(
    column: $table.scoreCp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreMate => $composableBuilder(
    column: $table.scoreMate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get depth => $composableBuilder(
    column: $table.depth,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedAnalysesTableAnnotationComposer
    extends Composer<_$Base, $SavedAnalysesTable> {
  $$SavedAnalysesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get analysisId => $composableBuilder(
    column: $table.analysisId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get startFen =>
      $composableBuilder(column: $table.startFen, builder: (column) => column);

  GeneratedColumn<String> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<int> get ply =>
      $composableBuilder(column: $table.ply, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<int> get scoreCp =>
      $composableBuilder(column: $table.scoreCp, builder: (column) => column);

  GeneratedColumn<int> get scoreMate =>
      $composableBuilder(column: $table.scoreMate, builder: (column) => column);

  GeneratedColumn<int> get depth =>
      $composableBuilder(column: $table.depth, builder: (column) => column);
}

class $$SavedAnalysesTableTableManager
    extends
        RootTableManager<
          _$Base,
          $SavedAnalysesTable,
          AnalisisGuardado,
          $$SavedAnalysesTableFilterComposer,
          $$SavedAnalysesTableOrderingComposer,
          $$SavedAnalysesTableAnnotationComposer,
          $$SavedAnalysesTableCreateCompanionBuilder,
          $$SavedAnalysesTableUpdateCompanionBuilder,
          (
            AnalisisGuardado,
            BaseReferences<_$Base, $SavedAnalysesTable, AnalisisGuardado>,
          ),
          AnalisisGuardado,
          PrefetchHooks Function()
        > {
  $$SavedAnalysesTableTableManager(_$Base db, $SavedAnalysesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedAnalysesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedAnalysesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedAnalysesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> analysisId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> startFen = const Value.absent(),
                Value<String> moves = const Value.absent(),
                Value<int> ply = const Value.absent(),
                Value<String?> engine = const Value.absent(),
                Value<int?> scoreCp = const Value.absent(),
                Value<int?> scoreMate = const Value.absent(),
                Value<int?> depth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedAnalysesCompanion(
                analysisId: analysisId,
                title: title,
                createdAt: createdAt,
                startFen: startFen,
                moves: moves,
                ply: ply,
                engine: engine,
                scoreCp: scoreCp,
                scoreMate: scoreMate,
                depth: depth,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String analysisId,
                required String title,
                required DateTime createdAt,
                required String startFen,
                required String moves,
                required int ply,
                Value<String?> engine = const Value.absent(),
                Value<int?> scoreCp = const Value.absent(),
                Value<int?> scoreMate = const Value.absent(),
                Value<int?> depth = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedAnalysesCompanion.insert(
                analysisId: analysisId,
                title: title,
                createdAt: createdAt,
                startFen: startFen,
                moves: moves,
                ply: ply,
                engine: engine,
                scoreCp: scoreCp,
                scoreMate: scoreMate,
                depth: depth,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedAnalysesTable, AnalisisGuardado>(table),
                  BaseReferences<_$Base, $SavedAnalysesTable, AnalisisGuardado>(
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

typedef $$SavedAnalysesTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $SavedAnalysesTable,
      AnalisisGuardado,
      $$SavedAnalysesTableFilterComposer,
      $$SavedAnalysesTableOrderingComposer,
      $$SavedAnalysesTableAnnotationComposer,
      $$SavedAnalysesTableCreateCompanionBuilder,
      $$SavedAnalysesTableUpdateCompanionBuilder,
      (
        AnalisisGuardado,
        BaseReferences<_$Base, $SavedAnalysesTable, AnalisisGuardado>,
      ),
      AnalisisGuardado,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$Base, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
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

class $$PreferencesTableOrderingComposer
    extends Composer<_$Base, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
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

class $$PreferencesTableAnnotationComposer
    extends Composer<_$Base, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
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

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$Base,
          $PreferencesTable,
          Preferencia,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (Preferencia, BaseReferences<_$Base, $PreferencesTable, Preferencia>),
          Preferencia,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$Base db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preferencia>(table),
                  BaseReferences<_$Base, $PreferencesTable, Preferencia>(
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

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $PreferencesTable,
      Preferencia,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (Preferencia, BaseReferences<_$Base, $PreferencesTable, Preferencia>),
      Preferencia,
      PrefetchHooks Function()
    >;
typedef $$StepProgressTableCreateCompanionBuilder =
    StepProgressCompanion Function({
      required String stepId,
      required DateTime completedAt,
      required int stars,
      Value<int> rowid,
    });
typedef $$StepProgressTableUpdateCompanionBuilder =
    StepProgressCompanion Function({
      Value<String> stepId,
      Value<DateTime> completedAt,
      Value<int> stars,
      Value<int> rowid,
    });

class $$StepProgressTableFilterComposer
    extends Composer<_$Base, $StepProgressTable> {
  $$StepProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stepId => $composableBuilder(
    column: $table.stepId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepProgressTableOrderingComposer
    extends Composer<_$Base, $StepProgressTable> {
  $$StepProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stepId => $composableBuilder(
    column: $table.stepId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepProgressTableAnnotationComposer
    extends Composer<_$Base, $StepProgressTable> {
  $$StepProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stepId =>
      $composableBuilder(column: $table.stepId, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);
}

class $$StepProgressTableTableManager
    extends
        RootTableManager<
          _$Base,
          $StepProgressTable,
          Paso,
          $$StepProgressTableFilterComposer,
          $$StepProgressTableOrderingComposer,
          $$StepProgressTableAnnotationComposer,
          $$StepProgressTableCreateCompanionBuilder,
          $$StepProgressTableUpdateCompanionBuilder,
          (Paso, BaseReferences<_$Base, $StepProgressTable, Paso>),
          Paso,
          PrefetchHooks Function()
        > {
  $$StepProgressTableTableManager(_$Base db, $StepProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stepId = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StepProgressCompanion(
                stepId: stepId,
                completedAt: completedAt,
                stars: stars,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stepId,
                required DateTime completedAt,
                required int stars,
                Value<int> rowid = const Value.absent(),
              }) => StepProgressCompanion.insert(
                stepId: stepId,
                completedAt: completedAt,
                stars: stars,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepProgressTable, Paso>(table),
                  BaseReferences<_$Base, $StepProgressTable, Paso>(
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

typedef $$StepProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $StepProgressTable,
      Paso,
      $$StepProgressTableFilterComposer,
      $$StepProgressTableOrderingComposer,
      $$StepProgressTableAnnotationComposer,
      $$StepProgressTableCreateCompanionBuilder,
      $$StepProgressTableUpdateCompanionBuilder,
      (Paso, BaseReferences<_$Base, $StepProgressTable, Paso>),
      Paso,
      PrefetchHooks Function()
    >;
typedef $$PracticeLogsTableCreateCompanionBuilder =
    PracticeLogsCompanion Function({
      required String practiceId,
      required String kind,
      required DateTime startedAt,
      required DateTime finishedAt,
      required int seconds,
      required String detail,
      Value<int> rowid,
    });
typedef $$PracticeLogsTableUpdateCompanionBuilder =
    PracticeLogsCompanion Function({
      Value<String> practiceId,
      Value<String> kind,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<int> seconds,
      Value<String> detail,
      Value<int> rowid,
    });

class $$PracticeLogsTableFilterComposer
    extends Composer<_$Base, $PracticeLogsTable> {
  $$PracticeLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PracticeLogsTableOrderingComposer
    extends Composer<_$Base, $PracticeLogsTable> {
  $$PracticeLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PracticeLogsTableAnnotationComposer
    extends Composer<_$Base, $PracticeLogsTable> {
  $$PracticeLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get practiceId => $composableBuilder(
    column: $table.practiceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$PracticeLogsTableTableManager
    extends
        RootTableManager<
          _$Base,
          $PracticeLogsTable,
          Practica,
          $$PracticeLogsTableFilterComposer,
          $$PracticeLogsTableOrderingComposer,
          $$PracticeLogsTableAnnotationComposer,
          $$PracticeLogsTableCreateCompanionBuilder,
          $$PracticeLogsTableUpdateCompanionBuilder,
          (Practica, BaseReferences<_$Base, $PracticeLogsTable, Practica>),
          Practica,
          PrefetchHooks Function()
        > {
  $$PracticeLogsTableTableManager(_$Base db, $PracticeLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> practiceId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PracticeLogsCompanion(
                practiceId: practiceId,
                kind: kind,
                startedAt: startedAt,
                finishedAt: finishedAt,
                seconds: seconds,
                detail: detail,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String practiceId,
                required String kind,
                required DateTime startedAt,
                required DateTime finishedAt,
                required int seconds,
                required String detail,
                Value<int> rowid = const Value.absent(),
              }) => PracticeLogsCompanion.insert(
                practiceId: practiceId,
                kind: kind,
                startedAt: startedAt,
                finishedAt: finishedAt,
                seconds: seconds,
                detail: detail,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PracticeLogsTable, Practica>(table),
                  BaseReferences<_$Base, $PracticeLogsTable, Practica>(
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

typedef $$PracticeLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $PracticeLogsTable,
      Practica,
      $$PracticeLogsTableFilterComposer,
      $$PracticeLogsTableOrderingComposer,
      $$PracticeLogsTableAnnotationComposer,
      $$PracticeLogsTableCreateCompanionBuilder,
      $$PracticeLogsTableUpdateCompanionBuilder,
      (Practica, BaseReferences<_$Base, $PracticeLogsTable, Practica>),
      Practica,
      PrefetchHooks Function()
    >;
typedef $$GamesTableCreateCompanionBuilder = GamesCompanion Function({
  required String gameId,
  required String source,
  required String white,
  required String black,
  required String result,
  required DateTime playedAt,
  required String startFen,
  required String moves,
  Value<String> detail,
  Value<int> rowid,
});
typedef $$GamesTableUpdateCompanionBuilder = GamesCompanion Function({
  Value<String> gameId,
  Value<String> source,
  Value<String> white,
  Value<String> black,
  Value<String> result,
  Value<DateTime> playedAt,
  Value<String> startFen,
  Value<String> moves,
  Value<String> detail,
  Value<int> rowid,
});

class $$GamesTableFilterComposer extends Composer<_$Base, $GamesTable> {
  $$GamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get white => $composableBuilder(
    column: $table.white,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get black => $composableBuilder(
    column: $table.black,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startFen => $composableBuilder(
    column: $table.startFen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GamesTableOrderingComposer extends Composer<_$Base, $GamesTable> {
  $$GamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get white => $composableBuilder(
    column: $table.white,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get black => $composableBuilder(
    column: $table.black,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startFen => $composableBuilder(
    column: $table.startFen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moves => $composableBuilder(
    column: $table.moves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GamesTableAnnotationComposer extends Composer<_$Base, $GamesTable> {
  $$GamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get white =>
      $composableBuilder(column: $table.white, builder: (column) => column);

  GeneratedColumn<String> get black =>
      $composableBuilder(column: $table.black, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  GeneratedColumn<String> get startFen =>
      $composableBuilder(column: $table.startFen, builder: (column) => column);

  GeneratedColumn<String> get moves =>
      $composableBuilder(column: $table.moves, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$GamesTableTableManager
    extends
        RootTableManager<
          _$Base,
          $GamesTable,
          PartidaGuardada,
          $$GamesTableFilterComposer,
          $$GamesTableOrderingComposer,
          $$GamesTableAnnotationComposer,
          $$GamesTableCreateCompanionBuilder,
          $$GamesTableUpdateCompanionBuilder,
          (
            PartidaGuardada,
            BaseReferences<_$Base, $GamesTable, PartidaGuardada>,
          ),
          PartidaGuardada,
          PrefetchHooks Function()
        > {
  $$GamesTableTableManager(_$Base db, $GamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> gameId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> white = const Value.absent(),
                Value<String> black = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<DateTime> playedAt = const Value.absent(),
                Value<String> startFen = const Value.absent(),
                Value<String> moves = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion(
                gameId: gameId,
                source: source,
                white: white,
                black: black,
                result: result,
                playedAt: playedAt,
                startFen: startFen,
                moves: moves,
                detail: detail,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String gameId,
                required String source,
                required String white,
                required String black,
                required String result,
                required DateTime playedAt,
                required String startFen,
                required String moves,
                Value<String> detail = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GamesCompanion.insert(
                gameId: gameId,
                source: source,
                white: white,
                black: black,
                result: result,
                playedAt: playedAt,
                startFen: startFen,
                moves: moves,
                detail: detail,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GamesTable, PartidaGuardada>(table),
                  BaseReferences<_$Base, $GamesTable, PartidaGuardada>(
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

typedef $$GamesTableProcessedTableManager =
    ProcessedTableManager<
      _$Base,
      $GamesTable,
      PartidaGuardada,
      $$GamesTableFilterComposer,
      $$GamesTableOrderingComposer,
      $$GamesTableAnnotationComposer,
      $$GamesTableCreateCompanionBuilder,
      $$GamesTableUpdateCompanionBuilder,
      (PartidaGuardada, BaseReferences<_$Base, $GamesTable, PartidaGuardada>),
      PartidaGuardada,
      PrefetchHooks Function()
    >;

class $BaseManager {
  final _$Base _db;
  $BaseManager(this._db);
  $$BookEditionsTableTableManager get bookEditions =>
      $$BookEditionsTableTableManager(_db, _db.bookEditions);
  $$BookLocationsTableTableManager get bookLocations =>
      $$BookLocationsTableTableManager(_db, _db.bookLocations);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$TrainingAttemptsTableTableManager get trainingAttempts =>
      $$TrainingAttemptsTableTableManager(_db, _db.trainingAttempts);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$ReadingProgressTableTableManager get readingProgress =>
      $$ReadingProgressTableTableManager(_db, _db.readingProgress);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$SavedAnalysesTableTableManager get savedAnalyses =>
      $$SavedAnalysesTableTableManager(_db, _db.savedAnalyses);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$StepProgressTableTableManager get stepProgress =>
      $$StepProgressTableTableManager(_db, _db.stepProgress);
  $$PracticeLogsTableTableManager get practiceLogs =>
      $$PracticeLogsTableTableManager(_db, _db.practiceLogs);
  $$GamesTableTableManager get games =>
      $$GamesTableTableManager(_db, _db.games);
}
