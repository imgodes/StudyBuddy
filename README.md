# StudyBuddy

App desktop para organizar estudos de forma atemporal. O seu roadmap é o
centro, a semana é um ritmo flexível e nada pune atraso: o que não deu certo
nesta semana simplesmente aparece na próxima.

- **Roadmap** com objetivos, fontes (cursos, livros, artigos, projetos),
  módulos e microtasks, ligados por requisitos e relacionados.
- **Semana** com o que planejou, o que veio da semana passada, uma capacidade
  sugerida e sugestões do que já está disponível.
- **Retomar** o que ficou em pausa, sem culpa.
- **Importar e exportar** tudo em Markdown.

## Baixar

Baixe a versão mais recente na página de
[Releases](https://github.com/imgodes/StudyBuddy/releases/latest):

| Sistema | Arquivo |
|---|---|
| Windows | `StudyBuddy-windows-x64-setup.exe` (instalador) |
| macOS (Intel e Apple Silicon) | `StudyBuddy-macos.dmg` |
| Ubuntu / Debian | `StudyBuddy-linux-x64.deb` |
| Outro Linux | `StudyBuddy-linux-x64.tar.gz` |

Os arquivos não têm assinatura paga. Na primeira abertura:

- **Windows:** em "O Windows protegeu o computador", clique em **Mais
  informações → Executar assim mesmo**.
- **macOS:** abra **Ajustes do Sistema → Privacidade e Segurança** e clique em
  **Abrir Mesmo Assim**.

### Atualizações

O app confere se há versão nova sempre que abre, e também pelo botão
**Verificar atualizações** no menu lateral. Ao clicar em **Atualizar**:

- **Windows:** baixa o instalador, que troca o app e o abre de novo.
- **macOS:** baixa a versão nova, troca o app e o abre de novo.
- **Linux (.deb):** pede a senha do sistema e instala o pacote novo.

Se não der para instalar sozinho (por exemplo, o app está numa pasta sem
permissão de escrita), ele abre a página do Release.

Os seus dados nunca são apagados numa atualização:

| Sistema | Onde ficam |
|---|---|
| Windows | `%APPDATA%\StudyBuddy` |
| macOS | `~/Library/Application Support/StudyBuddy` |
| Linux | `~/.local/share/studybuddy` |

## Desenvolvimento

Flutter (Dart) para desktop, SQLite com drift e estado com Riverpod.

```bash
flutter run -d macos
```

```bash
flutter analyze && flutter test
```

- `lib/domain/`: regras do app em Dart puro, sem Flutter.
- `lib/data/`: banco de dados.
- `lib/atualizacao/`: verificação e instalação de versões novas.
- `lib/ui/`: telas.
- `instaladores/`: instalador do Windows, pacote do Linux e notas do Release.
- `docs/`: visão, regras e arquitetura.

## Publicar uma versão

O workflow **Release** testa, aumenta a versão, cria a tag, gera os
instaladores dos três sistemas e publica o Release:

```bash
gh workflow run release.yml -f incremento=correcao
```

Use `correcao` para consertos (0.1.0 → 0.1.1), `menor` para funcionalidades
novas (0.1.1 → 0.2.0) e `maior` para mudanças que quebram algo (0.2.0 →
1.0.0). Também dá para rodar pela aba **Actions → Release → Run workflow**.

## Licença

[MIT](LICENSE)
