# StudyBuddy: visão, regras e arquitetura

Documento de referência do app. Reúne o conceito, as regras de comportamento, o modelo de dados, as telas, a stack e as decisões tomadas. O plano de estudos de Flutter está em `plano-de-estudos-flutter.md`.

## 1. Conceito

Um companheiro da evolução de estudos, atemporal. Quem estuda cybersecurity muda de foco e depois retoma o que estava fazendo. O app valoriza o avanço dentro do roadmap que o usuário definiu e reconhece quando o roadmap cresce para um novo campo.

Princípio guia: simples e clean. Toda ideia nova passa por um teste: diminui o esforço de usar o app, ou só adiciona coisa na tela?

O app não deve:
- punir atraso nem acumular cobrança
- deixar o usuário com coisas demais para fazer
- exigir configuração para ser útil

## 2. Hierarquia

- **Objetivo:** o que o usuário quer alcançar. Exemplo: "Ficar bom em lowlevel". (Nome ainda em decisão, ver seção 10.)
- **Fonte:** o que ele consome ou faz para chegar lá. Tem um tipo (seção 3) e um status.
- **Módulo (opcional):** divisão da fonte, como módulo de curso, capítulo de livro, marco de projeto, ou tarefa livre como "criar um resumo" ou "fazer um post no blog".
- **Microtask (opcional):** nível mais fino, como aula a aula. Serve a quem gosta de acompanhar o detalhe.

Cada fonte e cada módulo pode usar o nível de detalhe que o usuário escolher: só os dias da semana, ou subdivisão. Nada é obrigatório.

## 3. Tipos de fonte

- **Curso:** módulos e aulas.
- **Livro:** capítulos, ou só os dias da semana.
- **Artigo:** leitura única, com resumo opcional.
- **Projeto:** algo prático que o usuário constrói, como um blog, um lab ou um programa, dividido em marcos.

Os tipos aparecem como etiqueta escrita na fonte, sem depender de cor.

## 4. Requisitos e relacionados

Duas relações entre itens do roadmap:
- **Requisito:** X é pré-requisito de Y. Formam a árvore (um DAG). Ciclos são bloqueados ao criar a relação.
- **Relacionado:** conteúdo ligado, mas sem ordem. Pode ser consumido a qualquer momento e nunca bloqueia nada.

Estados derivados do grafo:
- **Bloqueado:** algum requisito ainda não foi concluído.
- **Disponível:** todos os requisitos concluídos e ainda não iniciado.

### Sequência de estudos

Livros e cursos são criados como fontes normais. A sequência, opcional, diz em que ordem estudá-los dentro do objetivo: **etapas** com **passos**, e cada passo aponta para um item de qualquer fonte.

- É só uma ordem sugerida: não bloqueia nada. Para bloquear, use requisito.
- O passo não tem status próprio. Concluir na sequência conclui na fonte, e o contrário também.
- Passo opcional não conta na etapa nem é sugerido, mas continua contando no progresso da fonte.
- Com sequência, a Semana mostra "Próximos passos": até três por objetivo, com a etapa de cada um. Se nenhum puder ser feito agora, as sugestões voltam a vir das fontes.
- O mesmo item pode estar em duas etapas (reler é legítimo), com aviso. Na mesma etapa, um item e algo dentro dele não entram juntos, porque contariam o mesmo estudo duas vezes.

## 5. Regras de comportamento

**Tempo por semana, não por data.** O usuário escolhe os temas da semana e, opcionalmente, um ou mais dias da semana para cada item; o item aparece em cada dia escolhido e conta uma vez na capacidade. Não existem prazos em data.

**Shift right sem punição.** O item guarda só a semana planejada. Se não foi concluído, a interface o mostra na semana atual com a etiqueta neutra "Veio da semana passada". Não existe estado de atrasado e nada é gravado de novo a cada virada de semana.

**Capacidade sugerida.** A semana sugere um teto de itens (padrão proposto: 5) e mostra "4 de 5". É sugestão, não trava.

**Nada se acumula.** Proposta: um item que passa duas semanas seguidas sem atividade volta ao roadmap, em vez de ser empurrado outra vez. A lista da semana nunca cresce sozinha. O usuário decide o que mantém.

