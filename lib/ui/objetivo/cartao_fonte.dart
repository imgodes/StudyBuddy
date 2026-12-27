import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogo_item.dart';
import '../dialogos.dart';
import '../estado/providers.dart';
import '../tema.dart';
import '../textos.dart';

/// Uma fonte com os seus módulos e microtasks.
class CartaoFonte extends ConsumerStatefulWidget {
  const CartaoFonte(
    this.fonte,
    this.planejamento, {
    super.key,
    required this.selecionada,
    required this.aoAlternar,
  });

  final Item fonte;
  final Planejamento planejamento;
  final bool selecionada;
  final VoidCallback aoAlternar;

  @override
  ConsumerState<CartaoFonte> createState() => _CartaoFonteState();
}

class _CartaoFonteState extends ConsumerState<CartaoFonte> {
  bool _mostrarConcluidos = false;

  Roadmap get _roadmap => widget.planejamento.roadmap;

  String get _descricao {
    final fonte = widget.fonte;
    if (textoDaContagem(_roadmap, fonte.id) case final contagem?) {
      return '$contagem, ${porcentagem(_roadmap.progresso(fonte.id))}.';
    }
    final progresso = _roadmap.progresso(fonte.id);
    if (progresso > 0 && progresso < 1) return porcentagem(progresso);
    return switch (fonte.tipoFonte!) {
      TipoFonte.artigo => 'Leitura única, com resumo opcional.',
      TipoFonte.projeto => 'Algo que você constrói, dividido em marcos.',
      TipoFonte.curso || TipoFonte.livro =>
        'Simples: só os dias da semana, sem '
            '${nomeDosFilhos(fonte).$2}.',
    };
  }

  /// Uma linha para a fonte fechada: contagem, ou o que falta para liberar.
  String get _resumo {
    final fonte = widget.fonte;
    final pendentes = _roadmap.requisitosPendentes(fonte.id);
    if (pendentes.isNotEmpty) {
      return 'Falta concluir: ${pendentes.map((i) => i.titulo).join(', ')}';
    }
    return textoDaContagem(_roadmap, fonte.id) ??
        porcentagem(_roadmap.progresso(fonte.id));
  }

  Future<void> _adicionarModulo() async {
    final titulo = await pedirTitulo(
      context,
      titulo: 'Adicionar ${nomeDosFilhos(widget.fonte).$1}',
      dica: 'Título',
    );
    if (titulo == null) return;
    await ref.read(acoesProvider).criarModulo(widget.fonte.id, titulo);
  }

  @override
  Widget build(BuildContext context) {
    final fonte = widget.fonte;
    final modulos = _roadmap.filhos(fonte.id);
    bool concluido(Item i) => _roadmap.status(i.id) == Status.concluido;
    final prontos = modulos.where(concluido).length;
    final (um, varios) = nomeDosFilhos(fonte);
    final adicionar = OutlinedButton(
      onPressed: _adicionarModulo,
      child: Text('Adicionar $um'),
    );
    final cabecalho = Row(
      spacing: 12,
      children: [
        EtiquetaDeTipo(fonte.tipoFonte!),
        Expanded(
          child: Text(
            fonte.titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        _Etiquetas(fonte, widget.planejamento),
        Icon(
          widget.selecionada ? Icons.expand_less : Icons.expand_more,
          color: Cores.textoMedio,
        ),
      ],
    );
    // Só a fonte escolhida abre; as outras mostram uma linha só.
    if (!widget.selecionada) {
      return Material(
        color: Cores.cartao,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Cores.borda),
        ),
        child: InkWell(
          onTap: widget.aoAlternar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                cabecalho,
                Text(_resumo, style: Textos.legenda),
              ],
            ),
          ),
        ),
      );
    }
    // Só o cabeçalho recolhe: um clique perdido nos módulos não fecha nada.
    return Cartao(
      selecionado: true,
      filhos: [
        Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: widget.aoAlternar, child: cabecalho),
        ),
        if (modulos.isNotEmpty)
          Text(_descricao, style: Textos.suave)
        else
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  concluido(fonte) ? '' : _descricao,
                  style: Textos.suave,
                ),
              ),
              adicionar,
            ],
          ),
        if (_NotaELinks.tem(fonte)) _NotaELinks(fonte),
        // Concluídos ficam recolhidos para não encher a tela.
        if (prontos > 0)
          TextButton(
            onPressed: () =>
                setState(() => _mostrarConcluidos = !_mostrarConcluidos),
            child: Text(
              '${quantidade(prontos, '$um concluído', '$varios concluídos')}. '
              '${_mostrarConcluidos ? 'Recolher' : 'Mostrar'}',
            ),
          ),
        for (final modulo in modulos)
          if (_mostrarConcluidos || !concluido(modulo))
            _Modulo(modulo, widget.planejamento),
        if (modulos.isNotEmpty) adicionar,
      ],
    );
  }
}

