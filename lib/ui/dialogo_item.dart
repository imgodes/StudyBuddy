import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'estado/acoes.dart';
import 'estado/providers.dart';
import 'textos.dart';

/// Pede um título. Devolve nulo se a pessoa desistir.
Future<String?> pedirTitulo(
  BuildContext context, {
  required String titulo,
  String dica = 'Título',
}) async {
  final dados = await _abrir(
    context,
    _DialogoItem(cabecalho: titulo, dica: dica, confirmar: 'Adicionar'),
  );
  return dados?.titulo;
}

/// Pede tipo e título de uma fonte nova e a cria no objetivo.
Future<Item?> criarFonte(
  BuildContext context,
  WidgetRef ref,
  int objetivo, {
  TipoFonte tipo = TipoFonte.curso,
}) async {
  final acoes = ref.read(acoesProvider);
  final dados = await _abrir(
    context,
    _DialogoItem(
      cabecalho: 'Adicionar fonte',
      confirmar: 'Adicionar',
      tipo: tipo,
    ),
  );
  return dados == null
      ? null
      : acoes.criarFonte(objetivo, dados.tipo!, dados.titulo);
}

Future<void> editarItem(BuildContext context, WidgetRef ref, Item item) async {
  final acoes = ref.read(acoesProvider);
  final dados = await _abrir(
    context,
    _DialogoItem(
      cabecalho: 'Editar ${nomeDoItem(item)}',
      confirmar: 'Salvar',
      tituloInicial: item.titulo,
      notaInicial: item.nota,
      linksIniciais: item.links,
      tipo: item.tipoFonte,
      comNota: item.nivel == Nivel.fonte || item.nivel == Nivel.modulo,
      comLinks: item.nivel == Nivel.fonte || item.nivel == Nivel.modulo,
    ),
  );
  if (dados != null) await acoes.editar(item.id, dados);
}

/// Pede título e nota de uma etapa da sequência, nova ou já existente.
Future<({String titulo, String? nota})?> pedirEtapa(
  BuildContext context, {
  Etapa? etapa,
}) async {
  final dados = await _abrir(
    context,
    _DialogoItem(
      cabecalho: etapa == null ? 'Nova etapa' : 'Editar etapa',
      confirmar: etapa == null ? 'Criar' : 'Salvar',
      tituloInicial: etapa?.titulo,
      notaInicial: etapa?.nota,
      comNota: true,
    ),
  );
  return dados == null ? null : (titulo: dados.titulo, nota: dados.nota);
}

/// Diz o que mais some antes de excluir. Devolve se excluiu.
Future<bool> excluirItem(
  BuildContext context,
  WidgetRef ref,
  Item item,
  Roadmap roadmap,
) async {
  final acoes = ref.read(acoesProvider);
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Excluir "${item.titulo}"?'),
      content: SizedBox(
        width: 400,
        child: Text(
          [
            ?textoDaExclusao(roadmap, item.id),
            'Não dá para desfazer.',
          ].join(' '),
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
  if (confirmado != true) return false;
  await acoes.excluir(item.id);
  return true;
}

Future<DadosDoItem?> _abrir(BuildContext context, _DialogoItem dialogo) =>
    showDialog<DadosDoItem>(context: context, builder: (_) => dialogo);

class _DialogoItem extends StatefulWidget {
  const _DialogoItem({
    required this.cabecalho,
    required this.confirmar,
    this.dica = 'Título',
    this.tituloInicial,
    this.notaInicial,
    this.linksIniciais = const [],
    this.tipo,
    this.comNota = false,
    this.comLinks = false,
  });

  final String cabecalho;
  final String confirmar;
  final String dica;

  /// Nulo ao criar.
  final String? tituloInicial;
  final String? notaInicial;
  final List<String> linksIniciais;

  /// Tipo inicial. Só fontes têm.
  final TipoFonte? tipo;

  /// Mostram a nota e os links, sempre opcionais.
  final bool comNota;
  final bool comLinks;

  @override
  State<_DialogoItem> createState() => _DialogoItemState();
}

class _DialogoItemState extends State<_DialogoItem> {
  late final _titulo = TextEditingController(text: widget.tituloInicial);
  late final _nota = TextEditingController(text: widget.notaInicial);
  late final _links = TextEditingController(
    text: widget.linksIniciais.join('\n'),
  );
  late TipoFonte? _tipo = widget.tipo;

  @override
  void dispose() {
    _titulo.dispose();
    _nota.dispose();
    _links.dispose();
    super.dispose();
  }

  void _confirmar() {
    final titulo = _titulo.text.trim();
    if (titulo.isEmpty) return;
    final nota = _nota.text.trim();
    Navigator.pop<DadosDoItem>(context, (
      titulo: titulo,
      tipo: _tipo,
      nota: nota.isEmpty ? null : nota,
      links: [
        for (final linha in _links.text.split('\n'))
          if (linha.trim().isNotEmpty) linha.trim(),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.cabecalho),
    scrollable: true,
    content: SizedBox(
      width: 440,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          TextField(
            controller: _titulo,
            autofocus: true,
            decoration: InputDecoration(labelText: widget.dica),
            onSubmitted: (_) => _confirmar(),
          ),
          if (_tipo case final tipo?)
            SegmentedButton<TipoFonte>(
              showSelectedIcon: false,
              segments: [
                for (final t in TipoFonte.values)
                  ButtonSegment(value: t, label: Text(t.rotulo)),
              ],
              selected: {tipo},
              onSelectionChanged: (novo) => setState(() => _tipo = novo.single),
            ),
          if (widget.comNota)
            TextField(
              controller: _nota,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
            ),
          if (widget.comLinks)
            TextField(
              controller: _links,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Links, um por linha (opcional)',
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      ValueListenableBuilder(
        valueListenable: _titulo,
        builder: (_, valor, _) => FilledButton(
          onPressed: valor.text.trim().isEmpty ? null : _confirmar,
          child: Text(widget.confirmar),
        ),
      ),
    ],
  );
}

/// Três pontos com editar e excluir, e o que mais couber em [antes].
class MenuEditar extends ConsumerWidget {
  const MenuEditar({
    super.key,
    required this.item,
    required this.roadmap,
    this.antes = const [],
    this.aoExcluir,
  });

  final Item item;
  final Roadmap roadmap;
  final List<(String, VoidCallback)> antes;
  final VoidCallback? aoExcluir;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      PopupMenuButton<VoidCallback>(
        tooltip: 'Editar ou excluir ${item.titulo}',
        icon: const Icon(Icons.more_horiz),
        iconSize: 18,
        onSelected: (acao) => acao(),
        itemBuilder: (_) => [
          for (final (texto, acao) in antes)
            PopupMenuItem(value: acao, child: Text(texto)),
          ...opcoesDeEdicao(context, ref, item, roadmap, aoExcluir: aoExcluir),
        ],
      );
}

List<PopupMenuEntry<VoidCallback>> opcoesDeEdicao(
  BuildContext context,
  WidgetRef ref,
  Item item,
  Roadmap roadmap, {
  VoidCallback? aoExcluir,
}) => [
  PopupMenuItem(
    value: () => editarItem(context, ref, item),
    child: const Text('Editar'),
  ),
  PopupMenuItem(
    value: () async {
      if (await excluirItem(context, ref, item, roadmap)) aoExcluir?.call();
    },
    child: const Text('Excluir'),
  ),
];
