import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ajuda/tela_ajuda.dart';
import 'componentes.dart';
import 'dialogos.dart';
import 'estado/atualizacao.dart';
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
            VerAjuda() => const TelaAjuda(),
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
    final emPausa = ref.watch(planejamentoProvider).value?.retomar.length ?? 0;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, espaco) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Lateral(
              destino,
              emPausa: emPausa,
              compacta: espaco.maxWidth < larguraDaLateralCompleta,
            ),
            Expanded(child: tela),
          ],
        ),
      ),
    );
  }
}

/// Abaixo disso o menu lateral mostra só os ícones.
const larguraDaLateralCompleta = 900.0;

class _Lateral extends ConsumerWidget {
  const _Lateral(this.destino, {required this.emPausa, required this.compacta});

  final Destino destino;
  final int emPausa;
  final bool compacta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navegacao = ref.read(navegacaoProvider.notifier);
    final links = [
      (
        'Semana',
        Icons.calendar_today_outlined,
        const VerSemana(),
        destino is VerSemana,
        0,
      ),
      (
        'Roadmap',
        Icons.account_tree_outlined,
        const VerRoadmap(),
        destino is VerRoadmap,
        0,
      ),
      (
        'Objetivos',
        Icons.flag_outlined,
        const VerObjetivos(),
        destino is VerObjetivos || destino is VerObjetivo,
        0,
      ),
      (
        'Retomar',
        Icons.pause_circle_outline,
        const VerRetomar(),
        destino is VerRetomar,
        emPausa,
      ),
    ];
    const marca = DecoratedBox(
      decoration: BoxDecoration(
        color: Cores.verde,
        borderRadius: BorderRadius.all(Radius.circular(9)),
      ),
      child: SizedBox.square(
        dimension: 32,
        child: Icon(Icons.menu_book_outlined, size: 18, color: Colors.white),
      ),
    );

    Widget link(
      String texto,
      IconData icone,
      Destino alvo, {
      required bool ativo,
      int contagem = 0,
    }) {
      final cor = ativo ? Cores.textoAtivo : Cores.textoMedio;
      final estilo = TextButton.styleFrom(
        foregroundColor: cor,
        backgroundColor: compacta ? null : (ativo ? Cores.verdeClaro : null),
        minimumSize: compacta ? const Size(72, 56) : const Size.fromHeight(44),
        padding: compacta
            ? const EdgeInsets.symmetric(vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 16),
        alignment: compacta ? Alignment.center : Alignment.centerLeft,
        shape: compacta
            ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            : const StadiumBorder(),
      );
      final rotulo = Text(
        texto,
        style: TextStyle(
          fontSize: compacta ? 12 : 14,
          fontWeight: ativo ? FontWeight.w600 : FontWeight.w400,
          color: compacta ? Cores.texto : cor,
        ),
      );
      return Semantics(
        selected: ativo,
        child: TextButton(
          style: estilo,
          onPressed: () => navegacao.ir(alvo),
          child: compacta
              ? Column(
                  spacing: 4,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 56,
                      height: 32,
                      decoration: ShapeDecoration(
                        color: ativo ? Cores.verdeClaro : null,
                        shape: const StadiumBorder(),
                      ),
                      child: Icon(icone, size: 20, color: cor),
                    ),
                    rotulo,
                  ],
                )
              : Row(
                  spacing: 12,
                  children: [
                    Icon(icone, size: 20, color: cor),
                    Expanded(child: rotulo),
                    if (contagem > 0)
                      Text('$contagem', style: const TextStyle(fontSize: 12)),
                  ],
                ),
        ),
      );
    }

    final ajuda = compacta
        ? IconButton(
            tooltip: 'Como usar',
            isSelected: destino is VerAjuda,
            onPressed: () => navegacao.ir(const VerAjuda()),
            icon: const Icon(Icons.help_outline),
          )
        : link(
            'Como usar',
            Icons.help_outline,
            const VerAjuda(),
            ativo: destino is VerAjuda,
          );

    return Container(
      width: compacta ? 88 : 220,
      padding: EdgeInsets.symmetric(
        horizontal: compacta ? 8 : 12,
        vertical: 20,
      ),
      decoration: const BoxDecoration(
        color: Cores.lateral,
        border: Border(right: BorderSide(color: Cores.borda)),
      ),
      // Rola quando a janela é baixa demais para o menu inteiro.
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: compacta
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              spacing: compacta ? 8 : 4,
              children: [
                Padding(
                  padding: compacta
                      ? const EdgeInsets.only(bottom: 12)
                      : const EdgeInsets.fromLTRB(12, 4, 12, 20),
                  child: compacta
                      ? const Tooltip(message: 'StudyBuddy', child: marca)
                      : const Row(
                          spacing: 10,
                          children: [
                            marca,
                            Text(
                              'StudyBuddy',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
                for (final (texto, icone, alvo, ativo, contagem) in links)
                  link(texto, icone, alvo, ativo: ativo, contagem: contagem),
                const Spacer(),
                ajuda,
                _Versao(compacta: compacta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Versão instalada e o que há de novo nos Releases.
class _Versao extends ConsumerWidget {
  const _Versao({required this.compacta});

  /// No menu estreito, só aparece quando há versão nova.
  final bool compacta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final versao = ref.watch(versaoDoAppProvider);
    final estado = ref.watch(atualizacaoProvider);
    final acoes = ref.read(atualizacaoProvider.notifier);
    if (compacta) {
      return switch (estado) {
        Disponivel(:final lancamento) => IconButton.filled(
          tooltip: 'Atualizar para a versão ${lancamento.versao}',
          onPressed: () => acoes.instalar(lancamento),
          icon: const Icon(Icons.system_update_alt),
        ),
        Instalando() => const SizedBox(
          width: 48,
          child: LinearProgressIndicator(),
        ),
        _ => const SizedBox.shrink(),
      };
    }
    if (versao == null) {
      return const Padding(
        padding: EdgeInsets.only(left: 16, top: 4),
        child: Text('Versão de desenvolvimento', style: Textos.legenda),
      );
    }

    Widget verificar({String rotulo = 'Verificar atualizações'}) => TextButton(
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        foregroundColor: Cores.verde,
      ),
      onPressed: estado is Verificando ? null : acoes.verificar,
      child: Text(rotulo),
    );
    Widget texto(String t, {TextStyle estilo = Textos.legenda}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(t, style: estilo),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        texto('Versão $versao'),
        ...switch (estado) {
          SemVersao() || Parado() => [verificar()],
          Verificando() => [verificar(rotulo: 'Verificando…')],
          EmDia() => [texto('Você está na versão mais recente.'), verificar()],
          Disponivel(:final lancamento) => [
            texto(
              'Versão ${lancamento.versao} disponível',
              estilo: Textos.forte,
            ),
            FilledButton(
              onPressed: () => acoes.instalar(lancamento),
              child: const Text('Atualizar'),
            ),
          ],
          Instalando(:final lancamento) => [
            texto('Baixando a versão ${lancamento.versao}…'),
            const LinearProgressIndicator(),
          ],
          Falhou(:final mensagem, :final lancamento) => [
            texto(mensagem),
            if (lancamento == null)
              verificar(rotulo: 'Tentar de novo')
            else
              FilledButton(
                onPressed: () => acoes.instalar(lancamento),
                child: const Text('Tentar de novo'),
              ),
          ],
        },
      ],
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
