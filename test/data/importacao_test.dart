import 'package:drift/native.dart';
import 'package:studybuddy/data/banco.dart';
import 'package:studybuddy/data/roadmap_repositorio.dart';
import 'package:studybuddy/data/seed.dart';
import 'package:studybuddy/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final agora = DateTime(2026, 12, 3, 10);
  late Banco banco;
  late RoadmapRepositorio repo;

  setUp(() {
    banco = Banco(NativeDatabase.memory(), aoCriar: (b) => semear(b, agora));
    repo = RoadmapRepositorio(banco);
  });
  tearDown(() => banco.close());

  Future<void> importar(String markdown) async => repo.importar(
    PlanoDeImportacao(await repo.carregar(), lerMarkdown(markdown)),
    agora,
  );

  Item achar(Roadmap r, String titulo) =>
      r.itens.singleWhere((i) => i.titulo == titulo);

  test('cria a hierarquia com tipos, ordem e concluídos', () async {
    await importar(
      '# Certificação DCPT\n'
      '- Pentest Profissional DESEC [curso]\n'
      '\t- Web SQLi\n'
      '\t\t- [x] Exploit SQLi teoria\n'
      '\t\t- Exploit SQLi prática\n'
      '\t- Linux\n'
      '- [x] Hacking Web [livro]\n',
    );
    final r = await repo.carregar();
    final dcpt = r.objetivos.last;
    expect(dcpt.titulo, 'Certificação DCPT');
    expect(r.filhos(dcpt.id).map((f) => (f.titulo, f.tipoFonte)), [
      ('Pentest Profissional DESEC', TipoFonte.curso),
      ('Hacking Web', TipoFonte.livro),
    ]);
    final desec = achar(r, 'Pentest Profissional DESEC');
    expect(r.filhos(desec.id).map((m) => m.titulo), ['Web SQLi', 'Linux']);
    final sqli = achar(r, 'Web SQLi');
    expect(r.contagem(sqli.id), (concluidos: 1, total: 2));
    expect(r.estado(sqli.id), Estado.emAndamento);
    expect(r.estado(achar(r, 'Hacking Web').id), Estado.concluido);
    expect(achar(r, 'Exploit SQLi teoria').concluidoEm, agora);
  });

  test('junta no seed sem mexer no que já existe', () async {
    final antes = await repo.carregar();
    final ponteiros = achar(antes, 'Ponteiros em C');
    await importar('# lowlevel\n- Ponteiros em C\n  - Módulo 10: threads\n');
    final r = await repo.carregar();
    expect(r.objetivos, hasLength(3));
    expect(r.filhos(ponteiros.id).last.titulo, 'Módulo 10: threads');
    expect(r.contagem(ponteiros.id), (concluidos: 4, total: 10));
    expect(r.itens, hasLength(antes.itens.length + 1));
  });

  test('importar de novo não duplica', () async {
    const md = '# DCPT\n- DESEC\n  - Web\n';
    await importar(md);
    final depois = (await repo.carregar()).itens.length;
    await importar(md);
    expect((await repo.carregar()).itens, hasLength(depois));
  });

  test('se algo falha no meio, nada é gravado', () async {
    final roadmap = await repo.carregar();
    final plano = PlanoDeImportacao(
      roadmap,
      lerMarkdown('# Lowlevel\n- Nova fonte\n- Ponteiros em C\n  - Novo\n'),
    );
    // O item que receberia o módulo some antes da importação.
    await repo.excluirItem(achar(roadmap, 'Ponteiros em C').id);
    final antes = (await repo.carregar()).itens.length;
    await expectLater(repo.importar(plano, agora), throwsA(anything));
    expect((await repo.carregar()).itens, hasLength(antes));
  });
  test('exportar e importar noutro banco leva o roadmap inteiro', () async {
    final exportado = escreverMarkdown(await repo.carregar());
    final outro = Banco(NativeDatabase.memory());
    addTearDown(outro.close);
    final repoNovo = RoadmapRepositorio(outro);
    final leitura = lerMarkdown(exportado);
    expect(leitura.avisos, isEmpty);
    await repoNovo.importar(
      PlanoDeImportacao(await repoNovo.carregar(), leitura),
      agora,
    );
    expect(escreverMarkdown(await repoNovo.carregar()), exportado);
  });
  test(
    'grava notas, links e ligações, inclusive com o que já existe',
    () async {
      await importar(
        '# Lowlevel\n'
        '- Shellcode [projeto]\n'
        '    > Escrever o primeiro\n'
        '    link: https://exemplo.com\n'
        '    requer: Lowlevel > Ponteiros em C\n',
      );
      final r = await repo.carregar();
      final shellcode = achar(r, 'Shellcode');
      expect(shellcode.nota, 'Escrever o primeiro');
      expect(shellcode.links, ['https://exemplo.com']);
      expect(r.requisitos(shellcode.id).map((i) => i.titulo), [
        'Ponteiros em C',
      ]);
    },
  );
}
