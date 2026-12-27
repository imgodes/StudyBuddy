import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../estado/providers.dart';
import '../tema.dart';
import '../textos.dart';

/// Itens, dias e capacidade de uma semana, no mesmo lugar.
Future<void> planejarSemana(
  BuildContext context,
  Planejamento planejamento,
  SemanaIso semana,
) => showDialog<void>(
  context: context,
  builder: (_) => _PainelPlanejar(planejamento, semana),
);

class _PainelPlanejar extends ConsumerStatefulWidget {
  const _PainelPlanejar(this.inicial, this.semana);

  /// Como estava ao abrir, para poder desfazer.
  final Planejamento inicial;
  final SemanaIso semana;

  @override
  ConsumerState<_PainelPlanejar> createState() => _PainelPlanejarState();
}

class _PainelPlanejarState extends ConsumerState<_PainelPlanejar> {
  String _busca = '';

  // As linhas não saem do lugar quando algo é adicionado: só mudam os botões.
  late final _sugestoes = {
    for (final s in widget.inicial.sugestoes) s.item.id: s,
  };
  late final _naSemana = {
    for (final i in widget.inicial.itensDa(widget.semana))
      if (widget.inicial.roadmap.status(i.item.id) != Status.concluido)
        i.item.id,
  };
  late final _emPausa = [for (final i in widget.inicial.retomar) i.id];

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(planejamentoProvider).value;
    if (p == null) return const SizedBox.shrink();
    final roadmap = p.roadmap;
    // Planejar um passo pode revelar o próximo, que entra no fim.
    for (final s in p.sugestoes) {
      if (!_naSemana.contains(s.item.id) && !_emPausa.contains(s.item.id)) {
        _sugestoes.putIfAbsent(s.item.id, () => s);
      }
    }
    final planejados = {
      for (final i in p.itensDa(widget.semana)) i.item.id: i.item,
    };
    final (:itens, :sugerida) = p.capacidade(widget.semana);

    Widget linha(int id, String origem) => _Linha(
      roadmap.item(id),
      origem: origem,
      semana: widget.semana,
      naSemana: planejados.containsKey(id),
      antes: _naSemana.contains(id) || !widget.inicial.roadmap.contem(id)
          ? null
          : widget.inicial.roadmap.item(id),
      key: ValueKey(id),
    );
    List<Widget> secao(String titulo, List<Widget> linhas) => [
      if (linhas.isNotEmpty) ...[
        const SizedBox(height: 16),
        Semantics(header: true, child: Text(titulo, style: Textos.forte)),
        ...linhas,
      ],
    ];
    List<Widget> sugeridas({required bool daSequencia}) => [
      for (final MapEntry(key: id, value: s) in _sugestoes.entries)
        if (roadmap.contem(id) && (s.etapa != null) == daSequencia)
          linha(id, origemDaSugestao(roadmap, s)),
    ];

    final Widget lista;
    final busca = chaveDeTitulo(_busca);
    if (busca.isNotEmpty) {
      final achados = [
        for (final item in roadmap.itens)
          if (item.nivel != Nivel.objetivo &&
              roadmap.status(item.id) != Status.concluido &&
              chaveDeTitulo('${caminho(roadmap, item)} ${item.titulo}')
                  .contains(busca))
            item,
      ];
      lista = achados.isEmpty
          ? const Align(
              alignment: Alignment.topLeft,
              child: Text('Nada encontrado.', style: Textos.suave),
            )
          : ListView.builder(
              itemCount: achados.length,
              itemBuilder: (_, i) {
                final item = achados[i];
                final estado = roadmap.estado(item.id);
                return linha(
                  item.id,
                  [
                    caminho(roadmap, item),
                    if (estado != Estado.disponivel) estado.rotulo,
                  ].join(' · '),
                );
              },
            );
    } else {
      final proximos = sugeridas(daSequencia: true);
      final disponiveis = sugeridas(daSequencia: false);
      lista = SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (proximos.isEmpty && disponiveis.isEmpty)
              const Text('Nada novo disponível.', style: Textos.suave),
            ...secao('Próximos passos da sequência', proximos),
            ...secao('Disponível agora', disponiveis),
            ...secao('Já nesta semana', [
              for (final id in _naSemana)
                if (roadmap.contem(id))
                  linha(id, caminho(roadmap, roadmap.item(id))),
            ]),
            ...secao('Em pausa', [
              for (final id in _emPausa)
                if (roadmap.contem(id))
                  linha(id, caminho(roadmap, roadmap.item(id))),
            ]),
          ],
        ),
      );
    }

    return AlertDialog(
      title: Text('Planejar a semana de ${intervaloDaSemana(widget.semana)}'),
      content: SizedBox(
        width: 620,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Medidor(itens: itens, sugerida: sugerida),
                Text(
                  '$itens de $sugerida itens sugeridos.',
                  style: Textos.suave,
                ),
              ],
            ),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar em todo o roadmap',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (texto) => setState(() => _busca = texto),
            ),
            Expanded(child: lista),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Pronto'),
        ),
      ],
    );
  }
}

/// Antes de adicionar, um botão. Depois, os dias e como tirar.
class _Linha extends ConsumerWidget {
  const _Linha(
    this.item, {
    super.key,
    required this.origem,
    required this.semana,
    required this.naSemana,
    required this.antes,
  });

  final Item item;
  final String origem;
  final SemanaIso semana;
  final bool naSemana;

  /// O item antes de entrar na semana, ou nulo se ele já estava nela.
  final Item? antes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acoes = ref.read(acoesProvider);
    void trocar(DiaSemana dia) => acoes.planejar(
      item.id,
      semana,
      dias: [
        for (final d in DiaSemana.values)
          if (item.dias.contains(d) != (d == dia)) d,
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.titulo, style: Textos.medio),
                    Text(origem, style: Textos.legenda),
                  ],
                ),
              ),
              if (naSemana)
                TextButton(
                  onPressed: () => switch (antes) {
                    final antes? => acoes.restaurar(antes),
                    null => acoes.devolverAoRoadmap(item.id),
                  },
                  child: Text(
                    'Tirar',
                    semanticsLabel: 'Tirar ${item.titulo} da semana',
                  ),
                )
              else
                OutlinedButton(
                  onPressed: () => acoes.planejar(item.id, semana),
                  child: Text(
                    'Adicionar',
                    semanticsLabel: 'Adicionar ${item.titulo} à semana',
                  ),
                ),
            ],
          ),
          if (naSemana)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final dia in DiaSemana.values)
                  FilterChip(
                    label: Text(diaCurto(semana, dia)),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    selected: item.dias.contains(dia),
                    onSelected: (_) => trocar(dia),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