/// Dia nesta semana, se houver, e estado com o menu do item.
class _Etiquetas extends StatelessWidget {
  const _Etiquetas(this.item, this.planejamento);

  final Item item;
  final Planejamento planejamento;

  @override
  Widget build(BuildContext context) {
    final estado = planejamento.roadmap.estado(item.id);
    final naSemana = planejamento
        .itensDa(planejamento.atual)
        .any((i) => i.item.id == item.id);
    return Wrap(
      spacing: 8,
      children: [
        if (naSemana) Etiqueta(textoDosDias(item.dias) ?? 'Nesta semana'),
        MenuDoItem(
          item: item,
          roadmap: planejamento.roadmap,
          semana: planejamento.atual,
          etiqueta: Etiqueta.estado(estado, menu: true),
        ),
      ],
    );
  }
}

class _Modulo extends ConsumerWidget {
  const _Modulo(this.modulo, this.planejamento);

  final Item modulo;
  final Planejamento planejamento;

  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final titulo = await pedirTitulo(
      context,
      titulo: 'Adicionar microtask',
      dica: 'Título',
    );
    if (titulo == null) return;
    await ref.read(acoesProvider).criarMicrotask(modulo.id, titulo);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = planejamento.roadmap;
    final microtasks = roadmap.filhos(modulo.id);
    final emAndamento = roadmap.estado(modulo.id) == Estado.emAndamento;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: emAndamento ? null : Cores.realce,
        border: emAndamento ? Border.all(color: Cores.verde, width: 2) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: microtasks.isEmpty
                    ? _Marcavel(modulo)
                    : Text(modulo.titulo, style: Textos.forte),
              ),
              _Etiquetas(modulo, planejamento),
              IconButton(
                tooltip: 'Adicionar microtask em ${modulo.titulo}',
                iconSize: 18,
                color: Cores.textoSuave,
                icon: const Icon(Icons.add),
                onPressed: () => _adicionar(context, ref),
              ),
            ],
          ),
          if (_NotaELinks.tem(modulo)) _NotaELinks(modulo),
          if (textoDaContagem(roadmap, modulo.id) case final contagem?)
            Text(contagem, style: Textos.suave),
          for (final microtask in microtasks)
            Row(
              children: [
                Expanded(child: _Marcavel(microtask)),
                MenuEditar(item: microtask, roadmap: roadmap),
              ],
            ),
        ],
      ),
    );
  }
}

/// Texto livre do item. Os links podem ser selecionados e copiados.
class _NotaELinks extends StatelessWidget {
  const _NotaELinks(this.item);

  static bool tem(Item item) => item.nota != null || item.links.isNotEmpty;

  final Item item;

  @override
  Widget build(BuildContext context) => SelectableText(
    [?item.nota, ...item.links].join('\n'),
    style: Textos.pequeno,
  );
}

/// Item sem filhos, concluído com um clique na linha.
class _Marcavel extends ConsumerWidget {
  const _Marcavel(this.item);

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concluido = item.status == Status.concluido;
    void marcar(bool valor) => ref
        .read(acoesProvider)
        .marcarStatus(item.id, valor ? Status.concluido : Status.naoIniciado);
    return MergeSemantics(
      child: InkWell(
        onTap: () => marcar(!concluido),
        child: Row(
          spacing: 8,
          children: [
            Checkbox(
              value: concluido,
              activeColor: Cores.verde,
              visualDensity: VisualDensity.compact,
              onChanged: (valor) => marcar(valor ?? false),
            ),
            Expanded(child: Text(item.titulo)),
          ],
        ),
      ),
    );
  }
}
