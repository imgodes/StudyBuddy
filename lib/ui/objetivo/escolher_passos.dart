import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../tema.dart';
import '../textos.dart';

/// Escolhe vários itens do objetivo para a etapa, na ordem em que entram.
Future<List<int>?> escolherPassos(
  BuildContext context,
  Etapa etapa,
  Roadmap roadmap,
) => showDialog<List<int>>(
  context: context,
  builder: (_) => _EscolherPassos(etapa, roadmap),
);

class _EscolherPassos extends StatefulWidget {
  const _EscolherPassos(this.etapa, this.roadmap);

  final Etapa etapa;
  final Roadmap roadmap;

  @override
  State<_EscolherPassos> createState() => _EscolherPassosState();
}

class _EscolherPassosState extends State<_EscolherPassos> {
  /// Até aqui, as fontes já começam abertas.
  static const _poucasFontes = 3;

  final _escolhidos = <int>[];
  String _busca = '';

  Roadmap get _roadmap => widget.roadmap;

  late final _fontes = _roadmap.filhos(widget.etapa.objetivoId);
  late final _abertas = {
    if (_fontes.length <= _poucasFontes)
      for (final f in _fontes) f.id,
  };
  late final _presentes = {for (final p in widget.etapa.passos) p.itemId};

  /// Título das outras etapas em que cada item já está.
  late final _outrasEtapas = () {
    final onde = <int, List<String>>{};
    for (final etapa in _roadmap.etapasDe(widget.etapa.objetivoId)) {
      if (etapa.id == widget.etapa.id) continue;
      for (final p in etapa.passos) {
        (onde[p.itemId] ??= []).add(etapa.titulo);
      }
    }
    return onde;
  }();

  void _alternar(int id) => setState(
    () =>
        _escolhidos.contains(id) ? _escolhidos.remove(id) : _escolhidos.add(id),
  );

  /// Um item da etapa, ou já escolhido, que contém este ou está nele.
  Item? _conflito(int id) => [..._presentes, ..._escolhidos]
      .where((o) => o != id && _roadmap.umContemOOutro(o, id))
      .map(_roadmap.item)
      .firstOrNull;

  Widget _linha(Item item, {required int recuo, String? titulo}) {
    final escolhido = _escolhidos.contains(item.id);
    final conflito = escolhido ? null : _conflito(item.id);
    final estado = _roadmap.estado(item.id);
    final detalhes = [
      if (item.nivel == Nivel.fonte && recuo == 0) item.tipoFonte!.rotulo,
      if (estado != Estado.disponivel) estado.rotulo,
      if (_outrasEtapas[item.id] case final etapas?)
        'Já está em ${etapas.join(', ')}',
      if (conflito != null)
        '"${conflito.titulo}" já está nesta etapa e cobre o mesmo estudo',
    ].join(' · ');
    return CheckboxListTile(
      key: ValueKey(item.id),
      value: escolhido,
      dense: true,
      activeColor: Cores.verde,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.only(left: recuo * 24.0),
      title: Text(titulo ?? item.titulo, style: Textos.medio),
      subtitle: detalhes.isEmpty ? null : Text(detalhes),
      onChanged: conflito == null ? (_) => _alternar(item.id) : null,
    );
  }

  Widget _cabecalho(Item fonte, {required int itens, required bool aberta}) =>
      Semantics(
        expanded: aberta,
        child: ListTile(
          key: ValueKey('fonte ${fonte.id}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(fonte.titulo, style: Textos.forte),
          subtitle: Text(
            '${fonte.tipoFonte!.rotulo} · '
            '${quantidade(itens, 'item', 'itens')}',
          ),
          trailing: Icon(aberta ? Icons.expand_less : Icons.expand_more),
          onTap: () => setState(
            () => aberta ? _abertas.remove(fonte.id) : _abertas.add(fonte.id),
          ),
        ),
      );

  /// Cada linha só é montada quando aparece: podem ser centenas.
  List<Widget Function()> _linhas() {
    final busca = chaveDeTitulo(_busca);
    bool visivel(Item i) =>
        !_presentes.contains(i.id) &&
        chaveDeTitulo('${origem(_roadmap, i)} ${i.titulo}').contains(busca);
    final linhas = <Widget Function()>[];
    for (final fonte in _fontes) {
      final modulos = _roadmap.filhos(fonte.id);
      if (modulos.isEmpty) {
        if (visivel(fonte)) linhas.add(() => _linha(fonte, recuo: 0));
        continue;
      }
      final dentro = [
        for (final m in modulos)
          for (final i in [m, ..._roadmap.filhos(m.id)])
            if (visivel(i)) i,
      ];
      if (dentro.isEmpty && !visivel(fonte)) continue;
      final aberta = busca.isNotEmpty || _abertas.contains(fonte.id);
      linhas.add(() => _cabecalho(fonte, itens: dentro.length, aberta: aberta));
      if (!aberta) continue;
      if (visivel(fonte)) {
        linhas.add(
          () => _linha(
            fonte,
            recuo: 1,
            titulo: '${fonte.tipoFonte!.rotulo} inteiro',
          ),
        );
      }
      for (final i in dentro) {
        linhas.add(() => _linha(i, recuo: i.nivel == Nivel.modulo ? 1 : 2));
      }
    }
    return linhas;
  }

  @override
  Widget build(BuildContext context) {
    final linhas = _linhas();
    return AlertDialog(
      title: Text('Adicionar a ${widget.etapa.titulo}'),
      content: SizedBox(
        width: 600,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Buscar por título ou fonte',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (texto) => setState(() => _busca = texto),
            ),
            if (linhas.isEmpty)
              Text(
                _fontes.isEmpty
                    ? 'Nada para adicionar. Crie livros e cursos em Fontes.'
                    : 'Nada encontrado.',
                style: Textos.suave,
              ),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: ListView.builder(
                  itemCount: linhas.length,
                  itemBuilder: (_, i) => linhas[i](),
                ),
              ),
            ),
            if (_escolhidos.isNotEmpty) ...[
              const Text('Entram nesta ordem:', style: Textos.suave),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 96),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final (i, id) in _escolhidos.indexed)
                        InputChip(
                          label: Text('${i + 1}. ${_roadmap.item(id).titulo}'),
                          visualDensity: VisualDensity.compact,
                          deleteButtonTooltipMessage:
                              'Tirar ${_roadmap.item(id).titulo} da escolha',
                          onDeleted: () => _alternar(id),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _escolhidos.isEmpty
              ? null
              : () => Navigator.pop(context, _escolhidos),
          child: Text(
            _escolhidos.isEmpty
                ? 'Adicionar'
                : 'Adicionar ${quantidade(_escolhidos.length, 'passo', 'passos')}',
          ),
        ),
      ],
    );
  }
}
