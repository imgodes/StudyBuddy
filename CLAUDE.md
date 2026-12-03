# StudyBuddy

App desktop (Mac, Windows e Linux) para organizar estudos de forma atemporal. O roadmap do usuário é o centro, a semana é um ritmo flexível e nada pune atraso.

Documentos de referência (leia antes de mexer no código):
- `docs/visao-e-arquitetura.md`: conceito, hierarquia, regras de comportamento, modelo de dados, telas e decisões.
- `docs/plano-de-estudos-flutter.md`: plano de estudos de Flutter e o que dá para construir em cada etapa.

## Stack
Flutter puro (Dart), desktop, SQLite com drift, estado com Riverpod. Uma linguagem só.

## Regras do projeto
- `lib/domain/` é Dart puro, sem imports de Flutter, com testes unitários. A interface só consome o domínio.
- Simples e clean vem antes de tudo. Antes de adicionar algo, pergunte se diminui o esforço de usar o app.
- Nunca punitivo: sem sequências de dias, XP, conquistas, notificações de atraso nem estimativas de tempo obrigatórias.
- Shift right é derivado: o item guarda só a semana planejada, e a interface calcula o que veio da semana anterior. Não grave nada a cada virada de semana.
- Requisito forma um DAG (valide ciclos). Relacionado nunca bloqueia nada.
- Estados são escritos em texto, nunca só por cor. Sem vermelho no visual.
- Não adicione dependências além de drift, riverpod e as de teste sem perguntar.

## Fluxo de trabalho
Trabalhe em etapas, começando pelo domínio e os testes. Rode `flutter analyze` e `flutter test` ao fim de cada etapa.

## Versões e Releases
- O repositório é público (`imgodes/StudyBuddy`). Código e Releases ficam nele. Nunca commite dados pessoais, caminhos da máquina ou segredos.
- A versão (`version` no `pubspec.yaml`) e as tags `vX.Y.Z` são do workflow `.github/workflows/release.yml`: não edite à mão. Para publicar, rode `gh workflow run release.yml -f incremento=correcao|menor|maior` na `main` (semver: correção para consertos, menor para funcionalidades, maior para mudanças que quebram algo).
- Os nomes dos arquivos do Release (`StudyBuddy-macos.zip`, `StudyBuddy-windows-x64-setup.exe`, `StudyBuddy-linux-x64.deb`) são lidos pelo atualizador em `lib/atualizacao/versao.dart`. Mudou um, mude o outro.
- Identificador do app: `xyz.gdsh.studybuddy`. O app do Mac não usa sandbox, para poder se atualizar; os dados de versões antigas com sandbox são copiados na primeira abertura (`lib/data/abrir_banco.dart`).

