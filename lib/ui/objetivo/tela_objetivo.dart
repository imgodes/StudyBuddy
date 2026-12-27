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
import 'sequencia.dart';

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
  /// Fonte aberta. Sem escolha, a que está em andamento ou a primeira.
  late int? _selecionada = widget.fonteInicial;
  late bool _escolheu = widget.fonteInicial != null;

  void _selecionar(int? id) => setState(() {
    _selecionada = id;
    _escolheu = true;
  });
  final _chaveInicial = GlobalKey();

  /// Quem já montou uma sequência começa por ela.
  late bool _verSequencia =
      widget.fonteInicial == null &&
      widget.planejamento.roadmap.etapasDe(widget.id).isNotEmpty;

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
    if (mounted) _selecionar(fonte.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.planejamento;
    final roadmap = p.roadmap;
    final objetivo = roadmap.item(widget.id);
    final fontes = roadmap.filhos(widget.id);
    final selecionada = _escolheu
        ? fontes.where((f) => f.id == _selecionada).firstOrNull
        : fontes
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
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Fontes')),
            ButtonSegment(value: true, label: Text('Sequência')),
          ],
          selected: {_verSequencia},
          onSelectionChanged: (s) => setState(() => _verSequencia = s.single),
        ),
        if (_verSequencia)
          SequenciaDeEstudos(p, objetivo: objetivo)
        else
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
                      aoAlternar: () => _selecionar(
                        fonte.id == selecionada?.id ? null : fonte.id,
                      ),
                    ),
                  ),
                _AdicionarFonte(aoEscolher: _adicionar),
              ],
            ),
            lado: Column(
              spacing: 16,
              children: [
                if (selecionada != null) PainelRequisitos(selecionada, roadmap),
              ],
            ),
          ),
      ],
    );
  }
}

/// Um botão só, com um menu que explica cada tipo de fonte.
class _AdicionarFonte extends StatelessWidget {
  const _AdicionarFonte({required this.aoEscolher});

  final ValueChanged<TipoFonte> aoEscolher;

  static String _explicacao(TipoFonte tipo) => switch (tipo) {
    TipoFonte.curso => 'Módulos e aulas',
    TipoFonte.livro => 'Capítulos, ou só os dias da semana',
    TipoFonte.artigo => 'Leitura única, com resumo opcional',
    TipoFonte.projeto => 'Algo prático que você constrói, em marcos',
  };

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      for (final tipo in TipoFonte.values)
        MenuItemButton(
          onPressed: () => aoEscolher(tipo),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tipo.rotulo, style: Textos.medio),
                Text(_explicacao(tipo), style: Textos.legenda),
              ],
            ),
          ),
        ),
    ],
    builder: (context, menu, _) => OutlinedButton.icon(
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.expand_more, size: 18),
      label: const Text('Adicionar fonte'),
    ),
  );
}
