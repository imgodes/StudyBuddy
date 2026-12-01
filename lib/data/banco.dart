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
  TextColumn get diaSemana => textEnum<DiaSemana>().nullable()();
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

class ListaDeTextos extends TypeConverter<List<String>, String> {
  const ListaDeTextos();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

@DriftDatabase(tables: [Itens, Arestas])
class Banco extends _$Banco {
  /// [aoCriar] roda uma única vez, quando o arquivo do banco nasce.
  Banco(super.executor, {this.aoCriar});

  final Future<void> Function(Banco banco)? aoCriar;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (detalhes) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (detalhes.wasCreated) await aoCriar?.call(this);
    },
  );
}
