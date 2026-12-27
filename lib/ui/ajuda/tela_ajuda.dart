import 'package:material_ui/material_ui.dart';

import '../componentes.dart';
import '../tema.dart';

/// Como organizar o roadmap e usar cada tela.
class TelaAjuda extends StatelessWidget {
  const TelaAjuda({super.key});

  @override
  Widget build(BuildContext context) => Pagina(
    filhos: [
      const Cabecalho(
        'Como usar',
        texto:
            'Monte o roadmap do maior para o menor e escolha, a cada semana, '
            'o que estudar.',
      ),
      Cartao(
        filhos: [
          const Text('Como o roadmap se organiza', style: Textos.forte),
          const Text(
            'Cada nível fica dentro do anterior. Só o objetivo e a fonte são '
            'necessários; o resto você usa se ajudar.',
            style: Textos.suave,
          ),
          for (final (recuo, nome, explicacao, exemplo) in _niveis)
            Padding(
              padding: EdgeInsets.only(left: recuo * 24.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Cores.fundo,
                  border: Border.all(color: Cores.borda),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(nome, style: Textos.forte),
                    Text(explicacao, style: Textos.pequeno),
                    Text('Exemplo: $exemplo', style: Textos.suave),
                  ],
                ),
              ),
            ),
        ],
      ),
      const _Lista('Tipos de fonte', [
        ('Curso', 'dividido em módulos, e cada módulo em aulas.'),
        ('Livro', 'dividido em capítulos, ou só os dias da semana.'),
        ('Artigo', 'leitura única, com resumo opcional.'),
        ('Projeto', 'algo que você constrói, como um lab, dividido em marcos.'),
      ]),
      const _Lista('Primeiros passos', [
        ('1', 'Em Objetivos, clique em "+ Novo objetivo".'),
        ('2', 'Dentro do objetivo, em "Adicionar fonte:", escolha o tipo.'),
        (
          '3',
          'Se quiser dividir a fonte, use "Adicionar módulo" (ou capítulo, '
              'marco). Para ir mais fundo, adicione microtasks no módulo.',
        ),
        (
          '4',
          'Diga o que vem antes de quê em "Adicionar requisito". O que só '
              'tem a ver vai em "Adicionar relacionado".',
        ),
        (
          '5',
          'Se for estudar várias fontes ao mesmo tempo, monte a ordem em '
              '"Sequência", dentro do objetivo. Cada etapa junta capítulos e '
              'aulas de fontes diferentes, e a Semana sugere os próximos.',
        ),
        (
          '6',
          'Na Semana, clique em "Planejar semana", adicione o que estudar. '
              'Marque um ou mais dias para se dedicar, ou nenhum.',
        ),
      ], numerada: true),
      const _Lista('As telas', [
        (
          'Semana',
          'o que você escolheu para esta semana, quanto ainda cabe e o que já '
              'está disponível para começar.',
        ),
        (
          'Roadmap',
          'todos os objetivos como uma árvore. Seta é requisito; linha '
              'tracejada é relacionado.',
        ),
        ('Objetivos', 'onde você cria e detalha objetivos, fontes e módulos.'),
        ('Retomar', 'o que está em pausa, com o progresso guardado.'),
      ]),
      const _Lista('Requisito ou relacionado?', [
        (
          'Requisito',
          'precisa vir antes. Enquanto não for concluído, o que depende dele '
              'fica bloqueado.',
        ),
        ('Relacionado', 'tem a ver, mas não tem ordem. Nunca bloqueia nada.'),
      ]),
      const _Lista('Sem cobrança', [
        (
          'Não terminou?',
          'o item aparece na semana seguinte como "Veio da semana passada". '
              'Não existe atraso.',
        ),
        (
          'Capacidade',
          'a semana sugere um número de itens, mas não trava nada.',
        ),
        (
          'Pausa',
          'marque um item como em pausa e traga de volta por Retomar quando '
              'quiser.',
        ),
      ]),
      const _Lista('Seus dados', [
        (
          'Backup',
          'em Objetivos, "Importar ou exportar" salva ou traz o roadmap em '
              'Markdown.',
        ),
        (
          'Atualizações',
          'o app avisa no menu lateral quando há versão nova. Seus dados '
              'continuam onde estão.',
        ),
      ]),
    ],
  );
}

const _niveis = [
  (0, 'Objetivo', 'O que você quer alcançar.', '"Ficar bom em lowlevel"'),
  (
    1,
    'Fonte',
    'O que você vai consumir ou fazer para chegar lá: curso, livro, artigo '
        'ou projeto.',
    'o curso "C do zero"',
  ),
  (
    2,
    'Módulo (opcional)',
    'Uma parte da fonte: módulo do curso, capítulo do livro, marco do '
        'projeto, ou uma tarefa como "escrever um resumo".',
    '"Ponteiros"',
  ),
  (
    3,
    'Microtask (opcional)',
    'O passo mais fino, para quem gosta de acompanhar o detalhe.',
    '"Aula 3: aritmética de ponteiros"',
  ),
];

class _Lista extends StatelessWidget {
  const _Lista(this.titulo, this.linhas, {this.numerada = false});

  final String titulo;
  final List<(String, String)> linhas;
  final bool numerada;

  @override
  Widget build(BuildContext context) => Cartao(
    filhos: [
      Text(titulo, style: Textos.forte),
      for (final (nome, explicacao) in linhas)
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: numerada ? '$nome. ' : '$nome: ',
                style: Textos.forte,
              ),
              TextSpan(text: explicacao),
            ],
          ),
        ),
    ],
  );
}
