import 'item.dart';
import 'roadmap.dart';
import 'semana_iso.dart';
import 'sequencia.dart';

/// Teto sugerido de itens por semana. Nunca impede de planejar mais.
const capacidadeSugerida = 5;

/// Semanas completas sem atividade até o item voltar ao roadmap.
const semanasSemAtividadeAteVoltar = 2;

/// Quantos passos da sequência de um objetivo são sugeridos de uma vez.
const passosSugeridos = 3;

/// Algo que dá para estudar agora, e a etapa da sequência de onde veio.
final class Sugestao {
  const Sugestao(this.item, {this.etapa});

  final Item item;

  /// Nula quando a sugestão vem direto da fonte.
  final Etapa? etapa;
}

class ItemDaSemana {
  const ItemDaSemana(this.item, {required this.veioDaSemanaPassada});

  final Item item;
  final bool veioDaSemanaPassada;
}

/// O que aparece numa semana. Tudo é derivado na hora de mostrar: virar a
/// semana não grava nada.
class Planejamento {
  Planejamento(this.roadmap, {required this.atual});

  final Roadmap roadmap;

  /// Semana em que o usuário está hoje.
  final SemanaIso atual;

  /// Itens mostrados em [semana].
  ///
  /// - Passada: o que foi planejado para ela e o que foi concluído nela.
  /// - Atual: o mesmo, mais o que veio de semanas anteriores sem conclusão.
  /// - Futura: só o que foi planejado para ela.
  ///
  /// Itens em pausa não aparecem; eles esperam em "Retomar quando quiser".
  List<ItemDaSemana> itensDa(SemanaIso semana) {
    final resultado = <ItemDaSemana>[];
    for (final item in roadmap.itens) {
      final planejada = item.semanaPlanejada;
      if (planejada == null || roadmap.status(item.id) == Status.emPausa) {
        continue;
      }
      if (planejada == semana) {
        resultado.add(ItemDaSemana(item, veioDaSemanaPassada: false));
      } else if (planejada.antesDe(semana) &&
          (_concluidoNa(item, semana) ||
              (semana == atual && veioDeAntes(item)))) {
        resultado.add(ItemDaSemana(item, veioDaSemanaPassada: true));
      }
    }
    return resultado..sort(_porDia);
  }

  /// Planejado antes, não concluído e ainda sem tempo de voltar ao roadmap.
  bool veioDeAntes(Item item) {
    final planejada = item.semanaPlanejada;
    if (planejada == null || !planejada.antesDe(atual)) return false;
    final status = roadmap.status(item.id);
    return status != Status.concluido &&
        status != Status.emPausa &&
        _semanasSemAtividade(item, planejada) < semanasSemAtividadeAteVoltar;
  }

  ({int itens, int sugerida}) capacidade(SemanaIso semana) =>
      (itens: itensDa(semana).length, sugerida: capacidadeSugerida);

  /// Itens pausados pelo usuário, dos parados há menos tempo aos mais antigos.
  ///
  /// Se a fonte está em pausa, os módulos dela não aparecem em separado.
  List<Item> get retomar {
    bool pausado(Item item) =>
        item.status == Status.emPausa &&
        roadmap.status(item.id) == Status.emPausa;
    final inicio = DateTime.utc(0);
    DateTime atividade(Item item) => roadmap.ultimaAtividade(item.id) ?? inicio;
    return roadmap.itens
        .where((i) => pausado(i) && !roadmap.ancestrais(i.id).any(pausado))
        .toList()
      ..sort((a, b) => atividade(b).compareTo(atividade(a)));
  }

  /// Semanas desde a última atividade, para "em pausa há 6 semanas".
  int? semanasParado(int id) {
    final atividade = roadmap.ultimaAtividade(id);
    return atividade == null
        ? null
        : atual.semanasDesde(SemanaIso.de(atividade));
  }

  /// Sugestões com requisitos cumpridos: fontes ainda não iniciadas e, nas
  /// fontes em andamento, o próximo módulo.
  ///
  /// Num objetivo com sequência de estudos, são os próximos passos dela, até
  /// [passosSugeridos] por vez. Se nenhum passo puder ser feito agora, valem
  /// as fontes, para o objetivo não sumir das sugestões.
  ///
  /// Fica de fora o que já está nesta semana ou planejado para uma futura.
  List<Sugestao> get sugestoes {
    final naSemana = {for (final i in itensDa(atual)) i.item.id};
    bool semPlano(Item item) {
      final planejada = item.semanaPlanejada;
      return !naSemana.contains(item.id) &&
          !(planejada != null && atual.antesDe(planejada));
    }

    bool livre(Item item) =>
        roadmap.estado(item.id) == Estado.disponivel && semPlano(item);

    // Um passo já começado, e que saiu da semana, volta a ser o próximo.
    bool passoLivre(Item item) =>
        (livre(item) ||
            roadmap.estado(item.id) == Estado.emAndamento && semPlano(item)) &&
        !roadmap
            .ancestrais(item.id)
            .any(
              (i) =>
                  naSemana.contains(i.id) ||
                  roadmap.status(i.id) == Status.emPausa,
            );

    List<Sugestao> daSequencia(int objetivo) => roadmap
        .passosPendentes(objetivo)
        .where(passoLivre)
        .take(passosSugeridos)
        .map((i) => Sugestao(i, etapa: roadmap.etapaDoPasso(objetivo, i.id)))
        .toList();

    return [
      for (final objetivo in roadmap.objetivos)
        if (roadmap.status(objetivo.id) != Status.emPausa)
          if (daSequencia(objetivo.id) case final passos when passos.isNotEmpty)
            ...passos
          else
            for (final fonte in roadmap.filhos(objetivo.id))
              if (!naSemana.contains(fonte.id))
                if (livre(fonte))
                  Sugestao(fonte)
                else if (roadmap.estado(fonte.id) == Estado.emAndamento)
                  ...roadmap
                      .filhos(fonte.id)
                      .where(livre)
                      .take(1)
                      .map(Sugestao.new),
    ];
  }

  bool _concluidoNa(Item item, SemanaIso semana) {
    final quando = roadmap.concluidoEm(item.id);
    return quando != null && SemanaIso.de(quando) == semana;
  }

  /// Conta as semanas completas desde o plano, ou desde a última atividade se
  /// ela foi depois. A semana em que houve atividade não conta.
  int _semanasSemAtividade(Item item, SemanaIso planejada) {
    var primeiraParada = planejada;
    final atividade = roadmap.ultimaAtividade(item.id);
    if (atividade != null) {
      final seguinte = SemanaIso.de(atividade).proxima;
      if (planejada.antesDe(seguinte)) primeiraParada = seguinte;
    }
    return atual.semanasDesde(primeiraParada);
  }

  static int _porDia(ItemDaSemana a, ItemDaSemana b) {
    final diaA = a.item.dias.firstOrNull?.index ?? DiaSemana.values.length;
    final diaB = b.item.dias.firstOrNull?.index ?? DiaSemana.values.length;
    return diaA != diaB ? diaA.compareTo(diaB) : a.item.id.compareTo(b.item.id);
  }
}
