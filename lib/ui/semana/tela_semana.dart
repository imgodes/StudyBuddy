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
    final ehAtual = semana == planejamento.atual;
    final jaPassou = semana.antesDe(planejamento.atual);
    final itens = planejamento.itensDa(semana);
    final escolhidos = switch (itens.length) {
      0 => 'Nada escolhido.',
      final n => 'Você escolheu ${quantidade(n, 'item', 'itens')}.',
    };
    return Pagina(
      filhos: [
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Cabecalho(
              ehAtual
                  ? 'Esta semana'
                  : 'Semana de ${intervaloDaSemana(semana)}',
              texto:
                  '${ehAtual ? '${intervaloDaSemana(semana)}. ' : ''}'
                  '$escolhidos O resto fica no roadmap, esperando sem pressa.',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: vista.anterior,
                  child: const Text('Semana anterior'),
                ),
                if (!ehAtual)
                  OutlinedButton(
                    onPressed: vista.voltarParaAtual,
                    child: const Text('Voltar para esta semana'),
                  ),
                OutlinedButton(
                  onPressed: vista.proxima,
                  child: const Text('Próxima'),
                ),
                if (!jaPassou)
                  FilledButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _DialogoPlanejar(semana),
                    ),
                    child: const Text('Planejar semana'),
                  ),
              ],
            ),
          ],
        ),
        DuasColunas(
          principal: _Dias(planejamento, semana, itens),
          lado: Column(
            spacing: 16,
            children: [
              _Capacidade(planejamento.capacidade(semana)),
              if (!jaPassou) ...[
                if (planejamento.retomar.firstOrNull case final item?)
                  CartaoRetomar(
                    item,
                    planejamento: planejamento,
                    semana: semana,
                    titulo: 'Retomar quando quiser',
                  ),
                _Disponiveis(planejamento.disponiveis, semana),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Dias extends StatelessWidget {
  const _Dias(this.planejamento, this.semana, this.itens);

  final Planejamento planejamento;
  final SemanaIso semana;
  final List<ItemDaSemana> itens;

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
      return Row(
        spacing: 16,
        children: [
          SizedBox(width: 64, child: Text(rotulo, style: Textos.forte)),
          Expanded(
            child: doDia.isEmpty
                ? Tracejado(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Text(
                        dia == DiaSemana.domingo ? 'Descanso' : 'Livre',
                        style: const TextStyle(color: Cores.textoSuave),
                      ),
                    ),
                  )
                : Column(
                    spacing: 8,
                    children: [
                      for (final item in doDia)
                        _CartaoDoDia(item, planejamento, semana),
                    ],
                  ),
          ),
        ],
      );
    }

    return Column(
      spacing: 8,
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
    final acima = roadmap.ancestrais(item.id);
    final fonte = item.nivel == Nivel.fonte
        ? item.id
        : (acima.length > 1 ? acima[1].id : null);
    return Material(
      color: Cores.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Cores.borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref
            .read(navegacaoProvider.notifier)
            .ir(VerObjetivo(acima.firstOrNull?.id ?? item.id, fonte: fonte)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.titulo, style: Textos.forte),
                    Text(caminho(roadmap, item), style: Textos.suave),
                  ],
                ),
              ),
              MenuDoItem(
                item: item,
                roadmap: roadmap,
                semana: semana.antesDe(planejamento.atual) ? null : semana,
                etiqueta:
                    daSemana.veioDaSemanaPassada && estado != Estado.concluido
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

class _Capacidade extends StatelessWidget {
  const _Capacidade(this.capacidade);

  final ({int itens, int sugerida}) capacidade;

  @override
  Widget build(BuildContext context) {
    final (:itens, :sugerida) = capacidade;
    final sobra = sugerida - itens;
    final folga = sobra > 0
        ? 'Cabe mais ${sobra == 1 ? 'um' : sobra}, se quiser. '
        : '';
    return Cartao(
      filhos: [
        const Text('Capacidade da semana', style: Textos.forte),
        Row(
          spacing: 6,
          children: [
            for (var i = 0; i < sugerida; i++)
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: i < itens ? Cores.verde : Cores.borda,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
        Text(
          '$itens de $sugerida itens sugeridos. ${folga}O que não for feito '
          'passa para a próxima semana sem acumular cobrança.',
          style: Textos.suave,
        ),
      ],
    );
  }
}

class _Disponiveis extends StatelessWidget {
  const _Disponiveis(this.itens, this.semana);

  /// O resto aparece em "Planejar semana", para não encher a tela.
  static const _maximo = 3;

  final List<Item> itens;
  final SemanaIso semana;

  @override
  Widget build(BuildContext context) => Cartao(
    filhos: [
      const Text('Disponível agora', style: Textos.forte),
      Text(
        itens.isEmpty
            ? 'Nada novo disponível por enquanto.'
            : 'Itens do roadmap com requisitos já cumpridos.',
        style: Textos.suave,
      ),
      for (final item in itens.take(_maximo))
        LinhaAdicionar(item, semana: semana),
      if (itens.length > _maximo)
        Text(
          'Mais ${itens.length - _maximo} em "Planejar semana".',
          style: Textos.suave,
        ),
    ],
  );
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
