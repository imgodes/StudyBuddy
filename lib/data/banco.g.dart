// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $ItensTable extends Itens with TableInfo<$ItensTable, LinhaItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _paiIdMeta = const VerificationMeta('paiId');
  @override
  late final GeneratedColumn<int> paiId = GeneratedColumn<int>(
    'pai_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itens (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Nivel, String> nivel =
      GeneratedColumn<String>(
        'nivel',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Nivel>($ItensTable.$converternivel);
  @override
  late final GeneratedColumnWithTypeConverter<TipoFonte?, String> tipoFonte =
      GeneratedColumn<String>(
        'tipo_fonte',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<TipoFonte?>($ItensTable.$convertertipoFonten);
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Status, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Status>($ItensTable.$converterstatus);
  static const VerificationMeta _progressoManualMeta = const VerificationMeta(
    'progressoManual',
  );
  @override
  late final GeneratedColumn<double> progressoManual = GeneratedColumn<double>(
    'progresso_manual',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _anoPlanejadoMeta = const VerificationMeta(
    'anoPlanejado',
  );
  @override
  late final GeneratedColumn<int> anoPlanejado = GeneratedColumn<int>(
    'ano_planejado',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _semanaPlanejadaMeta = const VerificationMeta(
    'semanaPlanejada',
  );
  @override
  late final GeneratedColumn<int> semanaPlanejada = GeneratedColumn<int>(
    'semana_planejada',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<DiaSemana>?, String>
  diaSemana = GeneratedColumn<String>(
    'dia_semana',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<DiaSemana>?>($ItensTable.$converterdiaSemanan);
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> links =
      GeneratedColumn<String>(
        'links',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ItensTable.$converterlinks);
  static const VerificationMeta _ultimaAtividadeMeta = const VerificationMeta(
    'ultimaAtividade',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaAtividade =
      GeneratedColumn<DateTime>(
        'ultima_atividade',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _concluidoEmMeta = const VerificationMeta(
    'concluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> concluidoEm = GeneratedColumn<DateTime>(
    'concluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    paiId,
    nivel,
    tipoFonte,
    titulo,
    status,
    progressoManual,
    anoPlanejado,
    semanaPlanejada,
    diaSemana,
    nota,
    links,
    ultimaAtividade,
    concluidoEm,
    ordem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pai_id')) {
      context.handle(
        _paiIdMeta,
        paiId.isAcceptableOrUnknown(data['pai_id']!, _paiIdMeta),
      );
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('progresso_manual')) {
      context.handle(
        _progressoManualMeta,
        progressoManual.isAcceptableOrUnknown(
          data['progresso_manual']!,
          _progressoManualMeta,
        ),
      );
    }
    if (data.containsKey('ano_planejado')) {
      context.handle(
        _anoPlanejadoMeta,
        anoPlanejado.isAcceptableOrUnknown(
          data['ano_planejado']!,
          _anoPlanejadoMeta,
        ),
      );
    }
    if (data.containsKey('semana_planejada')) {
      context.handle(
        _semanaPlanejadaMeta,
        semanaPlanejada.isAcceptableOrUnknown(
          data['semana_planejada']!,
          _semanaPlanejadaMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('ultima_atividade')) {
      context.handle(
        _ultimaAtividadeMeta,
        ultimaAtividade.isAcceptableOrUnknown(
          data['ultima_atividade']!,
          _ultimaAtividadeMeta,
        ),
      );
    }
    if (data.containsKey('concluido_em')) {
      context.handle(
        _concluidoEmMeta,
        concluidoEm.isAcceptableOrUnknown(
          data['concluido_em']!,
          _concluidoEmMeta,
        ),
      );
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      paiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pai_id'],
      ),
      nivel: $ItensTable.$converternivel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}nivel'],
        )!,
      ),
      tipoFonte: $ItensTable.$convertertipoFonten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo_fonte'],
        ),
      ),
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      status: $ItensTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      progressoManual: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progresso_manual'],
      )!,
      anoPlanejado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ano_planejado'],
      ),
      semanaPlanejada: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}semana_planejada'],
      ),
      diaSemana: $ItensTable.$converterdiaSemanan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dia_semana'],
        ),
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      links: $ItensTable.$converterlinks.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}links'],
        )!,
      ),
      ultimaAtividade: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_atividade'],
      ),
      concluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}concluido_em'],
      ),
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $ItensTable createAlias(String alias) {
    return $ItensTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Nivel, String, String> $converternivel =
      const EnumNameConverter<Nivel>(Nivel.values);
  static JsonTypeConverter2<TipoFonte, String, String> $convertertipoFonte =
      const EnumNameConverter<TipoFonte>(TipoFonte.values);
  static JsonTypeConverter2<TipoFonte?, String?, String?> $convertertipoFonten =
      JsonTypeConverter2.asNullable($convertertipoFonte);
  static JsonTypeConverter2<Status, String, String> $converterstatus =
      const EnumNameConverter<Status>(Status.values);
  static TypeConverter<List<DiaSemana>, String> $converterdiaSemana =
      const ListaDeDias();
  static TypeConverter<List<DiaSemana>?, String?> $converterdiaSemanan =
      NullAwareTypeConverter.wrap($converterdiaSemana);
  static TypeConverter<List<String>, String> $converterlinks =
      const ListaDeTextos();
}

class LinhaItem extends DataClass implements Insertable<LinhaItem> {
  final int id;
  final int? paiId;
  final Nivel nivel;
  final TipoFonte? tipoFonte;
  final String titulo;
  final Status status;
  final double progressoManual;
  final int? anoPlanejado;
  final int? semanaPlanejada;

