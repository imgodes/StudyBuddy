import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogo_item.dart';
import '../dialogos.dart';
import '../estado/navegacao.dart';
import '../estado/providers.dart';
import '../importar_markdown.dart';
import '../objetivo/painel_requisitos.dart';
import '../tema.dart';
import '../textos.dart';
import 'layout_roadmap.dart';
import 'pintor_ligacoes.dart';

class TelaRoadmap extends ConsumerStatefulWidget {
  const TelaRoadmap(this.planejamento, {super.key});

  final Planejamento planejamento;

  @override
  ConsumerState<TelaRoadmap> createState() => _TelaRoadmapState();
}

class _TelaRoadmapState extends ConsumerState<TelaRoadmap> {
  final _horizontal = ScrollController();
  final _vertical = ScrollController();
  int? _selecionado;

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    super.dispose();
  }

  Future<void> _novoCampo() async {
    final acoes = ref.read(acoesProvider);
    final titulo = await pedirTitulo(
      context,
      titulo: 'Novo campo de estudo',
      dica: 'O que você quer alcançar?',
    );
    if (titulo == null) return;
    await acoes.criarObjetivo(titulo);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.planejamento;
    final layout = LayoutRoadmap(p.roadmap);
    final selecionado =
        layout.nos[_selecionado]?.item ??
        layout.nos.values
            .map((n) => n.item)
            .where((i) => p.roadmap.estado(i.id) == Estado.emAndamento)
            .firstOrNull;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 16,
            children: [
              Expanded(
                child: Cabecalho(
                  'Roadmap',
                  texto:
                      'Todos os seus campos de estudo e quanto você avançou: '
                      '${porcentagem(p.roadmap.progressoGeral)}. Um novo campo '
                      'entra aqui sem bagunçar o resto.',
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => importarMarkdown(context),
                    child: const Text('Importar Markdown'),
                  ),
                  BotaoTracejado(
                    '+ Novo campo de estudo',
                    aoClicar: _novoCampo,
                  ),
                ],
              ),
            ],
          ),
          Expanded(
            child: Scrollbar(
              controller: _vertical,
              child: SingleChildScrollView(
                controller: _vertical,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    const _Legenda(),
                    if (p.roadmap.objetivos.isEmpty)
                      const Text(
                        'Nenhum campo ainda. Crie o primeiro quando quiser.',
                      ),
                    Scrollbar(
                      controller: _horizontal,
                      child: SingleChildScrollView(
                        controller: _horizontal,
                        scrollDirection: Axis.horizontal,
                        child: _Arvore(
                          layout,
                          p,
                          selecionado: selecionado?.id,
                          aoSelecionar: (id) =>
                              setState(() => _selecionado = id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (selecionado != null) _Detalhe(selecionado, p),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final estado in Estado.values)
        _Moldura(
          estado,
          raio: 999,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(estado.rotulo, style: Textos.pequeno),
        ),
      const Text(
        'Seta: requisito. Linha tracejada: relacionado, pode ser feito a '
        'qualquer momento.',
        style: Textos.pequeno,
      ),
    ],
  );
}

/// Fundo e contorno de cada estado.
class _Moldura extends StatelessWidget {
  const _Moldura(
    this.estado, {
    required this.raio,
    required this.padding,
    required this.child,
  });

  final Estado estado;
  final double raio;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (fundo, borda, espessura) = switch (estado) {
      Estado.concluido => (Cores.verdeClaro, Cores.verde, 1.0),
      Estado.emAndamento => (Cores.cartao, Cores.verde, 2.0),
      Estado.emPausa => (Cores.pausa, Cores.bordaPausa, 1.0),
      Estado.disponivel => (Cores.cartao, Cores.bordaForte, 1.0),
      Estado.bloqueado => (Cores.bloqueado, Cores.bordaBloqueado, 0.0),
    };
    final conteudo = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fundo,
        border: espessura == 0
            ? null
            : Border.all(color: borda, width: espessura),
        borderRadius: BorderRadius.circular(raio),
      ),
      child: child,
    );
    return estado == Estado.bloqueado
        ? Tracejado(cor: borda, raio: raio, child: conteudo)
        : conteudo;
  }
}

class _Arvore extends ConsumerWidget {
  const _Arvore(
    this.layout,
    this.planejamento, {
    required this.selecionado,
    required this.aoSelecionar,
  });

  final LayoutRoadmap layout;
  final Planejamento planejamento;
  final int? selecionado;
  final ValueChanged<int> aoSelecionar;

