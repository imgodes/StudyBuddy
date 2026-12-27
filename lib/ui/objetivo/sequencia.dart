import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogo_item.dart';
import '../dialogos.dart';
import '../estado/providers.dart';
import '../tema.dart';
import '../textos.dart';
import 'escolher_passos.dart';

/// A ordem de estudo do objetivo, em etapas que cruzam as fontes.
class SequenciaDeEstudos extends ConsumerStatefulWidget {
  const SequenciaDeEstudos(
    this.planejamento, {
    super.key,
    required this.objetivo,
  });

  final Planejamento planejamento;
  final Item objetivo;

  @override
  ConsumerState<SequenciaDeEstudos> createState() => _SequenciaState();
}

class _SequenciaState extends ConsumerState<SequenciaDeEstudos> {
  /// Etapa aberta. Sem escolha, a primeira que ainda tem passos.
  int? _aberta;
  bool _escolheu = false;

  Future<void> _criar() async {
    final dados = await pedirEtapa(context);
    if (dados == null) return;
    final id = await ref
        .read(acoesProvider)
        .criarEtapa(widget.objetivo.id, dados.titulo, nota: dados.nota);
    if (!mounted) return;
    setState(() {
      _aberta = id;
      _escolheu = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final roadmap = widget.planejamento.roadmap;
    final etapas = roadmap.etapasDe(widget.objetivo.id);
    bool falta(Etapa e) {
      final (:concluidos, :total) = roadmap.contagemDaEtapa(e);
      return concluidos < total;
    }

    final aberta = _escolheu ? _aberta : etapas.where(falta).firstOrNull?.id;
    // O primeiro que dá para fazer agora, já na semana ou não.
    final proximo = roadmap
        .passosPendentes(widget.objetivo.id)
        .where(
          (i) =>
              roadmap.estado(i.id) != Estado.bloqueado &&
              [
                i,
                ...roadmap.ancestrais(i.id),
              ].every((a) => roadmap.status(a.id) != Status.emPausa),
        )
        .firstOrNull;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            etapas.isEmpty
                ? 'Monte a ordem em que quer estudar. Cada etapa junta '
                      'capítulos e aulas de fontes diferentes, e a Semana '
                      'sugere os próximos passos.'
                : 'A ordem é uma sugestão: nada fica bloqueado. Concluir um '
                      'passo aqui conclui o item na fonte.',
            style: Textos.suave,
          ),
          for (final (i, etapa) in etapas.indexed)
            _CartaoEtapa(
              etapa,
              widget.planejamento,
              key: ValueKey(etapa.id),
              ids: [for (final e in etapas) e.id],
              posicao: i,
              proximo: proximo?.id,
              aberta: etapa.id == aberta,
              aoAlternar: () => setState(() {
                _aberta = etapa.id == aberta ? null : etapa.id;
                _escolheu = true;
              }),
            ),
          OutlinedButton(onPressed: _criar, child: const Text('Nova etapa')),
        ],
      ),
    );
  }
}

/// [lista] com o item de [de] na posição [para].
List<T> _mover<T>(List<T> lista, int de, int para) {
  final nova = [...lista];
  nova.insert(para, nova.removeAt(de));
  return nova;
}

class _CartaoEtapa extends ConsumerWidget {
  const _CartaoEtapa(
    this.etapa,
    this.planejamento, {
    super.key,
    required this.ids,
    required this.posicao,
    required this.proximo,
    required this.aberta,
    required this.aoAlternar,
  });

  final Etapa etapa;
  final Planejamento planejamento;

  /// Todas as etapas do objetivo, na ordem.
  final List<int> ids;
  final int posicao;