  /// Nome da coluna mantido de quando o item tinha um dia só.
  final List<DiaSemana>? diaSemana;
  final String? nota;
  final List<String> links;
  final DateTime? ultimaAtividade;
  final DateTime? concluidoEm;
  final int ordem;
  const LinhaItem({
    required this.id,
    this.paiId,
    required this.nivel,
    this.tipoFonte,
    required this.titulo,
    required this.status,
    required this.progressoManual,
    this.anoPlanejado,
    this.semanaPlanejada,
    this.diaSemana,
    this.nota,
    required this.links,
    this.ultimaAtividade,
    this.concluidoEm,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || paiId != null) {
      map['pai_id'] = Variable<int>(paiId);
    }
    {
      map['nivel'] = Variable<String>($ItensTable.$converternivel.toSql(nivel));
    }
    if (!nullToAbsent || tipoFonte != null) {
      map['tipo_fonte'] = Variable<String>(
        $ItensTable.$convertertipoFonten.toSql(tipoFonte),
      );
    }
    map['titulo'] = Variable<String>(titulo);
    {
      map['status'] = Variable<String>(
        $ItensTable.$converterstatus.toSql(status),
      );
    }
    map['progresso_manual'] = Variable<double>(progressoManual);
    if (!nullToAbsent || anoPlanejado != null) {
      map['ano_planejado'] = Variable<int>(anoPlanejado);
    }
    if (!nullToAbsent || semanaPlanejada != null) {
      map['semana_planejada'] = Variable<int>(semanaPlanejada);
    }
    if (!nullToAbsent || diaSemana != null) {
      map['dia_semana'] = Variable<String>(
        $ItensTable.$converterdiaSemanan.toSql(diaSemana),
      );
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    {
      map['links'] = Variable<String>($ItensTable.$converterlinks.toSql(links));
    }
    if (!nullToAbsent || ultimaAtividade != null) {
      map['ultima_atividade'] = Variable<DateTime>(ultimaAtividade);
    }
    if (!nullToAbsent || concluidoEm != null) {
      map['concluido_em'] = Variable<DateTime>(concluidoEm);
    }
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  ItensCompanion toCompanion(bool nullToAbsent) {
    return ItensCompanion(
      id: Value(id),
      paiId: paiId == null && nullToAbsent
          ? const Value.absent()
          : Value(paiId),
      nivel: Value(nivel),
      tipoFonte: tipoFonte == null && nullToAbsent
          ? const Value.absent()
          : Value(tipoFonte),
      titulo: Value(titulo),
      status: Value(status),
      progressoManual: Value(progressoManual),
      anoPlanejado: anoPlanejado == null && nullToAbsent
          ? const Value.absent()
          : Value(anoPlanejado),
      semanaPlanejada: semanaPlanejada == null && nullToAbsent
          ? const Value.absent()
          : Value(semanaPlanejada),
      diaSemana: diaSemana == null && nullToAbsent
          ? const Value.absent()
          : Value(diaSemana),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      links: Value(links),
      ultimaAtividade: ultimaAtividade == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaAtividade),
      concluidoEm: concluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(concluidoEm),
      ordem: Value(ordem),
    );
  }

  factory LinhaItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaItem(
      id: serializer.fromJson<int>(json['id']),
      paiId: serializer.fromJson<int?>(json['paiId']),
      nivel: $ItensTable.$converternivel.fromJson(
        serializer.fromJson<String>(json['nivel']),
      ),
      tipoFonte: $ItensTable.$convertertipoFonten.fromJson(
        serializer.fromJson<String?>(json['tipoFonte']),
      ),
      titulo: serializer.fromJson<String>(json['titulo']),
      status: $ItensTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      progressoManual: serializer.fromJson<double>(json['progressoManual']),
      anoPlanejado: serializer.fromJson<int?>(json['anoPlanejado']),
      semanaPlanejada: serializer.fromJson<int?>(json['semanaPlanejada']),
      diaSemana: serializer.fromJson<List<DiaSemana>?>(json['diaSemana']),
      nota: serializer.fromJson<String?>(json['nota']),
      links: serializer.fromJson<List<String>>(json['links']),
      ultimaAtividade: serializer.fromJson<DateTime?>(json['ultimaAtividade']),
      concluidoEm: serializer.fromJson<DateTime?>(json['concluidoEm']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paiId': serializer.toJson<int?>(paiId),
      'nivel': serializer.toJson<String>(
        $ItensTable.$converternivel.toJson(nivel),
      ),
      'tipoFonte': serializer.toJson<String?>(
        $ItensTable.$convertertipoFonten.toJson(tipoFonte),
      ),
      'titulo': serializer.toJson<String>(titulo),
      'status': serializer.toJson<String>(
        $ItensTable.$converterstatus.toJson(status),
      ),
      'progressoManual': serializer.toJson<double>(progressoManual),
      'anoPlanejado': serializer.toJson<int?>(anoPlanejado),
      'semanaPlanejada': serializer.toJson<int?>(semanaPlanejada),
      'diaSemana': serializer.toJson<List<DiaSemana>?>(diaSemana),
      'nota': serializer.toJson<String?>(nota),
      'links': serializer.toJson<List<String>>(links),
      'ultimaAtividade': serializer.toJson<DateTime?>(ultimaAtividade),
      'concluidoEm': serializer.toJson<DateTime?>(concluidoEm),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  LinhaItem copyWith({
    int? id,
    Value<int?> paiId = const Value.absent(),
    Nivel? nivel,
    Value<TipoFonte?> tipoFonte = const Value.absent(),
    String? titulo,
    Status? status,
    double? progressoManual,
    Value<int?> anoPlanejado = const Value.absent(),
    Value<int?> semanaPlanejada = const Value.absent(),
    Value<List<DiaSemana>?> diaSemana = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    List<String>? links,
    Value<DateTime?> ultimaAtividade = const Value.absent(),
    Value<DateTime?> concluidoEm = const Value.absent(),
    int? ordem,
  }) => LinhaItem(
    id: id ?? this.id,
    paiId: paiId.present ? paiId.value : this.paiId,
    nivel: nivel ?? this.nivel,
    tipoFonte: tipoFonte.present ? tipoFonte.value : this.tipoFonte,
    titulo: titulo ?? this.titulo,
    status: status ?? this.status,
    progressoManual: progressoManual ?? this.progressoManual,
    anoPlanejado: anoPlanejado.present ? anoPlanejado.value : this.anoPlanejado,
    semanaPlanejada: semanaPlanejada.present
        ? semanaPlanejada.value
        : this.semanaPlanejada,
    diaSemana: diaSemana.present ? diaSemana.value : this.diaSemana,
    nota: nota.present ? nota.value : this.nota,
    links: links ?? this.links,
    ultimaAtividade: ultimaAtividade.present
        ? ultimaAtividade.value
        : this.ultimaAtividade,
    concluidoEm: concluidoEm.present ? concluidoEm.value : this.concluidoEm,
    ordem: ordem ?? this.ordem,
  );
  LinhaItem copyWithCompanion(ItensCompanion data) {
    return LinhaItem(
      id: data.id.present ? data.id.value : this.id,
      paiId: data.paiId.present ? data.paiId.value : this.paiId,
      nivel: data.nivel.present ? data.nivel.value : this.nivel,
      tipoFonte: data.tipoFonte.present ? data.tipoFonte.value : this.tipoFonte,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      status: data.status.present ? data.status.value : this.status,
      progressoManual: data.progressoManual.present
          ? data.progressoManual.value
          : this.progressoManual,
      anoPlanejado: data.anoPlanejado.present
          ? data.anoPlanejado.value
          : this.anoPlanejado,
      semanaPlanejada: data.semanaPlanejada.present
          ? data.semanaPlanejada.value
          : this.semanaPlanejada,
      diaSemana: data.diaSemana.present ? data.diaSemana.value : this.diaSemana,
      nota: data.nota.present ? data.nota.value : this.nota,
      links: data.links.present ? data.links.value : this.links,
      ultimaAtividade: data.ultimaAtividade.present
          ? data.ultimaAtividade.value
          : this.ultimaAtividade,
      concluidoEm: data.concluidoEm.present
          ? data.concluidoEm.value
          : this.concluidoEm,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaItem(')
          ..write('id: $id, ')
          ..write('paiId: $paiId, ')
          ..write('nivel: $nivel, ')
          ..write('tipoFonte: $tipoFonte, ')
          ..write('titulo: $titulo, ')
          ..write('status: $status, ')
          ..write('progressoManual: $progressoManual, ')
          ..write('anoPlanejado: $anoPlanejado, ')
          ..write('semanaPlanejada: $semanaPlanejada, ')
          ..write('diaSemana: $diaSemana, ')
          ..write('nota: $nota, ')
          ..write('links: $links, ')
          ..write('ultimaAtividade: $ultimaAtividade, ')
          ..write('concluidoEm: $concluidoEm, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    paiId,
    nivel,
    tipoFonte,
    titulo,
    status,
    progressoManual,
    anoPlanejado,
    semanaPlanejada,
    diaSemana,
    nota,
    links,
    ultimaAtividade,
    concluidoEm,
    ordem,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaItem &&
          other.id == this.id &&
          other.paiId == this.paiId &&
          other.nivel == this.nivel &&
          other.tipoFonte == this.tipoFonte &&
          other.titulo == this.titulo &&
          other.status == this.status &&
          other.progressoManual == this.progressoManual &&
          other.anoPlanejado == this.anoPlanejado &&
          other.semanaPlanejada == this.semanaPlanejada &&
          other.diaSemana == this.diaSemana &&
          other.nota == this.nota &&
          other.links == this.links &&
          other.ultimaAtividade == this.ultimaAtividade &&
          other.concluidoEm == this.concluidoEm &&
          other.ordem == this.ordem);
}

class ItensCompanion extends UpdateCompanion<LinhaItem> {
  final Value<int> id;
  final Value<int?> paiId;
  final Value<Nivel> nivel;
  final Value<TipoFonte?> tipoFonte;
  final Value<String> titulo;
  final Value<Status> status;
  final Value<double> progressoManual;
  final Value<int?> anoPlanejado;
  final Value<int?> semanaPlanejada;
  final Value<List<DiaSemana>?> diaSemana;
  final Value<String?> nota;
  final Value<List<String>> links;
  final Value<DateTime?> ultimaAtividade;
  final Value<DateTime?> concluidoEm;
  final Value<int> ordem;
  const ItensCompanion({
    this.id = const Value.absent(),
    this.paiId = const Value.absent(),
    this.nivel = const Value.absent(),
    this.tipoFonte = const Value.absent(),
    this.titulo = const Value.absent(),
    this.status = const Value.absent(),
    this.progressoManual = const Value.absent(),
    this.anoPlanejado = const Value.absent(),
    this.semanaPlanejada = const Value.absent(),
    this.diaSemana = const Value.absent(),
    this.nota = const Value.absent(),
    this.links = const Value.absent(),
    this.ultimaAtividade = const Value.absent(),
    this.concluidoEm = const Value.absent(),
    this.ordem = const Value.absent(),
  });
  ItensCompanion.insert({
    this.id = const Value.absent(),
    this.paiId = const Value.absent(),
    required Nivel nivel,
    this.tipoFonte = const Value.absent(),
    required String titulo,
    required Status status,
    this.progressoManual = const Value.absent(),
    this.anoPlanejado = const Value.absent(),
    this.semanaPlanejada = const Value.absent(),
    this.diaSemana = const Value.absent(),
    this.nota = const Value.absent(),
    required List<String> links,
    this.ultimaAtividade = const Value.absent(),
    this.concluidoEm = const Value.absent(),
    this.ordem = const Value.absent(),
  }) : nivel = Value(nivel),
       titulo = Value(titulo),
       status = Value(status),
       links = Value(links);
  static Insertable<LinhaItem> custom({
    Expression<int>? id,
    Expression<int>? paiId,
    Expression<String>? nivel,
    Expression<String>? tipoFonte,
    Expression<String>? titulo,
    Expression<String>? status,
    Expression<double>? progressoManual,
    Expression<int>? anoPlanejado,
    Expression<int>? semanaPlanejada,
    Expression<String>? diaSemana,
    Expression<String>? nota,
    Expression<String>? links,
    Expression<DateTime>? ultimaAtividade,
    Expression<DateTime>? concluidoEm,
    Expression<int>? ordem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paiId != null) 'pai_id': paiId,
      if (nivel != null) 'nivel': nivel,
      if (tipoFonte != null) 'tipo_fonte': tipoFonte,
      if (titulo != null) 'titulo': titulo,
      if (status != null) 'status': status,
      if (progressoManual != null) 'progresso_manual': progressoManual,
      if (anoPlanejado != null) 'ano_planejado': anoPlanejado,
      if (semanaPlanejada != null) 'semana_planejada': semanaPlanejada,
      if (diaSemana != null) 'dia_semana': diaSemana,
      if (nota != null) 'nota': nota,
      if (links != null) 'links': links,
      if (ultimaAtividade != null) 'ultima_atividade': ultimaAtividade,
      if (concluidoEm != null) 'concluido_em': concluidoEm,
      if (ordem != null) 'ordem': ordem,
    });
  }

  ItensCompanion copyWith({
    Value<int>? id,
    Value<int?>? paiId,
    Value<Nivel>? nivel,
    Value<TipoFonte?>? tipoFonte,
    Value<String>? titulo,
    Value<Status>? status,
    Value<double>? progressoManual,
    Value<int?>? anoPlanejado,
    Value<int?>? semanaPlanejada,
    Value<List<DiaSemana>?>? diaSemana,
    Value<String?>? nota,
    Value<List<String>>? links,
    Value<DateTime?>? ultimaAtividade,
    Value<DateTime?>? concluidoEm,
    Value<int>? ordem,
  }) {
    return ItensCompanion(
      id: id ?? this.id,
      paiId: paiId ?? this.paiId,
      nivel: nivel ?? this.nivel,
      tipoFonte: tipoFonte ?? this.tipoFonte,
      titulo: titulo ?? this.titulo,
      status: status ?? this.status,
      progressoManual: progressoManual ?? this.progressoManual,
      anoPlanejado: anoPlanejado ?? this.anoPlanejado,
      semanaPlanejada: semanaPlanejada ?? this.semanaPlanejada,
      diaSemana: diaSemana ?? this.diaSemana,
      nota: nota ?? this.nota,
      links: links ?? this.links,
      ultimaAtividade: ultimaAtividade ?? this.ultimaAtividade,
      concluidoEm: concluidoEm ?? this.concluidoEm,
      ordem: ordem ?? this.ordem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paiId.present) {
      map['pai_id'] = Variable<int>(paiId.value);
    }
    if (nivel.present) {
      map['nivel'] = Variable<String>(
        $ItensTable.$converternivel.toSql(nivel.value),
      );
    }
    if (tipoFonte.present) {
      map['tipo_fonte'] = Variable<String>(
        $ItensTable.$convertertipoFonten.toSql(tipoFonte.value),
      );
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ItensTable.$converterstatus.toSql(status.value),
      );
    }
    if (progressoManual.present) {
      map['progresso_manual'] = Variable<double>(progressoManual.value);
    }
    if (anoPlanejado.present) {
      map['ano_planejado'] = Variable<int>(anoPlanejado.value);
    }
    if (semanaPlanejada.present) {
      map['semana_planejada'] = Variable<int>(semanaPlanejada.value);
    }
    if (diaSemana.present) {
      map['dia_semana'] = Variable<String>(
        $ItensTable.$converterdiaSemanan.toSql(diaSemana.value),
      );
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (links.present) {
      map['links'] = Variable<String>(
        $ItensTable.$converterlinks.toSql(links.value),
      );
    }
    if (ultimaAtividade.present) {
      map['ultima_atividade'] = Variable<DateTime>(ultimaAtividade.value);
    }
    if (concluidoEm.present) {
      map['concluido_em'] = Variable<DateTime>(concluidoEm.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensCompanion(')
          ..write('id: $id, ')
          ..write('paiId: $paiId, ')
          ..write('nivel: $nivel, ')
          ..write('tipoFonte: $tipoFonte, ')
          ..write('titulo: $titulo, ')
          ..write('status: $status, ')
          ..write('progressoManual: $progressoManual, ')
          ..write('anoPlanejado: $anoPlanejado, ')
          ..write('semanaPlanejada: $semanaPlanejada, ')
          ..write('diaSemana: $diaSemana, ')
          ..write('nota: $nota, ')
          ..write('links: $links, ')
          ..write('ultimaAtividade: $ultimaAtividade, ')
          ..write('concluidoEm: $concluidoEm, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }
}

class $ArestasTable extends Arestas with TableInfo<$ArestasTable, LinhaAresta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArestasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _origemMeta = const VerificationMeta('origem');
  @override
  late final GeneratedColumn<int> origem = GeneratedColumn<int>(
    'origem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itens (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _destinoMeta = const VerificationMeta(
    'destino',
  );
  @override
  late final GeneratedColumn<int> destino = GeneratedColumn<int>(
    'destino',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itens (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoAresta, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoAresta>($ArestasTable.$convertertipo);
  @override
  List<GeneratedColumn> get $columns => [origem, destino, tipo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'arestas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaAresta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('origem')) {
      context.handle(
        _origemMeta,
        origem.isAcceptableOrUnknown(data['origem']!, _origemMeta),
      );
    } else if (isInserting) {
      context.missing(_origemMeta);
    }
    if (data.containsKey('destino')) {
      context.handle(
        _destinoMeta,
        destino.isAcceptableOrUnknown(data['destino']!, _destinoMeta),
      );
    } else if (isInserting) {
      context.missing(_destinoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {origem, destino, tipo};
  @override
  LinhaAresta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaAresta(
      origem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}origem'],
      )!,
      destino: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}destino'],
      )!,
      tipo: $ArestasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
    );
  }

  @override
  $ArestasTable createAlias(String alias) {
    return $ArestasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoAresta, String, String> $convertertipo =
      const EnumNameConverter<TipoAresta>(TipoAresta.values);
}

class LinhaAresta extends DataClass implements Insertable<LinhaAresta> {
  final int origem;
  final int destino;
  final TipoAresta tipo;
  const LinhaAresta({
    required this.origem,
    required this.destino,
    required this.tipo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['origem'] = Variable<int>(origem);
    map['destino'] = Variable<int>(destino);
    {
      map['tipo'] = Variable<String>($ArestasTable.$convertertipo.toSql(tipo));
    }
    return map;
  }

  ArestasCompanion toCompanion(bool nullToAbsent) {
    return ArestasCompanion(
      origem: Value(origem),
      destino: Value(destino),
      tipo: Value(tipo),
    );
  }

  factory LinhaAresta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaAresta(
      origem: serializer.fromJson<int>(json['origem']),
      destino: serializer.fromJson<int>(json['destino']),
      tipo: $ArestasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'origem': serializer.toJson<int>(origem),
      'destino': serializer.toJson<int>(destino),
      'tipo': serializer.toJson<String>(
        $ArestasTable.$convertertipo.toJson(tipo),
      ),
    };
  }

  LinhaAresta copyWith({int? origem, int? destino, TipoAresta? tipo}) =>
      LinhaAresta(
        origem: origem ?? this.origem,
        destino: destino ?? this.destino,
        tipo: tipo ?? this.tipo,
      );
  LinhaAresta copyWithCompanion(ArestasCompanion data) {
    return LinhaAresta(
      origem: data.origem.present ? data.origem.value : this.origem,
      destino: data.destino.present ? data.destino.value : this.destino,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaAresta(')
          ..write('origem: $origem, ')
          ..write('destino: $destino, ')
          ..write('tipo: $tipo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(origem, destino, tipo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaAresta &&
          other.origem == this.origem &&
          other.destino == this.destino &&
          other.tipo == this.tipo);
}

class ArestasCompanion extends UpdateCompanion<LinhaAresta> {
  final Value<int> origem;
  final Value<int> destino;
  final Value<TipoAresta> tipo;
  final Value<int> rowid;
  const ArestasCompanion({
    this.origem = const Value.absent(),
    this.destino = const Value.absent(),
    this.tipo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArestasCompanion.insert({
    required int origem,
    required int destino,
    required TipoAresta tipo,
    this.rowid = const Value.absent(),
  }) : origem = Value(origem),
       destino = Value(destino),
       tipo = Value(tipo);
  static Insertable<LinhaAresta> custom({
    Expression<int>? origem,
    Expression<int>? destino,
    Expression<String>? tipo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (origem != null) 'origem': origem,
      if (destino != null) 'destino': destino,
      if (tipo != null) 'tipo': tipo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArestasCompanion copyWith({
    Value<int>? origem,
    Value<int>? destino,
    Value<TipoAresta>? tipo,
    Value<int>? rowid,
  }) {
    return ArestasCompanion(
      origem: origem ?? this.origem,
      destino: destino ?? this.destino,
      tipo: tipo ?? this.tipo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (origem.present) {
      map['origem'] = Variable<int>(origem.value);
    }
    if (destino.present) {
      map['destino'] = Variable<int>(destino.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $ArestasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArestasCompanion(')
          ..write('origem: $origem, ')
          ..write('destino: $destino, ')
          ..write('tipo: $tipo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EtapasTable extends Etapas with TableInfo<$EtapasTable, LinhaEtapa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EtapasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _objetivoIdMeta = const VerificationMeta(
    'objetivoId',
  );
  @override
  late final GeneratedColumn<int> objetivoId = GeneratedColumn<int>(
    'objetivo_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itens (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, objetivoId, titulo, nota, ordem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'etapas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaEtapa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('objetivo_id')) {
      context.handle(
        _objetivoIdMeta,
        objetivoId.isAcceptableOrUnknown(data['objetivo_id']!, _objetivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_objetivoIdMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaEtapa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaEtapa(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      objetivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}objetivo_id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $EtapasTable createAlias(String alias) {
    return $EtapasTable(attachedDatabase, alias);
  }
}

class LinhaEtapa extends DataClass implements Insertable<LinhaEtapa> {
  final int id;
  final int objetivoId;
  final String titulo;
  final String? nota;
  final int ordem;
  const LinhaEtapa({
    required this.id,
    required this.objetivoId,
    required this.titulo,
    this.nota,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['objetivo_id'] = Variable<int>(objetivoId);
    map['titulo'] = Variable<String>(titulo);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  EtapasCompanion toCompanion(bool nullToAbsent) {
    return EtapasCompanion(
      id: Value(id),
      objetivoId: Value(objetivoId),
      titulo: Value(titulo),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      ordem: Value(ordem),
    );
  }

  factory LinhaEtapa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaEtapa(
      id: serializer.fromJson<int>(json['id']),
      objetivoId: serializer.fromJson<int>(json['objetivoId']),
      titulo: serializer.fromJson<String>(json['titulo']),
      nota: serializer.fromJson<String?>(json['nota']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'objetivoId': serializer.toJson<int>(objetivoId),
      'titulo': serializer.toJson<String>(titulo),
      'nota': serializer.toJson<String?>(nota),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  LinhaEtapa copyWith({
    int? id,
    int? objetivoId,
    String? titulo,
    Value<String?> nota = const Value.absent(),
    int? ordem,
  }) => LinhaEtapa(
    id: id ?? this.id,
    objetivoId: objetivoId ?? this.objetivoId,
    titulo: titulo ?? this.titulo,
    nota: nota.present ? nota.value : this.nota,
    ordem: ordem ?? this.ordem,
  );
  LinhaEtapa copyWithCompanion(EtapasCompanion data) {
    return LinhaEtapa(
      id: data.id.present ? data.id.value : this.id,
      objetivoId: data.objetivoId.present
          ? data.objetivoId.value
          : this.objetivoId,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      nota: data.nota.present ? data.nota.value : this.nota,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaEtapa(')
          ..write('id: $id, ')
          ..write('objetivoId: $objetivoId, ')
          ..write('titulo: $titulo, ')
          ..write('nota: $nota, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, objetivoId, titulo, nota, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaEtapa &&
          other.id == this.id &&
          other.objetivoId == this.objetivoId &&
          other.titulo == this.titulo &&
          other.nota == this.nota &&
          other.ordem == this.ordem);
}

class EtapasCompanion extends UpdateCompanion<LinhaEtapa> {
  final Value<int> id;
  final Value<int> objetivoId;
  final Value<String> titulo;
  final Value<String?> nota;
  final Value<int> ordem;
  const EtapasCompanion({
    this.id = const Value.absent(),
    this.objetivoId = const Value.absent(),
    this.titulo = const Value.absent(),
    this.nota = const Value.absent(),
    this.ordem = const Value.absent(),
  });
  EtapasCompanion.insert({
    this.id = const Value.absent(),
    required int objetivoId,
    required String titulo,
    this.nota = const Value.absent(),
    this.ordem = const Value.absent(),
  }) : objetivoId = Value(objetivoId),
       titulo = Value(titulo);
  static Insertable<LinhaEtapa> custom({
    Expression<int>? id,
    Expression<int>? objetivoId,
    Expression<String>? titulo,
    Expression<String>? nota,
    Expression<int>? ordem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (objetivoId != null) 'objetivo_id': objetivoId,
      if (titulo != null) 'titulo': titulo,
      if (nota != null) 'nota': nota,
      if (ordem != null) 'ordem': ordem,
    });
  }

  EtapasCompanion copyWith({
    Value<int>? id,
    Value<int>? objetivoId,
    Value<String>? titulo,
    Value<String?>? nota,
    Value<int>? ordem,
  }) {
    return EtapasCompanion(
      id: id ?? this.id,
      objetivoId: objetivoId ?? this.objetivoId,
      titulo: titulo ?? this.titulo,
      nota: nota ?? this.nota,
      ordem: ordem ?? this.ordem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (objetivoId.present) {
      map['objetivo_id'] = Variable<int>(objetivoId.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EtapasCompanion(')
          ..write('id: $id, ')
          ..write('objetivoId: $objetivoId, ')
          ..write('titulo: $titulo, ')
          ..write('nota: $nota, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }
}

class $PassosTable extends Passos with TableInfo<$PassosTable, LinhaPasso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PassosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _etapaIdMeta = const VerificationMeta(
    'etapaId',
  );
  @override
  late final GeneratedColumn<int> etapaId = GeneratedColumn<int>(
    'etapa_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES etapas (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES itens (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opcionalMeta = const VerificationMeta(
    'opcional',
  );
  @override
  late final GeneratedColumn<bool> opcional = GeneratedColumn<bool>(
    'opcional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("opcional" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [etapaId, itemId, ordem, opcional];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'passos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaPasso> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('etapa_id')) {
      context.handle(
        _etapaIdMeta,
        etapaId.isAcceptableOrUnknown(data['etapa_id']!, _etapaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_etapaIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    if (data.containsKey('opcional')) {
      context.handle(
        _opcionalMeta,
        opcional.isAcceptableOrUnknown(data['opcional']!, _opcionalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {etapaId, itemId};
  @override
  LinhaPasso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaPasso(
      etapaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}etapa_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
      opcional: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}opcional'],
      )!,
    );
  }

  @override
  $PassosTable createAlias(String alias) {
    return $PassosTable(attachedDatabase, alias);
  }
}

class LinhaPasso extends DataClass implements Insertable<LinhaPasso> {
  final int etapaId;
  final int itemId;
  final int ordem;
  final bool opcional;
  const LinhaPasso({
    required this.etapaId,
    required this.itemId,
    required this.ordem,
    required this.opcional,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['etapa_id'] = Variable<int>(etapaId);
    map['item_id'] = Variable<int>(itemId);
    map['ordem'] = Variable<int>(ordem);
    map['opcional'] = Variable<bool>(opcional);
    return map;
  }

  PassosCompanion toCompanion(bool nullToAbsent) {
    return PassosCompanion(
      etapaId: Value(etapaId),
      itemId: Value(itemId),
      ordem: Value(ordem),
      opcional: Value(opcional),
    );
  }

  factory LinhaPasso.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaPasso(
      etapaId: serializer.fromJson<int>(json['etapaId']),
      itemId: serializer.fromJson<int>(json['itemId']),
      ordem: serializer.fromJson<int>(json['ordem']),
      opcional: serializer.fromJson<bool>(json['opcional']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'etapaId': serializer.toJson<int>(etapaId),
      'itemId': serializer.toJson<int>(itemId),
      'ordem': serializer.toJson<int>(ordem),
      'opcional': serializer.toJson<bool>(opcional),
    };
  }

  LinhaPasso copyWith({
    int? etapaId,
    int? itemId,
    int? ordem,
    bool? opcional,
  }) => LinhaPasso(
    etapaId: etapaId ?? this.etapaId,
    itemId: itemId ?? this.itemId,
    ordem: ordem ?? this.ordem,
    opcional: opcional ?? this.opcional,
  );
  LinhaPasso copyWithCompanion(PassosCompanion data) {
    return LinhaPasso(
      etapaId: data.etapaId.present ? data.etapaId.value : this.etapaId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
      opcional: data.opcional.present ? data.opcional.value : this.opcional,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaPasso(')
          ..write('etapaId: $etapaId, ')
          ..write('itemId: $itemId, ')
          ..write('ordem: $ordem, ')
          ..write('opcional: $opcional')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(etapaId, itemId, ordem, opcional);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaPasso &&
          other.etapaId == this.etapaId &&
          other.itemId == this.itemId &&
          other.ordem == this.ordem &&
          other.opcional == this.opcional);
}

class PassosCompanion extends UpdateCompanion<LinhaPasso> {
  final Value<int> etapaId;
  final Value<int> itemId;
  final Value<int> ordem;
  final Value<bool> opcional;
  final Value<int> rowid;
  const PassosCompanion({
    this.etapaId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.ordem = const Value.absent(),
    this.opcional = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PassosCompanion.insert({
    required int etapaId,
    required int itemId,
    required int ordem,
    this.opcional = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : etapaId = Value(etapaId),
       itemId = Value(itemId),
       ordem = Value(ordem);
  static Insertable<LinhaPasso> custom({
    Expression<int>? etapaId,
    Expression<int>? itemId,
    Expression<int>? ordem,
    Expression<bool>? opcional,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (etapaId != null) 'etapa_id': etapaId,
      if (itemId != null) 'item_id': itemId,
      if (ordem != null) 'ordem': ordem,
      if (opcional != null) 'opcional': opcional,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PassosCompanion copyWith({
    Value<int>? etapaId,
    Value<int>? itemId,
    Value<int>? ordem,
    Value<bool>? opcional,
    Value<int>? rowid,
  }) {
    return PassosCompanion(
      etapaId: etapaId ?? this.etapaId,
      itemId: itemId ?? this.itemId,
      ordem: ordem ?? this.ordem,
      opcional: opcional ?? this.opcional,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (etapaId.present) {
      map['etapa_id'] = Variable<int>(etapaId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (opcional.present) {
      map['opcional'] = Variable<bool>(opcional.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PassosCompanion(')
          ..write('etapaId: $etapaId, ')
          ..write('itemId: $itemId, ')
          ..write('ordem: $ordem, ')
          ..write('opcional: $opcional, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $ItensTable itens = $ItensTable(this);
  late final $ArestasTable arestas = $ArestasTable(this);
  late final $EtapasTable etapas = $EtapasTable(this);
  late final $PassosTable passos = $PassosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    itens,
    arestas,
    etapas,
    passos,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('itens', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('arestas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('arestas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('etapas', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'etapas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('passos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'itens',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('passos', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ItensTableCreateCompanionBuilder = ItensCompanion Function({
  Value<int> id,
  Value<int?> paiId,
  required Nivel nivel,
  Value<TipoFonte?> tipoFonte,
  required String titulo,
  required Status status,
  Value<double> progressoManual,
  Value<int?> anoPlanejado,
  Value<int?> semanaPlanejada,
  Value<List<DiaSemana>?> diaSemana,
  Value<String?> nota,
  required List<String> links,
  Value<DateTime?> ultimaAtividade,
  Value<DateTime?> concluidoEm,
  Value<int> ordem,
});
typedef $$ItensTableUpdateCompanionBuilder = ItensCompanion Function({
  Value<int> id,
  Value<int?> paiId,
  Value<Nivel> nivel,
  Value<TipoFonte?> tipoFonte,
  Value<String> titulo,
  Value<Status> status,
  Value<double> progressoManual,
  Value<int?> anoPlanejado,
  Value<int?> semanaPlanejada,
  Value<List<DiaSemana>?> diaSemana,
  Value<String?> nota,
  Value<List<String>> links,
  Value<DateTime?> ultimaAtividade,
  Value<DateTime?> concluidoEm,
  Value<int> ordem,
});

final class $$ItensTableReferences
    extends BaseReferences<_$Banco, $ItensTable, LinhaItem> {
  $$ItensTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItensTable _paiIdTable(_$Banco db) =>
      db.itens.createAlias('itens__pai_id__itens__id');

  $$ItensTableProcessedTableManager? get paiId {
    final $_column = $_itemColumn<int>('pai_id');
    if ($_column == null) return null;
    final manager = $$ItensTableTableManager(
      $_db,
      $_db.itens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paiIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ArestasTable, List<LinhaAresta>>
  _arestasDeOrigemTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.arestas,
    aliasName: 'itens__id__arestas__origem',
  );

  $$ArestasTableProcessedTableManager get arestasDeOrigem {
    final manager = $$ArestasTableTableManager(
      $_db,
      $_db.arestas,
    ).filter((f) => f.origem.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_arestasDeOrigemTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ArestasTable, List<LinhaAresta>>
  _arestasDeDestinoTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.arestas,
    aliasName: 'itens__id__arestas__destino',
  );

  $$ArestasTableProcessedTableManager get arestasDeDestino {
    final manager = $$ArestasTableTableManager(
      $_db,
      $_db.arestas,
    ).filter((f) => f.destino.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_arestasDeDestinoTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EtapasTable, List<LinhaEtapa>> _etapasRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.etapas,
    aliasName: 'itens__id__etapas__objetivo_id',
  );

  $$EtapasTableProcessedTableManager get etapasRefs {
    final manager = $$EtapasTableTableManager(
      $_db,
      $_db.etapas,
    ).filter((f) => f.objetivoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_etapasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PassosTable, List<LinhaPasso>> _passosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.passos,
    aliasName: 'itens__id__passos__item_id',
  );

  $$PassosTableProcessedTableManager get passosRefs {
    final manager = $$PassosTableTableManager(
      $_db,
      $_db.passos,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_passosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItensTableFilterComposer extends Composer<_$Banco, $ItensTable> {
  $$ItensTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Nivel, Nivel, String> get nivel =>
      $composableBuilder(
        column: $table.nivel,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<TipoFonte?, TipoFonte, String> get tipoFonte =>
      $composableBuilder(
        column: $table.tipoFonte,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Status, Status, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get progressoManual => $composableBuilder(
    column: $table.progressoManual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anoPlanejado => $composableBuilder(
    column: $table.anoPlanejado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get semanaPlanejada => $composableBuilder(
    column: $table.semanaPlanejada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<DiaSemana>?, List<DiaSemana>, String>
  get diaSemana => $composableBuilder(
    column: $table.diaSemana,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get ultimaAtividade => $composableBuilder(
    column: $table.ultimaAtividade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get concluidoEm => $composableBuilder(
    column: $table.concluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  $$ItensTableFilterComposer get paiId {
    final $$ItensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paiId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableFilterComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> arestasDeOrigem(
    Expression<bool> Function($$ArestasTableFilterComposer f) f,
  ) {
    final $$ArestasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.arestas,
      getReferencedColumn: (t) => t.origem,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArestasTableFilterComposer(
            $db: $db,
            $table: $db.arestas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> arestasDeDestino(
    Expression<bool> Function($$ArestasTableFilterComposer f) f,
  ) {
    final $$ArestasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.arestas,
      getReferencedColumn: (t) => t.destino,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArestasTableFilterComposer(
            $db: $db,
            $table: $db.arestas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> etapasRefs(
    Expression<bool> Function($$EtapasTableFilterComposer f) f,
  ) {
    final $$EtapasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.etapas,
      getReferencedColumn: (t) => t.objetivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtapasTableFilterComposer(
            $db: $db,
            $table: $db.etapas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> passosRefs(
    Expression<bool> Function($$PassosTableFilterComposer f) f,
  ) {
    final $$PassosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.passos,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PassosTableFilterComposer(
            $db: $db,
            $table: $db.passos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItensTableOrderingComposer extends Composer<_$Banco, $ItensTable> {
  $$ItensTableOrderingComposer({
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

  ColumnOrderings<String> get nivel => $composableBuilder(
    column: $table.nivel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoFonte => $composableBuilder(
    column: $table.tipoFonte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressoManual => $composableBuilder(
    column: $table.progressoManual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anoPlanejado => $composableBuilder(
    column: $table.anoPlanejado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get semanaPlanejada => $composableBuilder(
    column: $table.semanaPlanejada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diaSemana => $composableBuilder(
    column: $table.diaSemana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaAtividade => $composableBuilder(
    column: $table.ultimaAtividade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get concluidoEm => $composableBuilder(
    column: $table.concluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItensTableOrderingComposer get paiId {
    final $$ItensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paiId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableOrderingComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensTableAnnotationComposer extends Composer<_$Banco, $ItensTable> {
  $$ItensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Nivel, String> get nivel =>
      $composableBuilder(column: $table.nivel, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoFonte?, String> get tipoFonte =>
      $composableBuilder(column: $table.tipoFonte, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Status, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progressoManual => $composableBuilder(
    column: $table.progressoManual,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anoPlanejado => $composableBuilder(
    column: $table.anoPlanejado,
    builder: (column) => column,
  );

  GeneratedColumn<int> get semanaPlanejada => $composableBuilder(
    column: $table.semanaPlanejada,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<DiaSemana>?, String> get diaSemana =>
      $composableBuilder(column: $table.diaSemana, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get links =>
      $composableBuilder(column: $table.links, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimaAtividade => $composableBuilder(
    column: $table.ultimaAtividade,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get concluidoEm => $composableBuilder(
    column: $table.concluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  $$ItensTableAnnotationComposer get paiId {
    final $$ItensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paiId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableAnnotationComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> arestasDeOrigem<T extends Object>(
    Expression<T> Function($$ArestasTableAnnotationComposer a) f,
  ) {
    final $$ArestasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.arestas,
      getReferencedColumn: (t) => t.origem,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArestasTableAnnotationComposer(
            $db: $db,
            $table: $db.arestas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> arestasDeDestino<T extends Object>(
    Expression<T> Function($$ArestasTableAnnotationComposer a) f,
  ) {
    final $$ArestasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.arestas,
      getReferencedColumn: (t) => t.destino,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ArestasTableAnnotationComposer(
            $db: $db,
            $table: $db.arestas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> etapasRefs<T extends Object>(
    Expression<T> Function($$EtapasTableAnnotationComposer a) f,
  ) {
    final $$EtapasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.etapas,
      getReferencedColumn: (t) => t.objetivoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtapasTableAnnotationComposer(
            $db: $db,
            $table: $db.etapas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> passosRefs<T extends Object>(
    Expression<T> Function($$PassosTableAnnotationComposer a) f,
  ) {
    final $$PassosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.passos,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PassosTableAnnotationComposer(
            $db: $db,
            $table: $db.passos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItensTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ItensTable,
          LinhaItem,
          $$ItensTableFilterComposer,
          $$ItensTableOrderingComposer,
          $$ItensTableAnnotationComposer,
          $$ItensTableCreateCompanionBuilder,
          $$ItensTableUpdateCompanionBuilder,
          (LinhaItem, $$ItensTableReferences),
          LinhaItem,
          PrefetchHooks Function({
            bool paiId,
            bool arestasDeOrigem,
            bool arestasDeDestino,
            bool etapasRefs,
            bool passosRefs,
          })
        > {
  $$ItensTableTableManager(_$Banco db, $ItensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> paiId = const Value.absent(),
                Value<Nivel> nivel = const Value.absent(),
                Value<TipoFonte?> tipoFonte = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<Status> status = const Value.absent(),
                Value<double> progressoManual = const Value.absent(),
                Value<int?> anoPlanejado = const Value.absent(),
                Value<int?> semanaPlanejada = const Value.absent(),
                Value<List<DiaSemana>?> diaSemana = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<List<String>> links = const Value.absent(),
                Value<DateTime?> ultimaAtividade = const Value.absent(),
                Value<DateTime?> concluidoEm = const Value.absent(),
                Value<int> ordem = const Value.absent(),
              }) => ItensCompanion(
                id: id,
                paiId: paiId,
                nivel: nivel,
                tipoFonte: tipoFonte,
                titulo: titulo,
                status: status,
                progressoManual: progressoManual,
                anoPlanejado: anoPlanejado,
                semanaPlanejada: semanaPlanejada,
                diaSemana: diaSemana,
                nota: nota,
                links: links,
                ultimaAtividade: ultimaAtividade,
                concluidoEm: concluidoEm,
                ordem: ordem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> paiId = const Value.absent(),
                required Nivel nivel,
                Value<TipoFonte?> tipoFonte = const Value.absent(),
                required String titulo,
                required Status status,
                Value<double> progressoManual = const Value.absent(),
                Value<int?> anoPlanejado = const Value.absent(),
                Value<int?> semanaPlanejada = const Value.absent(),
                Value<List<DiaSemana>?> diaSemana = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                required List<String> links,
                Value<DateTime?> ultimaAtividade = const Value.absent(),
                Value<DateTime?> concluidoEm = const Value.absent(),
                Value<int> ordem = const Value.absent(),
              }) => ItensCompanion.insert(
                id: id,
                paiId: paiId,
                nivel: nivel,
                tipoFonte: tipoFonte,
                titulo: titulo,
                status: status,
                progressoManual: progressoManual,
                anoPlanejado: anoPlanejado,
                semanaPlanejada: semanaPlanejada,
                diaSemana: diaSemana,
                nota: nota,
                links: links,
                ultimaAtividade: ultimaAtividade,
                concluidoEm: concluidoEm,
                ordem: ordem,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItensTable, LinhaItem>(table),
                  $$ItensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                paiId = false,
                arestasDeOrigem = false,
                arestasDeDestino = false,
                etapasRefs = false,
                passosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (arestasDeOrigem) db.arestas,
                    if (arestasDeDestino) db.arestas,
                    if (etapasRefs) db.etapas,
                    if (passosRefs) db.passos,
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
                        if (paiId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paiId,
                            referencedTable: $$ItensTableReferences._paiIdTable(
                              db,
                            ),
                            referencedColumn: $$ItensTableReferences
                                ._paiIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (arestasDeOrigem)
                        await $_getPrefetchedDataByColumns<
                          LinhaItem,
                          $ItensTable,
                          LinhaAresta,
                          $ArestasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItensTableReferences
                              ._arestasDeOrigemTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItensTableReferences(
                                db,
                                table,
                                p0,
                              ).arestasDeOrigem,
                          currentColumn: 'id',
                          referencedColumn: 'origem',
                          typedResults: items,
                        ),
                      if (arestasDeDestino)
                        await $_getPrefetchedDataByColumns<
                          LinhaItem,
                          $ItensTable,
                          LinhaAresta,
                          $ArestasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItensTableReferences
                              ._arestasDeDestinoTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItensTableReferences(
                                db,
                                table,
                                p0,
                              ).arestasDeDestino,
                          currentColumn: 'id',
                          referencedColumn: 'destino',
                          typedResults: items,
                        ),
                      if (etapasRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaItem,
                          $ItensTable,
                          LinhaEtapa,
                          $EtapasTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItensTableReferences
                              ._etapasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItensTableReferences(db, table, p0).etapasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'objetivo_id',
                          typedResults: items,
                        ),
                      if (passosRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaItem,
                          $ItensTable,
                          LinhaPasso,
                          $PassosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ItensTableReferences
                              ._passosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItensTableReferences(db, table, p0).passosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'item_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ItensTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ItensTable,
      LinhaItem,
      $$ItensTableFilterComposer,
      $$ItensTableOrderingComposer,
      $$ItensTableAnnotationComposer,
      $$ItensTableCreateCompanionBuilder,
      $$ItensTableUpdateCompanionBuilder,
      (LinhaItem, $$ItensTableReferences),
      LinhaItem,
      PrefetchHooks Function({
        bool paiId,
        bool arestasDeOrigem,
        bool arestasDeDestino,
        bool etapasRefs,
        bool passosRefs,
      })
    >;
typedef $$ArestasTableCreateCompanionBuilder = ArestasCompanion Function({
  required int origem,
  required int destino,
  required TipoAresta tipo,
  Value<int> rowid,
});
typedef $$ArestasTableUpdateCompanionBuilder = ArestasCompanion Function({
  Value<int> origem,
  Value<int> destino,
  Value<TipoAresta> tipo,
  Value<int> rowid,
});

final class $$ArestasTableReferences
    extends BaseReferences<_$Banco, $ArestasTable, LinhaAresta> {
  $$ArestasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItensTable _origemTable(_$Banco db) =>
      db.itens.createAlias('arestas__origem__itens__id');

  $$ItensTableProcessedTableManager get origem {
    final $_column = $_itemColumn<int>('origem')!;

    final manager = $$ItensTableTableManager(
      $_db,
      $_db.itens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_origemTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItensTable _destinoTable(_$Banco db) =>
      db.itens.createAlias('arestas__destino__itens__id');

  $$ItensTableProcessedTableManager get destino {
    final $_column = $_itemColumn<int>('destino')!;

    final manager = $$ItensTableTableManager(
      $_db,
      $_db.itens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_destinoTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArestasTableFilterComposer extends Composer<_$Banco, $ArestasTable> {
  $$ArestasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<TipoAresta, TipoAresta, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ItensTableFilterComposer get origem {
    final $$ItensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origem,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableFilterComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableFilterComposer get destino {
    final $$ItensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destino,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableFilterComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArestasTableOrderingComposer extends Composer<_$Banco, $ArestasTable> {
  $$ArestasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItensTableOrderingComposer get origem {
    final $$ItensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origem,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableOrderingComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableOrderingComposer get destino {
    final $$ItensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destino,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableOrderingComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArestasTableAnnotationComposer
    extends Composer<_$Banco, $ArestasTable> {
  $$ArestasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<TipoAresta, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  $$ItensTableAnnotationComposer get origem {
    final $$ItensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origem,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableAnnotationComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableAnnotationComposer get destino {
    final $$ItensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destino,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableAnnotationComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArestasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ArestasTable,
          LinhaAresta,
          $$ArestasTableFilterComposer,
          $$ArestasTableOrderingComposer,
          $$ArestasTableAnnotationComposer,
          $$ArestasTableCreateCompanionBuilder,
          $$ArestasTableUpdateCompanionBuilder,
          (LinhaAresta, $$ArestasTableReferences),
          LinhaAresta,
          PrefetchHooks Function({bool origem, bool destino})
        > {
  $$ArestasTableTableManager(_$Banco db, $ArestasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArestasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArestasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArestasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> origem = const Value.absent(),
                Value<int> destino = const Value.absent(),
                Value<TipoAresta> tipo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArestasCompanion(
                origem: origem,
                destino: destino,
                tipo: tipo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int origem,
                required int destino,
                required TipoAresta tipo,
                Value<int> rowid = const Value.absent(),
              }) => ArestasCompanion.insert(
                origem: origem,
                destino: destino,
                tipo: tipo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArestasTable, LinhaAresta>(table),
                  $$ArestasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({origem = false, destino = false}) {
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
                    if (origem) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.origem,
                        referencedTable: $$ArestasTableReferences._origemTable(
                          db,
                        ),
                        referencedColumn: $$ArestasTableReferences
                            ._origemTable(db)
                            .id,
                      ) as T;
                    }
                    if (destino) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.destino,
                        referencedTable: $$ArestasTableReferences._destinoTable(
                          db,
                        ),
                        referencedColumn: $$ArestasTableReferences
                            ._destinoTable(db)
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

typedef $$ArestasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ArestasTable,
      LinhaAresta,
      $$ArestasTableFilterComposer,
      $$ArestasTableOrderingComposer,
      $$ArestasTableAnnotationComposer,
      $$ArestasTableCreateCompanionBuilder,
      $$ArestasTableUpdateCompanionBuilder,
      (LinhaAresta, $$ArestasTableReferences),
      LinhaAresta,
      PrefetchHooks Function({bool origem, bool destino})
    >;
typedef $$EtapasTableCreateCompanionBuilder = EtapasCompanion Function({
  Value<int> id,
  required int objetivoId,
  required String titulo,
  Value<String?> nota,
  Value<int> ordem,
});
typedef $$EtapasTableUpdateCompanionBuilder = EtapasCompanion Function({
  Value<int> id,
  Value<int> objetivoId,
  Value<String> titulo,
  Value<String?> nota,
  Value<int> ordem,
});

final class $$EtapasTableReferences
    extends BaseReferences<_$Banco, $EtapasTable, LinhaEtapa> {
  $$EtapasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItensTable _objetivoIdTable(_$Banco db) =>
      db.itens.createAlias('etapas__objetivo_id__itens__id');

  $$ItensTableProcessedTableManager get objetivoId {
    final $_column = $_itemColumn<int>('objetivo_id')!;

    final manager = $$ItensTableTableManager(
      $_db,
      $_db.itens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_objetivoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PassosTable, List<LinhaPasso>> _passosRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.passos,
    aliasName: 'etapas__id__passos__etapa_id',
  );

  $$PassosTableProcessedTableManager get passosRefs {
    final manager = $$PassosTableTableManager(
      $_db,
      $_db.passos,
    ).filter((f) => f.etapaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_passosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EtapasTableFilterComposer extends Composer<_$Banco, $EtapasTable> {
  $$EtapasTableFilterComposer({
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

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  $$ItensTableFilterComposer get objetivoId {
    final $$ItensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objetivoId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableFilterComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> passosRefs(
    Expression<bool> Function($$PassosTableFilterComposer f) f,
  ) {
    final $$PassosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.passos,
      getReferencedColumn: (t) => t.etapaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PassosTableFilterComposer(
            $db: $db,
            $table: $db.passos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtapasTableOrderingComposer extends Composer<_$Banco, $EtapasTable> {
  $$EtapasTableOrderingComposer({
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

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItensTableOrderingComposer get objetivoId {
    final $$ItensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objetivoId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableOrderingComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EtapasTableAnnotationComposer extends Composer<_$Banco, $EtapasTable> {
  $$EtapasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  $$ItensTableAnnotationComposer get objetivoId {
    final $$ItensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objetivoId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableAnnotationComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> passosRefs<T extends Object>(
    Expression<T> Function($$PassosTableAnnotationComposer a) f,
  ) {
    final $$PassosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.passos,
      getReferencedColumn: (t) => t.etapaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PassosTableAnnotationComposer(
            $db: $db,
            $table: $db.passos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EtapasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $EtapasTable,
          LinhaEtapa,
          $$EtapasTableFilterComposer,
          $$EtapasTableOrderingComposer,
          $$EtapasTableAnnotationComposer,
          $$EtapasTableCreateCompanionBuilder,
          $$EtapasTableUpdateCompanionBuilder,
          (LinhaEtapa, $$EtapasTableReferences),
          LinhaEtapa,
          PrefetchHooks Function({bool objetivoId, bool passosRefs})
        > {
  $$EtapasTableTableManager(_$Banco db, $EtapasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EtapasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EtapasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EtapasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> objetivoId = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> ordem = const Value.absent(),
              }) => EtapasCompanion(
                id: id,
                objetivoId: objetivoId,
                titulo: titulo,
                nota: nota,
                ordem: ordem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int objetivoId,
                required String titulo,
                Value<String?> nota = const Value.absent(),
                Value<int> ordem = const Value.absent(),
              }) => EtapasCompanion.insert(
                id: id,
                objetivoId: objetivoId,
                titulo: titulo,
                nota: nota,
                ordem: ordem,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EtapasTable, LinhaEtapa>(table),
                  $$EtapasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({objetivoId = false, passosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (passosRefs) db.passos],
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
                    if (objetivoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.objetivoId,
                        referencedTable: $$EtapasTableReferences
                            ._objetivoIdTable(db),
                        referencedColumn: $$EtapasTableReferences
                            ._objetivoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (passosRefs)
                    await $_getPrefetchedDataByColumns<
                      LinhaEtapa,
                      $EtapasTable,
                      LinhaPasso,
                      $PassosTable
                    >(
                      currentTable: table,
                      referencedTable: $$EtapasTableReferences._passosRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$EtapasTableReferences(db, table, p0).passosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'etapa_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EtapasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $EtapasTable,
      LinhaEtapa,
      $$EtapasTableFilterComposer,
      $$EtapasTableOrderingComposer,
      $$EtapasTableAnnotationComposer,
      $$EtapasTableCreateCompanionBuilder,
      $$EtapasTableUpdateCompanionBuilder,
      (LinhaEtapa, $$EtapasTableReferences),
      LinhaEtapa,
      PrefetchHooks Function({bool objetivoId, bool passosRefs})
    >;
typedef $$PassosTableCreateCompanionBuilder = PassosCompanion Function({
  required int etapaId,
  required int itemId,
  required int ordem,
  Value<bool> opcional,
  Value<int> rowid,
});
typedef $$PassosTableUpdateCompanionBuilder = PassosCompanion Function({
  Value<int> etapaId,
  Value<int> itemId,
  Value<int> ordem,
  Value<bool> opcional,
  Value<int> rowid,
});

final class $$PassosTableReferences
    extends BaseReferences<_$Banco, $PassosTable, LinhaPasso> {
  $$PassosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EtapasTable _etapaIdTable(_$Banco db) =>
      db.etapas.createAlias('passos__etapa_id__etapas__id');

  $$EtapasTableProcessedTableManager get etapaId {
    final $_column = $_itemColumn<int>('etapa_id')!;

    final manager = $$EtapasTableTableManager(
      $_db,
      $_db.etapas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_etapaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItensTable _itemIdTable(_$Banco db) =>
      db.itens.createAlias('passos__item_id__itens__id');

  $$ItensTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('item_id')!;

    final manager = $$ItensTableTableManager(
      $_db,
      $_db.itens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PassosTableFilterComposer extends Composer<_$Banco, $PassosTable> {
  $$PassosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get opcional => $composableBuilder(
    column: $table.opcional,
    builder: (column) => ColumnFilters(column),
  );

  $$EtapasTableFilterComposer get etapaId {
    final $$EtapasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etapaId,
      referencedTable: $db.etapas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtapasTableFilterComposer(
            $db: $db,
            $table: $db.etapas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableFilterComposer get itemId {
    final $$ItensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableFilterComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PassosTableOrderingComposer extends Composer<_$Banco, $PassosTable> {
  $$PassosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get opcional => $composableBuilder(
    column: $table.opcional,
    builder: (column) => ColumnOrderings(column),
  );

  $$EtapasTableOrderingComposer get etapaId {
    final $$EtapasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etapaId,
      referencedTable: $db.etapas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtapasTableOrderingComposer(
            $db: $db,
            $table: $db.etapas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableOrderingComposer get itemId {
    final $$ItensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableOrderingComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PassosTableAnnotationComposer extends Composer<_$Banco, $PassosTable> {
  $$PassosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  GeneratedColumn<bool> get opcional =>
      $composableBuilder(column: $table.opcional, builder: (column) => column);

  $$EtapasTableAnnotationComposer get etapaId {
    final $$EtapasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.etapaId,
      referencedTable: $db.etapas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EtapasTableAnnotationComposer(
            $db: $db,
            $table: $db.etapas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItensTableAnnotationComposer get itemId {
    final $$ItensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.itens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensTableAnnotationComposer(
            $db: $db,
            $table: $db.itens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PassosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PassosTable,
          LinhaPasso,
          $$PassosTableFilterComposer,
          $$PassosTableOrderingComposer,
          $$PassosTableAnnotationComposer,
          $$PassosTableCreateCompanionBuilder,
          $$PassosTableUpdateCompanionBuilder,
          (LinhaPasso, $$PassosTableReferences),
          LinhaPasso,
          PrefetchHooks Function({bool etapaId, bool itemId})
        > {
  $$PassosTableTableManager(_$Banco db, $PassosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PassosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PassosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PassosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> etapaId = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<bool> opcional = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PassosCompanion(
                etapaId: etapaId,
                itemId: itemId,
                ordem: ordem,
                opcional: opcional,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int etapaId,
                required int itemId,
                required int ordem,
                Value<bool> opcional = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PassosCompanion.insert(
                etapaId: etapaId,
                itemId: itemId,
                ordem: ordem,
                opcional: opcional,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PassosTable, LinhaPasso>(table),
                  $$PassosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({etapaId = false, itemId = false}) {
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
                    if (etapaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.etapaId,
                        referencedTable: $$PassosTableReferences._etapaIdTable(
                          db,
                        ),
                        referencedColumn: $$PassosTableReferences
                            ._etapaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (itemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.itemId,
                        referencedTable: $$PassosTableReferences._itemIdTable(
                          db,
                        ),
                        referencedColumn: $$PassosTableReferences
                            ._itemIdTable(db)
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

typedef $$PassosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PassosTable,
      LinhaPasso,
      $$PassosTableFilterComposer,
      $$PassosTableOrderingComposer,
      $$PassosTableAnnotationComposer,
      $$PassosTableCreateCompanionBuilder,
      $$PassosTableUpdateCompanionBuilder,
      (LinhaPasso, $$PassosTableReferences),
      LinhaPasso,
      PrefetchHooks Function({bool etapaId, bool itemId})
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$ItensTableTableManager get itens =>
      $$ItensTableTableManager(_db, _db.itens);
  $$ArestasTableTableManager get arestas =>
      $$ArestasTableTableManager(_db, _db.arestas);
  $$EtapasTableTableManager get etapas =>
      $$EtapasTableTableManager(_db, _db.etapas);
  $$PassosTableTableManager get passos =>
      $$PassosTableTableManager(_db, _db.passos);
}