  Future<void> _adicionarFonte(
    BuildContext context,
    WidgetRef ref,
    int objetivo,
  ) async {
    final fonte = await criarFonte(context, ref, objetivo);
    if (fonte != null) aoSelecionar(fonte.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estilo = DefaultTextStyle.of(context).style
        .copyWith(fontSize: 13, color: Cores.textoMedio);
    return SizedBox.fromSize(
      size: layout.tamanho,
      child: CustomPaint(
        painter: PintorLigacoes(layout, estiloTexto: estilo),
        child: Stack(
          children: [
            for (final trilha in layout.trilhas)
              Positioned(
                left: 16,
                top: trilha.area.top + 2,
                height: 36,
                child: Row(
                  children: [
                    Text(
                      '${trilha.objetivo.titulo}, '
                      '${porcentagem(planejamento.roadmap.progresso(trilha.objetivo.id))}',
                      style: estilo.copyWith(fontWeight: FontWeight.w600),
                    ),
                    MenuEditar(
                      item: trilha.objetivo,
                      roadmap: planejamento.roadmap,
                      antes: [
                        (
                          'Adicionar fonte',
                          () =>
                              _adicionarFonte(context, ref, trilha.objetivo.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            for (final no in layout.nos.values)
              Positioned.fromRect(
                rect: no.area,
                child: _CartaoDoNo(
                  no.item,
                  planejamento,
                  selecionado: no.item.id == selecionado,
                  aoClicar: () => aoSelecionar(no.item.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CartaoDoNo extends StatelessWidget {
  const _CartaoDoNo(
    this.item,
    this.planejamento, {
    required this.selecionado,
    required this.aoClicar,
  });

  final Item item;
  final Planejamento planejamento;
  final bool selecionado;
  final VoidCallback aoClicar;

  String _texto(Estado estado) {
    final roadmap = planejamento.roadmap;
    switch (estado) {
      case Estado.emAndamento:
        final (:concluidos, :total) = roadmap.contagem(item.id);
        final manual = roadmap.progresso(item.id);
        if (total > 0) return 'Em andamento, $concluidos de $total';
        return manual > 0
            ? 'Em andamento, ${porcentagem(manual)}'
            : 'Em andamento';
      case Estado.bloqueado:
        final pendentes = roadmap.requisitosPendentes(item.id);
        final resto = pendentes.length > 1 ? ' e mais' : '';
        return 'Aguarda ${pendentes.first.titulo}$resto';
      case Estado.emPausa:
        final texto = textoDaPausa(planejamento.semanasParado(item.id));
        return texto[0].toUpperCase() + texto.substring(1);
      case Estado.concluido || Estado.disponivel:
        return estado.rotulo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = planejamento.roadmap.estado(item.id);
    return Semantics(
      button: true,
      selected: selecionado,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: selecionado
              ? const [BoxShadow(color: Cores.bordaForte, spreadRadius: 3)]
              : null,
        ),
        child: _Moldura(
          estado,
          raio: 10,
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: aoClicar,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titulo,
                      style: Textos.forte,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _texto(estado),
                      style: Textos.pequeno.copyWith(
                        color: estado == Estado.emPausa
                            ? Cores.textoPausa
                            : Cores.textoMedio,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Detalhe extends ConsumerWidget {
  const _Detalhe(this.item, this.planejamento);

  final Item item;
  final Planejamento planejamento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = planejamento.roadmap;
    final estado = roadmap.estado(item.id);
    String nomes(List<Item> itens) => itens.map((i) => i.titulo).join(', ');
    final pendentes = roadmap.requisitosPendentes(item.id);
    final depois = roadmap.dependentes(item.id);
    final relacionados = roadmap.relacionados(item.id);
    final contagem = textoDaContagem(roadmap, item.id);
    final texto = [
      '${item.tipoFonte!.rotulo}.',
      if (estado == Estado.bloqueado) 'Aguarda ${nomes(pendentes)}.',
      if (depois.isNotEmpty) 'Requisito de ${nomes(depois)}.',
      if (relacionados.isNotEmpty) 'Relacionado a ${nomes(relacionados)}.',
      if (contagem != null) '$contagem concluídos.',
    ].join(' ');
    final naSemana = planejamento
        .itensDa(planejamento.atual)
        .any((i) => i.item.id == item.id);
    final descricao = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(item.titulo, style: Textos.forte),
        Text(texto, style: Textos.suave),
      ],
    );
    final botoes = Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        MenuDoItem(
          item: item,
          roadmap: roadmap,
          semana: planejamento.atual,
          etiqueta: Etiqueta.estado(estado, menu: true),
        ),
        OutlinedButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _DialogoLigacoes(item.id),
          ),
          child: const Text('Ligações'),
        ),
        OutlinedButton(
          onPressed: () => ref
              .read(navegacaoProvider.notifier)
              .ir(VerObjetivo(item.paiId!, fonte: item.id)),
          child: const Text('Abrir'),
        ),
        if (estado != Estado.concluido)
          FilledButton(
            onPressed: naSemana
                ? null
                : () => planejarItem(context, ref, item, planejamento.atual),
            child: Text(
              naSemana ? 'Já está nesta semana' : 'Planejar para esta semana',
            ),
          ),
      ],
    );
    return Cartao(
      filhos: [
        LayoutBuilder(
          builder: (context, espaco) => espaco.maxWidth >= 880
              ? Row(
                  spacing: 16,
                  children: [
                    Expanded(child: descricao),
                    botoes,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [descricao, botoes],
                ),
        ),
      ],
    );
  }
}

/// Cria e desfaz ligações sem sair do roadmap.
class _DialogoLigacoes extends ConsumerWidget {
  const _DialogoLigacoes(this.id);

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = ref.watch(roadmapProvider).value;
    return AlertDialog(
      scrollable: true,
      content: SizedBox(
        width: 440,
        child: roadmap != null && roadmap.contem(id)
            ? PainelRequisitos(roadmap.item(id), roadmap)
            : null,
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
