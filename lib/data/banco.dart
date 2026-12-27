import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/domain.dart';

part 'banco.g.dart';

@DataClassName('LinhaItem')
class Itens extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get paiId => integer().nullable().references(
    Itens,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get nivel => textEnum<Nivel>()();
  TextColumn get tipoFonte => textEnum<TipoFonte>().nullable()();
  TextColumn get titulo => text()();
  TextColumn get status => textEnum<Status>()();
  RealColumn get progressoManual => real().withDefault(const Constant(0))();
  IntColumn get anoPlanejado => integer().nullable()();
  IntColumn get semanaPlanejada => integer().nullable()();

  /// Nome da coluna mantido de quando o item tinha um dia só.
  TextColumn get diaSemana =>
      text().nullable().map(const ListaDeDias()).named('dia_semana')();
  TextColumn get nota => text().nullable()();
  TextColumn get links => text().map(const ListaDeTextos())();
  DateTimeColumn get ultimaAtividade => dateTime().nullable()();
  DateTimeColumn get concluidoEm => dateTime().nullable()();
  IntColumn get ordem => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    'CHECK ((ano_planejado IS NULL) = (semana_planejada IS NULL))',
  ];
}

@DataClassName('LinhaAresta')
class Arestas extends Table {
  @ReferenceName('arestasDeOrigem')
  IntColumn get origem =>
      integer().references(Itens, #id, onDelete: KeyAction.cascade)();
  @ReferenceName('arestasDeDestino')
  IntColumn get destino =>
      integer().references(Itens, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => textEnum<TipoAresta>()();

  @override
  Set<Column<Object>> get primaryKey => {origem, destino, tipo};
}

/// Etapa da sequência de estudos de um objetivo.
@DataClassName('LinhaEtapa')
class Etapas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get objetivoId =>
      integer().references(Itens, #id, onDelete: KeyAction.cascade)();
  TextColumn get titulo => text()();
  TextColumn get nota => text().nullable()();
  IntColumn get ordem => integer().withDefault(const Constant(0))();
}

/// Item estudado numa etapa, na posição [ordem].
@DataClassName('LinhaPasso')
class Passos extends Table {
  IntColumn get etapaId =>
      integer().references(Etapas, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemId =>
      integer().references(Itens, #id, onDelete: KeyAction.cascade)();
  IntColumn get ordem => integer()();
  BoolColumn get opcional => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {etapaId, itemId};
}

class ListaDeTextos extends TypeConverter<List<String>, String> {
  const ListaDeTextos();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Dias separados por vírgula, como "segunda,quarta". Um dia só, gravado por
/// versões antigas, continua valendo. Nomes desconhecidos são ignorados.
class ListaDeDias extends TypeConverter<List<DiaSemana>, String> {
  const ListaDeDias();

  @override
  List<DiaSemana> fromSql(String fromDb) => [
    for (final nome in fromDb.split(','))
      ?DiaSemana.values.asNameMap()[nome.trim()],
  ];

  @override
  String toSql(List<DiaSemana> value) => value.map((d) => d.name).join(',');
}

@DriftDatabase(tables: [Itens, Arestas, Etapas, Passos])
class Banco extends _$Banco {
  /// [aoCriar] roda uma única vez, quando o arquivo do banco nasce.
  Banco(super.executor, {this.aoCriar});

  final Future<void> Function(Banco banco)? aoCriar;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, de, para) async {
      // 2: sequência de estudos. Só acrescenta tabelas.
      if (de < 2) {
        await m.createTable(etapas);
        await m.createTable(passos);
      }
    },
    beforeOpen: (detalhes) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (detalhes.wasCreated) await aoCriar?.call(this);
    },
  );
}