**Retomar sem culpa.** Campos em pausa mostram o progresso salvo (por exemplo "3 de 8 módulos") e um botão para trazer de volta. Não há sequência de dias, XP, conquistas nem notificação de atraso.

**Progresso.** O progresso de um item pai é calculado a partir dos filhos quando eles existem, e é manual quando não existem. O progresso do objetivo e do roadmap agrega tudo.

**Estados de um item:** não iniciado, em andamento, concluído, em pausa.

**Novo campo de estudo.** Entra no roadmap como um bloco novo, sem reorganizar o que já existe.

## 6. Telas (protótipos desktop)

Protótipos no canvas: https://claude.ai/artifact/A2j7m5ccazBPwMNNBPonGS

- **Semana:** dias de segunda a domingo com poucos itens, medidor de capacidade, "Retomar quando quiser" e "Disponível agora" (itens com requisitos cumpridos). "Planejar semana" reúne itens, dias, capacidade e busca em todo o roadmap.
- **Roadmap:** trilhas por campo (Lowlevel, Forense, Pentest), setas de requisito, linhas tracejadas de relacionado e botão "Novo campo de estudo". Estados escritos em texto e sem vermelho.
- **Objetivo:** fontes com tipo, módulos e microtasks, botões para adicionar fonte por tipo, requisitos da fonte e explicação dos níveis de detalhe.

## 7. Ideias aprovadas

Versão 1, além das três telas:
- **Captura rápida:** atalho global que abre uma caixa para colar link ou título em dois segundos, sem escolher projeto nem tipo. O item vai para uma caixa de entrada e é classificado depois.
- **Paleta de comandos (Ctrl+K):** buscar item, ir para uma tela, mover para uma semana, tudo pelo teclado.

Depois de usar o app por cerca de um mês:
- **Uma linha ao concluir:** campo opcional "o que ficou?", que vira um diário do roadmap.
- **Nota e links por item:** texto simples e alguns links, sem editor complexo.
- **Exportar e importar em JSON ou Markdown:** backup e compartilhamento de roadmaps ou modelos.
- **Foco do dia:** visão mínima só com o que está planejado para hoje.

## 8. O que o app não terá

Sequências de dias, XP, conquistas, notificações de atraso, estimativas de tempo obrigatórias e relatórios cheios de gráficos. Cada um reintroduz a pressão que o app existe para tirar.

## 9. Stack e arquitetura

**Stack:** Flutter puro (Dart), desktop em Mac, Windows e Linux, SQLite local. Uma linguagem só, para reduzir atrito. Rust fica para projetos de estudo separados.

**Camadas:**
- `lib/domain/`: Dart puro, sem imports de Flutter. Modelo, validação do DAG, cálculo de progresso e de semana. Coberta por testes unitários e pode ser trocada por outra linguagem depois sem reescrever a interface.
- Persistência: `drift` sobre SQLite, com repositórios.
- Estado: Riverpod.
- Interface: telas Flutter que só consomem o domínio.

**Modelo de dados (esboço):**
- `item`: id, parent_id, nivel (objetivo, fonte, modulo, microtask), tipo_fonte (curso, livro, artigo, projeto, só para fontes), titulo, status, semana_planejada (ano e semana ISO, pode ser nula), dia_semana (opcional), nota, links, ultima_atividade, concluido_em.
- `aresta`: origem, destino, tipo (requisito ou relacionado). Ciclos validados só para requisito.
- `etapa`: objetivo, título, nota e ordem. `passo`: etapa, item, ordem e se é opcional.
- `entrada`: caixa de entrada da captura rápida, com texto e data, antes de virar item.
- Uma linha ao concluir (futuro): texto ligado ao item concluído.

## 10. Decisões em aberto

- **Nome do topo da hierarquia:** "Projeto" é hoje o nome do objetivo e também o tipo de fonte prática. Sugestão: chamar o topo de **Objetivo** e deixar "Projeto" só como tipo de fonte.
- **Capacidade padrão** (5 itens) e **regra de devolução ao roadmap** (duas semanas sem atividade) são propostas a validar usando o app.
- Sincronização entre dispositivos: fora do escopo da versão 1.
