import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogo_item.dart';
import '../estado/navegacao.dart';
import '../tema.dart';
import '../textos.dart';
import 'cartao_fonte.dart';
import 'painel_requisitos.dart';

class TelaObjetivo extends ConsumerStatefulWidget {
  const TelaObjetivo(
    this.planejamento, {
    super.key,
    required this.id,
    this.fonteInicial,
  });

  final Planejamento planejamento;
  final int id;
  final int? fonteInicial;

  @override
  ConsumerState<TelaObjetivo> createState() => _TelaObjetivoState();
}

class _TelaObjetivoState extends ConsumerState<TelaObjetivo> {
  late int? _selecionada = widget.fonteInicial;
  final _chaveInicial = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.fonteInicial == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final alvo = _chaveInicial.currentContext;
      if (alvo != null) Scrollable.ensureVisible(alvo, alignment: 0.1);
    });
  }

  Future<void> _adicionar(TipoFonte tipo) async {
    final fonte = await criarFonte(context, ref, widget.id, tipo: tipo);
    if (fonte == null) return;
    if (mounted) setState(() => _selecionada = fonte.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.planejamento;
    final roadmap = p.roadmap;
    final objetivo = roadmap.item(widget.id);
    final fontes = roadmap.filhos(widget.id);
    final selecionada =
        fontes.where((f) => f.id == _selecionada).firstOrNull ??
        fontes
            .where((f) => roadmap.estado(f.id) == Estado.emAndamento)
            .firstOrNull ??
        fontes.firstOrNull;
    final progresso = roadmap.progresso(widget.id);
    final navegacao = ref.read(navegacaoProvider.notifier);
    return Pagina(
      filhos: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: Cores.textoSuave,
              ),
              onPressed: () => navegacao.ir(const VerObjetivos()),
              child: Text(
                'Objetivos › ${objetivo.titulo}',
                style: Textos.pequeno,
              ),
            ),
            Row(
              spacing: 8,
              children: [
                Flexible(child: Cabecalho(objetivo.titulo)),
                MenuEditar(
                  item: objetivo,
                  roadmap: roadmap,
                  aoExcluir: () => navegacao.ir(const VerObjetivos()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(child: BarraDeProgresso(progresso)),
                  Text(
                    '${porcentagem(progresso)} do objetivo',
                    style: Textos.pequeno,
                  ),
                ],
              ),
            ),
          ],
        ),
        DuasColunas(
          principal: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              for (final fonte in fontes)
                KeyedSubtree(
                  key: fonte.id == widget.fonteInicial
                      ? _chaveInicial
                      : ValueKey(fonte.id),
                  child: CartaoFonte(
                    fonte,
                    p,
                    selecionada: fonte.id == selecionada?.id,
                    aoSelecionar: () => setState(() => _selecionada = fonte.id),
                  ),
                ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('Adicionar fonte:', style: Textos.forte),
                  for (final tipo in TipoFonte.values)
                    BotaoTracejado(
                      tipo.rotulo,
                      aoClicar: () => _adicionar(tipo),
                    ),
                ],
              ),
            ],
          ),
          lado: Column(
            spacing: 16,
            children: [
              if (selecionada != null) PainelRequisitos(selecionada, roadmap),
              const _Ajuda('Tipos de fonte', [
                ('Curso', 'módulos e aulas.'),
                ('Livro', 'capítulos, ou só os dias da semana.'),
                ('Artigo', 'leitura única, com resumo opcional.'),
                (
                  'Projeto',
                  'algo prático que você constrói, como um blog, um lab ou um '
                      'programa, dividido em marcos.',
                ),
              ]),
              const _Ajuda(
                'Quanto detalhe você quer?',
                [
                  ('Só a fonte', 'os dias da semana para se dedicar.'),
                  (
                    'Com módulos',
                    'acompanha etapa por etapa, ou tarefas como resumo e post.',
                  ),
                  (
                    'Com microtasks',
                    'aula a aula, para quem gosta de ver o detalhe.',
                  ),
                ],
                texto:
                    'Cada fonte tem o nível que você escolher. Nada é '
                    'obrigatório.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Ajuda extends StatelessWidget {
  const _Ajuda(this.titulo, this.linhas, {this.texto});

  final String titulo;
  final String? texto;
  final List<(String, String)> linhas;

  @override
  Widget build(BuildContext context) => Cartao(
    filhos: [
      Text(titulo, style: Textos.forte),
      if (texto case final texto?) Text(texto, style: Textos.suave),
      for (final (nome, explicacao) in linhas)
        Text.rich(
          style: Textos.pequeno,
          TextSpan(
            children: [
              TextSpan(text: '$nome: ', style: Textos.forte),
              TextSpan(text: explicacao),
            ],
          ),
        ),
    ],
  );
}
