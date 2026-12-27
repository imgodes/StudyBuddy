import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogos.dart';
import '../estado/navegacao.dart';
import '../estado/providers.dart';
import '../tema.dart';
import '../textos.dart';
import 'painel_planejar.dart';

class TelaSemana extends ConsumerWidget {
  const TelaSemana(this.planejamento, {super.key});

  final Planejamento planejamento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semana = ref.watch(semanaVistaProvider);
    final vista = ref.read(semanaVistaProvider.notifier);
    final agora = ref.watch(relogioProvider)();
    final ehAtual = semana == planejamento.atual;
    final jaPassou = semana.antesDe(planejamento.atual);
    final itens = planejamento.itensDa(semana);
    void abrirPlanejar() => planejarSemana(context, planejamento, semana);
    final sugestoes = planejamento.sugestoes;
    return Pagina(
      filhos: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      ehAtual
                          ? 'Esta semana'
                          : 'Semana de ${intervaloDaSemana(semana)}',
                      style: Textos.titulo,
                    ),
                  ),
                  _Capacidade(planejamento.capacidade(semana)),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!ehAtual)
                    TextButton(
                      onPressed: vista.voltarParaAtual,
                      child: const Text('Voltar para esta semana'),
                    ),
                  _TrocarSemana(semana, vista),
                  if (!jaPassou)
                    FilledButton.icon(
                      onPressed: abrirPlanejar,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Planejar semana'),
                    ),
                ],
              ),
            ],
          ),
        ),
        DuasColunas(
          principal: _Dias(planejamento, semana, itens, agora: agora),
          lado: Column(
            spacing: 16,
            children: [
              if (!jaPassou) ...[
                _Disponiveis(
                  sugestoes,
                  planejamento.roadmap,
                  semana,
                  verTodos: abrirPlanejar,
                ),
                if (planejamento.retomar.firstOrNull case final item?)
                  CartaoRetomar(
                    item,
                    planejamento: planejamento,
                    semana: semana,
                    titulo: 'Retomar quando quiser',
                  ),
              ],
            ],
          ),
          ladoCompacto: jaPassou
              ? const SizedBox.shrink()
              : Caixa(
                  filhos: [
                    LinhaQueAbre(
                      _tituloDasSugestoes(sugestoes),
                      resumo: switch (sugestoes.length) {
                        0 => 'nada novo por enquanto',
                        final n =>
                          '${quantidade(n, 'item pronto', 'itens prontos')} '
                              'para começar',
                      },
                      aoClicar: abrirPlanejar,
                    ),
                    if (planejamento.retomar.isNotEmpty)
                      LinhaQueAbre(
                        'Retomar quando quiser',
                        resumo: '${planejamento.retomar.length} em pausa',
                        aoClicar: () => ref
                            .read(navegacaoProvider.notifier)
                            .ir(const VerRetomar()),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// ‹ 30 nov a 6 dez ›
class _TrocarSemana extends StatelessWidget {
  const _TrocarSemana(this.semana, this.vista);

  final SemanaIso semana;
  final SemanaVista vista;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(2),
    decoration: ShapeDecoration(
      color: Cores.cartao,
      shape: const StadiumBorder(side: BorderSide(color: Cores.borda)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Semana anterior',
          onPressed: vista.anterior,
          icon: const Icon(Icons.chevron_left),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            intervaloDaSemana(semana),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Próxima semana',
          onPressed: vista.proxima,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}

class _Dias extends StatelessWidget {
  const _Dias(
    this.planejamento,
    this.semana,
    this.itens, {
    required this.agora,
  });

  final Planejamento planejamento;
  final SemanaIso semana;
  final List<ItemDaSemana> itens;
  final DateTime agora;

  bool _ehHoje(DiaSemana dia) {
    final data = semana.data(dia);
    return data.year == agora.year &&
        data.month == agora.month &&
        data.day == agora.day;
  }

  @override
  Widget build(BuildContext context) {
    Widget linha(String rotulo, DiaSemana? dia) {
      // Um item com vários dias aparece em cada um deles.
      final doDia = itens
          .where(
            (i) =>
                dia == null ? i.item.dias.isEmpty : i.item.dias.contains(dia),
          )
          .toList();
      final hoje = dia != null && _ehHoje(dia);
      final nome = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: TextStyle(
              fontWeight: hoje ? FontWeight.w700 : FontWeight.w500,
              color: hoje ? Cores.verde : Cores.textoMedio,
            ),
          ),
          if (hoje)
            const Text(
              'Hoje',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Cores.verde,
              ),
            ),
        ],
      );
      if (doDia.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            spacing: 16,
            children: [
              SizedBox(width: 60, child: nome),
              const Expanded(child: LinhaTracejada()),
              Text(
                dia == DiaSemana.domingo ? 'Descanso' : 'Livre',
                style: Textos.legenda,
              ),
            ],
          ),
        );
      }
      final cartoes = Column(
        spacing: 8,
        children: [
          for (final item in doDia) _CartaoDoDia(item, planejamento, semana),
        ],
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 4, top: hoje ? 22 : 12),
            child: SizedBox(width: 60, child: nome),
          ),
          Expanded(
            child: hoje
                ? Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Cores.realce,
                      border: Border.all(color: Cores.verde, width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: cartoes,
                  )
                : cartoes,
          ),
        ],
      );
    }

    return Column(
      spacing: 6,
      children: [
        for (final dia in DiaSemana.values) linha(diaCurto(semana, dia), dia),
        if (itens.any((i) => i.item.dias.isEmpty)) linha('Sem dia', null),
      ],
    );
  }
}