  /// Item do próximo passo do objetivo, se houver.
  final int? proximo;
  final bool aberta;
  final VoidCallback aoAlternar;

  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final acoes = ref.read(acoesProvider);
    final novos = await escolherPassos(context, etapa, planejamento.roadmap);
    if (novos == null || novos.isEmpty) return;
    await acoes.definirPassos(etapa.id, [
      ...etapa.passos,
      for (final id in novos) Passo(id),
    ]);
  }

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    final acoes = ref.read(acoesProvider);
    final dados = await pedirEtapa(context, etapa: etapa);
    if (dados == null) return;
    await acoes.editarEtapa(etapa.id, titulo: dados.titulo, nota: dados.nota);
  }

  Future<void> _excluir(BuildContext context, WidgetRef ref) async {
    final acoes = ref.read(acoesProvider);
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Excluir a etapa "${etapa.titulo}"?'),
        content: const SizedBox(
          width: 400,
          child: Text(
            'Os capítulos e aulas continuam nas fontes, com o progresso.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (sim == true) await acoes.excluirEtapa(etapa.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acoes = ref.read(acoesProvider);
    final (:concluidos, :total) = planejamento.roadmap.contagemDaEtapa(etapa);
    final opcionais = etapa.passos.where((p) => p.opcional).length;
    final resumo = [
      if (total > 0)
        '$concluidos de ${quantidade(total, 'passo', 'passos')}'
      else if (opcionais == 0)
        'Sem passos ainda',
      if (opcionais > 0) quantidade(opcionais, 'opcional', 'opcionais'),
      if (total > 0 && concluidos == total) 'Concluída',
    ].join(' · ');
    void mover(int para) => acoes.ordenarEtapas(_mover(ids, posicao, para));
    return Material(
      color: Cores.cartao,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: aberta ? Cores.verde : Cores.borda,
          width: aberta ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: aoAlternar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(etapa.titulo, style: Textos.tituloCartao),
                        Text(resumo, style: Textos.legenda),
                      ],
                    ),
                  ),
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'Opções da etapa ${etapa.titulo}',
                    icon: const Icon(Icons.more_horiz),
                    iconSize: 18,
                    onSelected: (acao) => acao(),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: () => _editar(context, ref),
                        child: const Text('Editar'),
                      ),
                      if (posicao > 0)
                        PopupMenuItem(
                          value: () => mover(posicao - 1),
                          child: const Text('Mover para cima'),
                        ),
                      if (posicao < ids.length - 1)
                        PopupMenuItem(
                          value: () => mover(posicao + 1),
                          child: const Text('Mover para baixo'),
                        ),
                      PopupMenuItem(
                        value: () => _excluir(context, ref),
                        child: const Text('Excluir etapa'),
                      ),
                    ],
                  ),
                  Icon(
                    aberta ? Icons.expand_less : Icons.expand_more,
                    color: Cores.textoMedio,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          if (aberta) ...[
            if (etapa.nota case final nota?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SelectableText(nota, style: Textos.pequeno),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: () => _adicionar(context, ref),
                  child: const Text('Adicionar passos'),
                ),
              ),
            ),
            if (etapa.passos.isNotEmpty)
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: etapa.passos.length,
                onReorderItem: (de, para) => acoes.definirPassos(
                  etapa.id,
                  _mover(etapa.passos, de, para),
                ),
                itemBuilder: (_, i) => _LinhaDoPasso(
                  etapa,
                  i,
                  planejamento,
                  proximo: etapa.passos[i].itemId == proximo,
                  key: ValueKey(etapa.passos[i].itemId),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _LinhaDoPasso extends ConsumerWidget {
  const _LinhaDoPasso(
    this.etapa,
    this.indice,
    this.planejamento, {
    super.key,
    required this.proximo,
  });

  final bool proximo;

  final Etapa etapa;
  final int indice;
  final Planejamento planejamento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acoes = ref.read(acoesProvider);
    final roadmap = planejamento.roadmap;
    final passo = etapa.passos[indice];
    final item = roadmap.item(passo.itemId);
    final estado = roadmap.estado(item.id);
    final concluido = estado == Estado.concluido;
    // Com filhos, o status vem deles: não dá para marcar daqui.
    final temFilhos = roadmap.filhos(item.id).isNotEmpty;
    final naSemana = planejamento
        .itensDa(planejamento.atual)
        .any((i) => i.item.id == item.id);
    void definir(List<Passo> passos) => acoes.definirPassos(etapa.id, passos);
    void marcar() => acoes.marcarStatus(
      item.id,
      concluido ? Status.naoIniciado : Status.concluido,
    );
    return Material(
      color: Cores.cartao,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: Row(
          spacing: 8,
          children: [
            ReorderableDragStartListener(
              index: indice,
              child: const MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.drag_indicator,
                    size: 18,
                    color: Cores.textoSuave,
                    semanticLabel: 'Arrastar para reordenar',
                  ),
                ),
              ),
            ),
            Expanded(
              child: MergeSemantics(
                child: InkWell(
                  onTap: temFilhos ? null : marcar,
                  child: Row(
                    spacing: 8,
                    children: [
                      Checkbox(
                        value: concluido,
                        activeColor: Cores.verde,
                        visualDensity: VisualDensity.compact,
                        onChanged: temFilhos ? null : (_) => marcar(),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.titulo),
                            Text(
                              [
                                origem(roadmap, item),
                                ?textoDaContagem(roadmap, item.id),
                                if (passo.opcional) 'Opcional',
                              ].join(' · '),
                              style: Textos.legenda,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (naSemana) Etiqueta(textoDosDias(item.dias) ?? 'Nesta semana'),
            // "Disponível" em toda linha não ajudaria a decidir nada.
            if (proximo)
              const Etiqueta(
                'Próximo',
                fundo: Cores.verdeClaro,
                cor: Cores.textoAtivo,
              ),
            if (estado != Estado.disponivel) Etiqueta.estado(estado),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Opções do passo ${item.titulo}',
              icon: const Icon(Icons.more_horiz),
              iconSize: 18,
              onSelected: (acao) => acao(),
              itemBuilder: (_) => [
                ...opcoesDeEstudo(
                  context,
                  ref,
                  item,
                  roadmap,
                  planejamento.atual,
                ),
                PopupMenuItem(
                  value: () => editarItem(context, ref, item),
                  child: const Text('Editar item'),
                ),
                const PopupMenuDivider(),
                if (indice > 0)
                  PopupMenuItem(
                    value: () =>
                        definir(_mover(etapa.passos, indice, indice - 1)),
                    child: const Text('Mover para cima'),
                  ),
                if (indice < etapa.passos.length - 1)
                  PopupMenuItem(
                    value: () =>
                        definir(_mover(etapa.passos, indice, indice + 1)),
                    child: const Text('Mover para baixo'),
                  ),
                PopupMenuItem(
                  value: () => definir([
                    for (final p in etapa.passos)
                      p == passo ? p.comOpcional(!p.opcional) : p,
                  ]),
                  child: Text(
                    passo.opcional
                        ? 'Contar no progresso da etapa'
                        : 'Marcar como opcional',
                  ),
                ),
                PopupMenuItem(
                  value: () => definir([
                    for (final p in etapa.passos)
                      if (p != passo) p,
                  ]),
                  child: const Text('Tirar da etapa'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
