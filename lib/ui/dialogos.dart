import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'componentes.dart';
import 'dialogo_item.dart';
import 'estado/providers.dart';
import 'tema.dart';
import 'textos.dart';

/// Escolhe os dias, ou nenhum, e planeja o item para [semana].
Future<void> planejarItem(
  BuildContext context,
  WidgetRef ref,
  Item item,
  SemanaIso semana,
) async {
  final dias = await showDialog<Set<DiaSemana>>(
    context: context,
    builder: (context) => _EscolherDias(
      item: item,
      semana: semana,
      // Replanejar a mesma semana começa com os dias já escolhidos.
      iniciais: item.semanaPlanejada == semana ? item.dias : const [],
    ),
  );
  if (dias == null) return;
  await ref.read(acoesProvider).planejar(item.id, semana, dias: dias);
}

class _EscolherDias extends StatefulWidget {
  const _EscolherDias({
    required this.item,
    required this.semana,
    required this.iniciais,
  });

  final Item item;
  final SemanaIso semana;
  final List<DiaSemana> iniciais;

  @override
  State<_EscolherDias> createState() => _EscolherDiasState();
}

class _EscolherDiasState extends State<_EscolherDias> {
  late final _dias = {...widget.iniciais};

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Planejar ${widget.item.titulo}'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            'Semana de ${intervaloDaSemana(widget.semana)}. Escolha os dias '
            'para se dedicar, quantos quiser. Os dias são opcionais.',
            style: Textos.suave,
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final dia in DiaSemana.values)
                FilterChip(
                  label: Text(diaCurto(widget.semana, dia)),
                  selected: _dias.contains(dia),
                  onSelected: (sim) =>
                      setState(() => sim ? _dias.add(dia) : _dias.remove(dia)),
                ),
            ],
          ),
          Text(switch (textoDosDias(
            DiaSemana.values.where(_dias.contains).toList(),
          )) {
            final dias? => 'Dias escolhidos: $dias.',
            null => 'Sem dia: fica na semana, sem um dia marcado.',
          }, style: Textos.suave),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _dias),
        child: const Text('Planejar'),
      ),
    ],
  );
}

/// Progresso manual, para itens sem filhos.
Future<void> informarProgresso(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  var valor = item.progressoManual;
  final confirmado = await showDialog<double>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, atualizar) => AlertDialog(
        title: Text(item.titulo),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Progresso: ${porcentagem(valor)}'),
              Slider(
                value: valor,
                divisions: 20,
                semanticFormatterCallback: porcentagem,
                onChanged: (novo) => atualizar(() => valor = novo),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, valor),
            child: const Text('Salvar'),
          ),
        ],
      ),
    ),
  );
  if (confirmado == null) return;
  await ref.read(acoesProvider).informarProgresso(item.id, confirmado);
}

/// Escolhe uma fonte para ligar. [ligar] devolve o motivo da recusa, que fica
/// escrito no diálogo.
Future<void> escolherFonte(
  BuildContext context, {
  required String titulo,
  required Roadmap roadmap,
  required List<Item> fontes,
  required Future<ErroAresta?> Function(Item) ligar,
}) {
  String? recusa;
  return showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, atualizar) => AlertDialog(
        title: Text(titulo),
        content: SizedBox(
          width: 420,
          height: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              if (recusa case final texto?)
                Text(texto, style: const TextStyle(color: Cores.textoPausa)),
              if (fontes.isEmpty) const Text('Não há outra fonte para ligar.'),
              Expanded(
                child: ListView(
                  children: [
                    for (final fonte in fontes)
                      ListTile(
                        title: Text(fonte.titulo),
                        subtitle: Text(caminho(roadmap, fonte)),
                        onTap: () async {
                          final erro = await ligar(fonte);
                          if (!context.mounted) return;
                          if (erro == null) {
                            Navigator.pop(context);
                          } else {
                            atualizar(() => recusa = erro.mensagem);
                          }
                        },
                      ),
                  ],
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
        ],
      ),
    ),
  );
}

/// Etiqueta de estado que abre o que dá para fazer com o item.
class MenuDoItem extends ConsumerWidget {
  const MenuDoItem({
    super.key,
    required this.item,
    required this.roadmap,
    required this.semana,
    required this.etiqueta,
  });

  final Item item;
  final Roadmap roadmap;

  /// Semana usada ao planejar, ou nula se ela já passou.
  final SemanaIso? semana;
  final Widget etiqueta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acoes = ref.read(acoesProvider);
    final temFilhos = roadmap.filhos(item.id).isNotEmpty;
    final atual = roadmap.status(item.id);
    // Com filhos, o status vem deles: só dá para pausar e retomar.
    final opcoes = !temFilhos
        ? Status.values.where((s) => s != atual)
        : switch (atual) {
            Status.concluido => const <Status>[],
            Status.emPausa => const [Status.emAndamento],
            _ => const [Status.emPausa],
          };
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Opções de ${item.titulo}',
      color: Cores.cartao,
      onSelected: (acao) => acao(),
      itemBuilder: (_) => [
        for (final status in opcoes)
          PopupMenuItem(
            value: () => acoes.marcarStatus(item.id, status),
            child: Text('Marcar como ${status.rotulo.toLowerCase()}'),
          ),
        if (!temFilhos && atual != Status.concluido)
          PopupMenuItem(
            value: () => informarProgresso(context, ref, item),
            child: const Text('Informar progresso'),
          ),
        if (semana case final semana? when atual != Status.concluido)
          PopupMenuItem(
            value: () => planejarItem(context, ref, item, semana),
            child: const Text('Planejar para a semana'),
          ),
        if (item.semanaPlanejada != null)
          PopupMenuItem(
            value: () => acoes.devolverAoRoadmap(item.id),
            child: const Text('Devolver ao roadmap'),
          ),
        const PopupMenuDivider(),
        ...opcoesDeEdicao(context, ref, item, roadmap),
      ],
      child: etiqueta,
    );
  }
}

/// Linha com um item e o botão que o traz para a semana.
class LinhaAdicionar extends ConsumerWidget {
  const LinhaAdicionar(this.item, {super.key, required this.semana});

  final Item item;
  final SemanaIso semana;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    spacing: 12,
    children: [
      Expanded(child: Text(item.titulo)),
      OutlinedButton(
        onPressed: () => ref.read(acoesProvider).planejar(item.id, semana),
        child: const Text('Adicionar'),
      ),
    ],
  );
}

/// Pausa com o progresso guardado e o botão para trazer de volta.
class CartaoRetomar extends ConsumerWidget {
  const CartaoRetomar(
    this.item, {
    super.key,
    required this.planejamento,
    required this.semana,
    this.titulo,
  });

  final Item item;
  final Planejamento planejamento;
  final SemanaIso semana;
  final String? titulo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = planejamento.roadmap;
    final progresso =
        textoDaContagem(roadmap, item.id) ??
        porcentagem(roadmap.progresso(item.id));
    final pausa = textoDaPausa(planejamento.semanasParado(item.id));
    return Cartao(
      filhos: [
        if (titulo case final titulo?) Text(titulo, style: Textos.forte),
        Text.rich(
          style: Textos.suave,
          TextSpan(
            children: [
              TextSpan(
                text: item.titulo,
                style: const TextStyle(
                  color: Cores.texto,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: ' está $pausa. Seu progresso está salvo: $progresso.',
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: () => ref.read(acoesProvider).planejar(item.id, semana),
          child: const Text('Trazer para esta semana'),
        ),
      ],
    );
  }
}