class _CartaoDoDia extends ConsumerWidget {
  const _CartaoDoDia(this.daSemana, this.planejamento, this.semana);

  final ItemDaSemana daSemana;
  final Planejamento planejamento;
  final SemanaIso semana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = daSemana.item;
    final roadmap = planejamento.roadmap;
    final estado = roadmap.estado(item.id);
    final concluido = estado == Estado.concluido;
    final acima = roadmap.ancestrais(item.id);
    final fonte = item.nivel == Nivel.fonte
        ? item.id
        : (acima.length > 1 ? acima[1].id : null);
    // Com filhos, o status vem deles: não dá para concluir de uma vez.
    final marcavel = roadmap.filhos(item.id).isEmpty;
    return Material(
      color: Cores.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Cores.borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref
            .read(navegacaoProvider.notifier)
            .ir(VerObjetivo(acima.firstOrNull?.id ?? item.id, fonte: fonte)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(marcavel ? 4 : 16, 6, 8, 6),
          child: Row(
            spacing: 8,
            children: [
              if (marcavel)
                IconButton(
                  tooltip: concluido
                      ? 'Desmarcar ${item.titulo}'
                      : 'Concluir ${item.titulo}',
                  onPressed: () => ref
                      .read(acoesProvider)
                      .marcarStatus(
                        item.id,
                        concluido ? Status.naoIniciado : Status.concluido,
                      ),
                  icon: Icon(
                    concluido
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: concluido ? Cores.textoConcluido : Cores.contorno,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titulo,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: concluido ? Cores.textoMedio : Cores.texto,
                        decoration: concluido
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(caminho(roadmap, item), style: Textos.legenda),
                  ],
                ),
              ),
              MenuDoItem(
                item: item,
                roadmap: roadmap,
                semana: semana.antesDe(planejamento.atual) ? null : semana,
                etiqueta: daSemana.veioDaSemanaPassada && !concluido
                    ? const Etiqueta.veioDaSemanaPassada(menu: true)
                    : Etiqueta.estado(
                        estado,
                        texto: textoDoEstado(estado),
                        menu: true,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "4 de 5 itens. Cabe mais um, se quiser."
class _Capacidade extends StatelessWidget {
  const _Capacidade(this.capacidade);

  final ({int itens, int sugerida}) capacidade;

  @override
  Widget build(BuildContext context) {
    final (:itens, :sugerida) = capacidade;
    final sobra = sugerida - itens;
    final folga = switch (sobra) {
      1 => ' Cabe mais um, se quiser.',
      > 1 => ' Cabem mais $sobra, se quiser.',
      _ => '',
    };
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Medidor(itens: itens, sugerida: sugerida),
        Text(
          '$itens de $sugerida itens.$folga',
          style: const TextStyle(color: Cores.textoMedio),
        ),
      ],
    );
  }
}

/// Com sequência, a lista é uma ordem, e não tudo o que está livre.
String _tituloDasSugestoes(Iterable<Sugestao> sugestoes) =>
    sugestoes.isNotEmpty && sugestoes.every((s) => s.etapa != null)
    ? 'Próximos passos'
    : 'Disponível agora';

class _Disponiveis extends ConsumerWidget {
  const _Disponiveis(
    this.sugestoes,
    this.roadmap,
    this.semana, {
    required this.verTodos,
  });

  /// O resto aparece em "Ver todos", para não encher a tela.
  static const _maximo = 3;

  final List<Sugestao> sugestoes;
  final Roadmap roadmap;
  final SemanaIso semana;
  final VoidCallback verTodos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visiveis = sugestoes.take(_maximo).toList();
    final comSequencia = {for (final s in visiveis) ?s.etapa?.objetivoId}
        .map(roadmap.item)
        .toList();
    return Cartao(
      filhos: [
        Text(_tituloDasSugestoes(visiveis), style: Textos.tituloCartao),
        if (sugestoes.isEmpty)
          const Text('Nada novo disponível por enquanto.', style: Textos.suave),
        if (comSequencia.isNotEmpty)
          const Text(
            'Seguem a sua sequência. Para outros itens, use '
            '"Planejar semana".',
            style: Textos.suave,
          ),
        for (final s in visiveis) _LinhaDisponivel(s, roadmap, semana),
        for (final objetivo in comSequencia)
          TextButton(
            style: _estiloDoLink,
            onPressed: () => ref
                .read(navegacaoProvider.notifier)
                .ir(VerObjetivo(objetivo.id)),
            child: Text(
              comSequencia.length == 1
                  ? 'Ver sequência'
                  : 'Ver sequência de ${objetivo.titulo}',
            ),
          ),
        if (sugestoes.length > _maximo)
          TextButton(
            style: _estiloDoLink,
            onPressed: verTodos,
            child: Text('Ver todos (${sugestoes.length})'),
          ),
      ],
    );
  }
}

final _estiloDoLink = TextButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 12),
);

/// Título, de onde vem e o botão + que traz para a semana.
class _LinhaDisponivel extends ConsumerWidget {
  const _LinhaDisponivel(this.sugestao, this.roadmap, this.semana);

  final Sugestao sugestao;
  final Roadmap roadmap;
  final SemanaIso semana;

  /// A linha some ao adicionar, então o aviso diz o que entrou e desfaz.
  Future<void> _adicionar(BuildContext context, WidgetRef ref) async {
    final acoes = ref.read(acoesProvider);
    final avisos = ScaffoldMessenger.of(context);
    final item = sugestao.item;
    await acoes.planejar(item.id, semana);
    avisos
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.titulo} entrou na semana.'),
          behavior: SnackBarBehavior.floating,
          width: 480,
          persist: false,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => acoes.restaurar(item),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(sugestao.item.titulo, style: Textos.medio),
            Text(origemDaSugestao(roadmap, sugestao), style: Textos.legenda),
          ],
        ),
      ),
      IconButton.outlined(
        tooltip: 'Adicionar ${sugestao.item.titulo} a esta semana',
        color: Cores.verde,
        style: IconButton.styleFrom(
          side: const BorderSide(color: Cores.bordaForte),
        ),
        onPressed: () => _adicionar(context, ref),
        icon: const Icon(Icons.add, size: 18),
      ),
    ],
  );
}
