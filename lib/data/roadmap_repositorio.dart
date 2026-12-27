import 'dart:math';

import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'banco.dart';

/// Lê e grava o roadmap. Toda escrita passa pelas regras do domínio.
class RoadmapRepositorio {
  RoadmapRepositorio(this._banco);

  final Banco _banco;

  /// Emite o roadmap atual e outro a cada mudança gravada.
  Stream<Roadmap> observar() => _banco
      .customSelect(
        'SELECT 1',
        readsFrom: {_banco.itens, _banco.arestas, _banco.etapas, _banco.passos},
      )
      .watch()
      .asyncMap((_) => carregar());

  Future<Roadmap> carregar() => _banco.transaction(() async {
    final itens = await _banco.select(_banco.itens).get();
    final arestas = await _banco.select(_banco.arestas).get();
    final etapas = await _banco.select(_banco.etapas).get();
    final passos = await (_banco.select(
      _banco.passos,
    )..orderBy([(p) => OrderingTerm.asc(p.ordem)])).get();
    final porEtapa = <int, List<Passo>>{};
    for (final p in passos) {
      (porEtapa[p.etapaId] ??= []).add(Passo(p.itemId, opcional: p.opcional));
    }
    return Roadmap(
      itens: itens.map(_paraItem),
      arestas: arestas.map((a) => Aresta(a.origem, a.destino, a.tipo)),
      etapas: etapas.map(
        (e) => Etapa(
          id: e.id,
          objetivoId: e.objetivoId,
          titulo: e.titulo,
          nota: e.nota,
          ordem: e.ordem,
          passos: porEtapa[e.id] ?? const [],
        ),
      ),
    );
  });

  /// Cria no fim da lista de irmãos.
  Future<Item> criarItem({
    required Nivel nivel,
    required String titulo,
    int? paiId,
    TipoFonte? tipoFonte,
  }) => _banco.transaction(() async {
    // Montar o item já valida nível, tipo e título. O id real vem do banco.
    final rascunho = Item(
      id: 0,
      nivel: nivel,
      titulo: titulo,
      paiId: paiId,
      tipoFonte: tipoFonte,
    );
    final roadmap = await carregar();
    if (paiId != null && roadmap.item(paiId).nivel != nivel.nivelDoPai) {
      throw ArgumentError('Pai inválido para "$titulo".');
    }
    final irmaos = paiId == null ? roadmap.objetivos : roadmap.filhos(paiId);
    final ordem = irmaos.fold(-1, (maior, i) => max(maior, i.ordem)) + 1;
    final linha = await _banco
        .into(_banco.itens)
        .insertReturning(
          ItensCompanion.insert(
            paiId: Value(paiId),
            nivel: nivel,
            tipoFonte: Value(tipoFonte),
            titulo: titulo.trim(),
            status: rascunho.status,
            links: rascunho.links,
            ordem: Value(ordem),
          ),
        );
    return _paraItem(linha);
  });

  /// Cria os itens, as ligações e a sequência do plano. Ou entra tudo, ou
  /// nada.
  Future<void> importar(PlanoDeImportacao plano, DateTime agora) =>
      _banco.transaction(() async {
        final criados = <int>[];
        for (final passo in plano.passos) {
          final item = await criarItem(
            nivel: passo.nivel,
            titulo: passo.titulo,
            tipoFonte: passo.tipo,
            paiId: switch (passo.paiNovo) {
              final indice? => criados[indice],
              null => passo.paiExistente,
            },
          );
          if (passo.concluido || passo.nota != null || passo.links.isNotEmpty) {
            await atualizarItem(item.id, (i) {
              final editado = i.editado(
                titulo: i.titulo,
                tipoFonte: i.tipoFonte,
                nota: passo.nota,
                links: passo.links,
              );
              return passo.concluido
                  ? editado.comStatus(Status.concluido, agora)
                  : editado;
            });
          }
          criados.add(item.id);
        }
        int real(int id) =>
            id < 0 ? criados[PlanoDeImportacao.passoDoId(id)] : id;
        for (final a in plano.ligacoes) {
          final erro = await criarAresta(
            Aresta(real(a.origem), real(a.destino), a.tipo),
          );
          // O plano já recusou as inválidas; se o banco mudou desde então,
          // desfaz tudo em vez de importar pela metade.
          if (erro != null && erro is! ArestaDuplicada) {
            throw StateError(erro.mensagem);
          }
        }
        for (final e in plano.etapas) {
          final id =
              e.existente ??
              await criarEtapa(real(e.objetivoId), e.titulo, nota: e.nota);
          final atual = (await carregar()).etapa(id);
          await definirPassos(id, [
            ...atual.passos,
            for (final p in e.passos)
              Passo(real(p.itemId), opcional: p.opcional),
          ]);
        }
      });

  /// Cria no fim da sequência do objetivo e devolve o id.
  Future<int> criarEtapa(int objetivoId, String titulo, {String? nota}) =>
      _banco.transaction(() async {
        final roadmap = await carregar();
        final ordem = roadmap
            .etapasDe(objetivoId)
            .fold(-1, (maior, e) => max(maior, e.ordem));
        final id = await _banco
            .into(_banco.etapas)
            .insert(
              EtapasCompanion.insert(
                objetivoId: objetivoId,
                titulo: titulo.trim(),
                nota: Value(nota),
                ordem: Value(ordem + 1),
              ),
            );
        // Ler de volta valida a etapa. Se o domínio recusar, nada é gravado.
        await carregar();
        return id;
      });

