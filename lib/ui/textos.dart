import '../domain/domain.dart';

const _meses = [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
  'jul', 'ago', 'set', 'out', 'nov', 'dez',
];

/// "30 nov a 6 dez"
String intervaloDaSemana(SemanaIso semana) {
  final (inicio, fim) = (semana.segunda, semana.domingo);
  final mesInicio = inicio.month == fim.month
      ? ''
      : ' ${_meses[inicio.month - 1]}';
  return '${inicio.day}$mesInicio a ${fim.day} ${_meses[fim.month - 1]}';
}

/// "Seg 30"
String diaCurto(SemanaIso semana, DiaSemana dia) =>
    '${dia.rotulo} ${semana.data(dia).day}';

/// "Seg, Qua e Sex", ou nulo sem dia.
String? textoDosDias(List<DiaSemana> dias) => switch (dias) {
  [] => null,
  [final dia] => dia.rotulo,
  [...final antes, final ultimo] =>
    '${antes.map((d) => d.rotulo).join(', ')} e ${ultimo.rotulo}',
};

String quantidade(int n, String singular, String plural) =>
    '$n ${n == 1 ? singular : plural}';

/// "curso", "módulo", "microtask"
String nomeDoItem(Item item) =>
    (item.tipoFonte?.rotulo ?? item.nivel.rotulo).toLowerCase();

/// Nome dado aos filhos de um item.
(String, String) nomeDosFilhos(Item item) => switch (item.nivel) {
  Nivel.objetivo => ('fonte', 'fontes'),
  Nivel.modulo || Nivel.microtask => ('microtask', 'microtasks'),
  Nivel.fonte => switch (item.tipoFonte!) {
    TipoFonte.curso => ('módulo', 'módulos'),
    TipoFonte.livro => ('capítulo', 'capítulos'),
    TipoFonte.artigo => ('tarefa', 'tarefas'),
    TipoFonte.projeto => ('marco', 'marcos'),
  },
};

/// "3 de 8 módulos", ou nulo se o item não tem filhos.
String? textoDaContagem(Roadmap roadmap, int id) {
  final (:concluidos, :total) = roadmap.contagem(id);
  if (total == 0) return null;
  final (um, varios) = nomeDosFilhos(roadmap.item(id));
  return '$concluidos de $total ${total == 1 ? um : varios}';
}

/// "Lowlevel › Ponteiros em C", ou "Lowlevel › Artigo" para uma fonte.
String caminho(Roadmap roadmap, Item item) => [
  ...roadmap.ancestrais(item.id).map((i) => i.titulo),
  ?item.tipoFonte?.rotulo,
].join(' › ');

/// O caminho sem o objetivo: "K&R" para um capítulo, "Livro" para o livro.
String origem(Roadmap roadmap, Item item) => [
  ...roadmap.ancestrais(item.id).skip(1).map((i) => i.titulo),
  ?item.tipoFonte?.rotulo,
].join(' › ');

/// "Bloco 1 · K&R" para um passo da sequência, ou o caminho inteiro.
String origemDaSugestao(Roadmap roadmap, Sugestao sugestao) =>
    switch (sugestao.etapa) {
      final etapa? => '${etapa.titulo} · ${origem(roadmap, sugestao.item)}',
      null => caminho(roadmap, sugestao.item),
    };

/// "Não iniciado" no lugar de "Disponível", para o que já foi escolhido.
String textoDoEstado(Estado estado) =>
    estado == Estado.disponivel ? Status.naoIniciado.rotulo : estado.rotulo;

/// "Isto também apaga 2 módulos e 1 ligação.", ou nulo se nada mais some.
String? textoDaExclusao(Roadmap roadmap, int id) {
  final descendentes = roadmap.descendentes(id);
  int noNivel(Nivel nivel) =>
      descendentes.where((i) => i.nivel == nivel).length;
  final partes = [
    for (final (n, um, varios) in [
      (noNivel(Nivel.fonte), 'fonte', 'fontes'),
      (noNivel(Nivel.modulo), 'módulo', 'módulos'),
      (noNivel(Nivel.microtask), 'microtask', 'microtasks'),
      (roadmap.ligacoesDe(id).length, 'ligação', 'ligações'),
    ])
      if (n > 0) quantidade(n, um, varios),
  ];
  if (partes.isEmpty) return null;
  final lista = partes.length == 1
      ? partes.single
      : '${partes.take(partes.length - 1).join(', ')} e ${partes.last}';
  return 'Isto também apaga $lista.';
}

/// "em pausa há 6 semanas"
String textoDaPausa(int? semanas) => switch (semanas) {
  null || <= 0 => 'em pausa',
  final n => 'em pausa há ${quantidade(n, 'semana', 'semanas')}',
};

String porcentagem(double valor) => '${(valor * 100).round()}%';
