import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'componentes.dart';
import 'dialogos.dart';
import 'estado/navegacao.dart';
import 'estado/providers.dart';
import 'objetivo/tela_objetivo.dart';
import 'objetivo/tela_objetivos.dart';
import 'roadmap/tela_roadmap.dart';
import 'semana/tela_semana.dart';
import 'tema.dart';

/// Menu lateral e a tela aberta.
class Casca extends ConsumerWidget {
  const Casca({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destino = ref.watch(navegacaoProvider);
    final tela = ref
        .watch(planejamentoProvider)
        .when(
          data: (p) => switch (destino) {
            VerSemana() => TelaSemana(p),
            VerRoadmap() => TelaRoadmap(p),
            VerObjetivos() => TelaObjetivos(p.roadmap),
            // O objetivo pode ter sido excluído, ou ainda não ter chegado.
            VerObjetivo(:final id) when !p.roadmap.contem(id) => TelaObjetivos(
              p.roadmap,
            ),
            VerObjetivo(:final id, :final fonte) => TelaObjetivo(
              p,
              key: ValueKey((id, fonte)),
              id: id,
              fonteInicial: fonte,
            ),
            VerRetomar() => _TelaRetomar(p.retomar.isEmpty, [
              for (final item in p.retomar)
                CartaoRetomar(item, planejamento: p, semana: p.atual),
            ]),
          },
          loading: () => const Center(child: Text('Abrindo seu roadmap')),
          error: (erro, _) => Center(
            child: Text(
              'Não foi possível abrir o roadmap.\n$erro',
              textAlign: TextAlign.center,
            ),
          ),
        );
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Lateral(destino),
          Expanded(child: tela),
        ],
      ),
    );
  }
}

class _Lateral extends ConsumerWidget {
  const _Lateral(this.destino);

  final Destino destino;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget link(String texto, Destino alvo, {required bool ativo}) => Semantics(
      selected: ativo,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(44),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          foregroundColor: ativo ? Cores.verdeEscuro : Cores.texto,
          backgroundColor: ativo ? Cores.cartao : null,
          side: ativo ? const BorderSide(color: Cores.borda) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => ref.read(navegacaoProvider.notifier).ir(alvo),
        child: Text(
          texto,
          style: TextStyle(
            fontWeight: ativo ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );

    return Container(
      width: 232,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: const BoxDecoration(
        color: Cores.lateral,
        border: Border(right: BorderSide(color: Cores.borda)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 20),
            child: Text(
              'StudyBuddy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          link('Semana', const VerSemana(), ativo: destino is VerSemana),
          link('Roadmap', const VerRoadmap(), ativo: destino is VerRoadmap),
          link(
            'Objetivos',
            const VerObjetivos(),
            ativo: destino is VerObjetivos || destino is VerObjetivo,
          ),
          link('Retomar', const VerRetomar(), ativo: destino is VerRetomar),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Cores.fundo,
              border: Border.all(color: Cores.borda),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Sem sequência para manter. Pausas fazem parte do caminho, e o '
              'roadmap espera por você.',
              style: Textos.suave,
            ),
          ),
        ],
      ),
    );
  }
}

class _TelaRetomar extends StatelessWidget {
  const _TelaRetomar(this.vazia, this.cartoes);

  final bool vazia;
  final List<Widget> cartoes;

  @override
  Widget build(BuildContext context) => Pagina(
    filhos: [
      Cabecalho(
        'Retomar quando quiser',
        texto: vazia
            ? 'Nada em pausa agora.'
            : 'O que está em pausa, com o progresso guardado.',
      ),
      ...cartoes,
    ],
  );
}