  Future<void> editarEtapa(int id, {required String titulo, String? nota}) =>
      _banco.transaction(() async {
        await (_banco.update(
          _banco.etapas,
        )..where((e) => e.id.equals(id))).write(
          EtapasCompanion(titulo: Value(titulo.trim()), nota: Value(nota)),
        );
        await carregar();
      });

  /// Exclui a etapa. Os itens dela continuam nas fontes.
  Future<void> excluirEtapa(int id) =>
      (_banco.delete(_banco.etapas)..where((e) => e.id.equals(id))).go();

  /// Regrava a posição das etapas, na ordem de [ids].
  Future<void> ordenarEtapas(List<int> ids) => _banco.transaction(() async {
    for (final (i, id) in ids.indexed) {
      await (_banco.update(
        _banco.etapas,
      )..where((e) => e.id.equals(id))).write(EtapasCompanion(ordem: Value(i)));
    }
  });

  /// Troca a lista de passos da etapa: serve para incluir, tirar e reordenar.
  Future<void> definirPassos(int etapaId, List<Passo> passos) =>
      _banco.transaction(() async {
        await (_banco.delete(
          _banco.passos,
        )..where((p) => p.etapaId.equals(etapaId))).go();
        for (final (i, p) in passos.indexed) {
          await _banco
              .into(_banco.passos)
              .insert(
                PassosCompanion.insert(
                  etapaId: etapaId,
                  itemId: p.itemId,
                  ordem: i,
                  opcional: Value(p.opcional),
                ),
              );
        }
        await carregar();
      });

  /// Aplica [mudanca] ao item gravado. A posição na hierarquia não muda aqui.
  Future<Item> atualizarItem(int id, Item Function(Item atual) mudanca) =>
      _banco.transaction(() async {
        final consulta = _banco.select(_banco.itens)
          ..where((i) => i.id.equals(id));
        final linha = await consulta.getSingleOrNull();
        if (linha == null) {
          throw ArgumentError.value(id, 'id', 'item inexistente');
        }
        final atual = _paraItem(linha);
        final novo = mudanca(atual);
        if (novo.id != atual.id ||
            novo.paiId != atual.paiId ||
            novo.nivel != atual.nivel) {
          throw ArgumentError('A mudança não pode trocar id, pai ou nível.');
        }
        await (_banco.update(
          _banco.itens,
        )..where((i) => i.id.equals(id))).write(
          ItensCompanion(
            tipoFonte: Value(novo.tipoFonte),
            titulo: Value(novo.titulo),
            status: Value(novo.status),
            progressoManual: Value(novo.progressoManual),
            anoPlanejado: Value(novo.semanaPlanejada?.ano),
            semanaPlanejada: Value(novo.semanaPlanejada?.semana),
            diaSemana: Value(novo.dias.isEmpty ? null : novo.dias),
            nota: Value(novo.nota),
            links: Value(novo.links),
            ultimaAtividade: Value(novo.ultimaAtividade),
            concluidoEm: Value(novo.concluidoEm),
            ordem: Value(novo.ordem),
          ),
        );
        return novo;
      });

  /// Exclui o item, os descendentes e as ligações de todos eles.
  Future<void> excluirItem(int id) =>
      (_banco.delete(_banco.itens)..where((i) => i.id.equals(id))).go();

  /// Grava a ligação, ou devolve o motivo da recusa sem gravar nada.
  Future<ErroAresta?> criarAresta(Aresta aresta) =>
      _banco.transaction(() async {
        final erro = (await carregar()).validarNovaAresta(aresta);
        if (erro != null) return erro;
        await _banco
            .into(_banco.arestas)
            .insert(
              ArestasCompanion.insert(
                origem: aresta.origem,
                destino: aresta.destino,
                tipo: aresta.tipo,
              ),
            );
        return null;
      });

  Future<void> removerAresta(Aresta aresta) {
    Expression<bool> par($ArestasTable t, int origem, int destino) =>
        t.origem.equals(origem) & t.destino.equals(destino);
    return (_banco.delete(_banco.arestas)..where((t) {
          final direto = par(t, aresta.origem, aresta.destino);
          // Relacionado não tem ordem: vale nos dois sentidos.
          return t.tipo.equalsValue(aresta.tipo) &
              (aresta.tipo == TipoAresta.relacionado
                  ? direto | par(t, aresta.destino, aresta.origem)
                  : direto);
        }))
        .go();
  }

  Item _paraItem(LinhaItem linha) => Item(
    id: linha.id,
    paiId: linha.paiId,
    nivel: linha.nivel,
    tipoFonte: linha.tipoFonte,
    titulo: linha.titulo,
    status: linha.status,
    progressoManual: linha.progressoManual,
    semanaPlanejada: switch ((linha.anoPlanejado, linha.semanaPlanejada)) {
      (final ano?, final semana?) => SemanaIso(ano, semana),
      _ => null,
    },
    dias: linha.diaSemana ?? const [],
    nota: linha.nota,
    links: linha.links,
    ultimaAtividade: linha.ultimaAtividade,
    concluidoEm: linha.concluidoEm,
    ordem: linha.ordem,
  );
}
