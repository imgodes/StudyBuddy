import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../componentes.dart';
import '../dialogos.dart';
import '../estado/navegacao.dart';
import '../estado/providers.dart';
import '../tema.dart';
import '../textos.dart';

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
    void abrirPlanejar() => showDialog<void>(
      context: context,
      builder: (_) => _DialogoPlanejar(semana),
    );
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
                  planejamento.disponiveis,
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
                      'Disponível agora',
                      resumo: switch (planejamento.disponiveis.length) {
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

class _Disponiveis extends StatelessWidget {
  const _Disponiveis(this.itens, this.semana, {required this.verTodos});

  /// O resto aparece em "Ver todos", para não encher a tela.
  static const _maximo = 3;

  final List<Item> itens;
  final SemanaIso semana;
  final VoidCallback verTodos;

  @override
  Widget build(BuildContext context) => Cartao(
    filhos: [
      const Text('Disponível agora', style: Textos.tituloCartao),
      if (itens.isEmpty)
        const Text('Nada novo disponível por enquanto.', style: Textos.suave),
      for (final item in itens.take(_maximo)) _LinhaDisponivel(item, semana),
      if (itens.length > _maximo)
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          onPressed: verTodos,
          child: Text('Ver todos (${itens.length})'),
        ),
    ],
  );
}

/// Título, de onde vem e o botão + que traz para a semana.
class _LinhaDisponivel extends ConsumerWidget {
  const _LinhaDisponivel(this.item, this.semana);

  final Item item;
  final SemanaIso semana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmap = ref.watch(roadmapProvider).value;
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.titulo, style: Textos.medio),
              if (roadmap != null && roadmap.contem(item.id))
                Text(caminho(roadmap, item), style: Textos.legenda),
            ],
          ),
        ),
        IconButton.outlined(
          tooltip: 'Adicionar ${item.titulo} a esta semana',
          color: Cores.verde,
          style: IconButton.styleFrom(
            side: const BorderSide(color: Cores.bordaForte),
          ),
          onPressed: () => ref.read(acoesProvider).planejar(item.id, semana),
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    );
  }
}

/// Fica aberto enquanto a pessoa escolhe, e acompanha a capacidade.
class _DialogoPlanejar extends ConsumerWidget {
  const _DialogoPlanejar(this.semana);

  final SemanaIso semana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(planejamentoProvider).value;
    if (p == null) return const SizedBox.shrink();
    final (:itens, :sugerida) = p.capacidade(semana);
    return AlertDialog(
      title: Text('Semana de ${intervaloDaSemana(semana)}'),
      content: SizedBox(
        width: 480,
        height: 420,
        child: ListView(
          children: [
            Text('$itens de $sugerida itens sugeridos.', style: Textos.suave),
            const SizedBox(height: 16),
            const Text('Disponível agora', style: Textos.forte),
            if (p.disponiveis.isEmpty)
              const Text('Nada novo disponível.', style: Textos.suave),
            for (final item in p.disponiveis)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LinhaAdicionar(item, semana: semana),
              ),
            if (p.retomar.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Em pausa', style: Textos.forte),
              for (final item in p.retomar)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: LinhaAdicionar(item, semana: semana),
                ),
            ],
          ],
        ),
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
