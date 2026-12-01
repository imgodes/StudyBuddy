import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogos.dart';
import '../estado/providers.dart';
import '../tema.dart';

/// O que vem antes, depois e o que é relacionado à fonte escolhida.
class PainelRequisitos extends ConsumerWidget {
  const PainelRequisitos(this.fonte, this.roadmap, {super.key});

  final Item fonte;
  final Roadmap roadmap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acoes = ref.read(acoesProvider);
    final id = fonte.id;

    Widget linha(String rotulo, Item outro, Aresta aresta, Widget? estado) =>
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('$rotulo:', style: Textos.suave),
                  Text(outro.titulo, style: Textos.pequeno),
                  ?estado,
                ],
              ),
            ),
            IconButton(
              tooltip: 'Desfazer ligação com ${outro.titulo}',
              iconSize: 18,
              color: Cores.textoSuave,
              icon: const Icon(Icons.close),
              onPressed: () => acoes.desligar(aresta),
            ),
          ],
        );

    void ligar(String titulo, Aresta Function(int outro) criar) =>
        escolherFonte(
          context,
          titulo: titulo,
          roadmap: roadmap,
          fontes: [
            for (final objetivo in roadmap.objetivos)
              ...roadmap
                  .filhos(objetivo.id)
                  .where(
                    (f) => f.id != id && !roadmap.arestas.contains(criar(f.id)),
                  ),
          ],
          ligar: (outra) => acoes.ligar(criar(outra.id)),
        );

    final antes = roadmap.requisitos(id);
    final depois = roadmap.dependentes(id);
    final relacionados = roadmap.relacionados(id);
    Widget estado(Item item) => Etiqueta.estado(roadmap.estado(item.id));
    return Cartao(
      filhos: [
        Text('Requisitos de ${fonte.titulo}', style: Textos.forte),
        if (antes.isEmpty && depois.isEmpty && relacionados.isEmpty)
          const Text('Nenhuma ligação ainda.', style: Textos.suave),
        for (final i in antes)
          linha('Antes', i, Aresta.requisito(i.id, id), estado(i)),
        for (final i in depois)
          linha('Depois', i, Aresta.requisito(id, i.id), estado(i)),
        for (final i in relacionados)
          linha(
            'Relacionado',
            i,
            Aresta.relacionado(id, i.id),
            const Text('em qualquer momento', style: Textos.suave),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => ligar(
                'O que vem antes de ${fonte.titulo}?',
                (outro) => Aresta.requisito(outro, id),
              ),
              child: const Text('Adicionar requisito'),
            ),
            OutlinedButton(
              onPressed: () => ligar(
                'Relacionado a ${fonte.titulo}',
                (outro) => Aresta.relacionado(id, outro),
              ),
              child: const Text('Adicionar relacionado'),
            ),
          ],
        ),
      ],
    );
  }
}
