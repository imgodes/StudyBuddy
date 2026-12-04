import '../domain/domain.dart';
import 'banco.dart';
import 'roadmap_repositorio.dart';

/// Grava o roadmap de exemplo: Lowlevel, Forense e Pentest.
///
/// As datas são relativas a [agora]. Ou grava tudo, ou nada.
Future<void> semear(Banco banco, DateTime agora) =>
    banco.transaction(() => _Seed(RoadmapRepositorio(banco), agora).gravar());

class _Seed {
  _Seed(this._repo, this._agora);

  final RoadmapRepositorio _repo;
  final DateTime _agora;

  SemanaIso get _semana => SemanaIso.de(_agora);

  DateTime _semanasAtras(int semanas) =>
      DateTime(_agora.year, _agora.month, _agora.day - 7 * semanas, 12);

  Future<void> gravar() async {
    // Lowlevel
    final lowlevel = await _objetivo('Lowlevel');
    final fundamentos = await _fonte(
      lowlevel,
      TipoFonte.curso,
      'C: fundamentos',
      (i) => i.comStatus(Status.concluido, _semanasAtras(12)),
    );
    final ponteiros = await _fonte(lowlevel, TipoFonte.curso, 'Ponteiros em C');
    final assembly = await _fonte(lowlevel, TipoFonte.curso, 'Assembly x86');
    final reversa = await _fonte(
      lowlevel,
      TipoFonte.curso,
      'Engenharia reversa',
    );
    for (final (n, titulo) in [
      'Variáveis e memória',
      'Arrays',
      'Strings',
      'Funções e pilha',
    ].indexed) {
      await _modulo(
        ponteiros,
        'Módulo ${n + 1}: ${titulo.toLowerCase()}',
        (i) => i.comStatus(Status.concluido, _semanasAtras(6 - n)),
      );
    }
    final modulo5 = await _modulo(
      ponteiros,
      'Módulo 5: ponteiros',
      (i) => i.planejadoPara(_semana, dias: const [DiaSemana.segunda]),
    );
    await _microtask(
      modulo5,
      'Aula 21: ponteiros e arrays',
      (i) => i.comStatus(Status.concluido, _agora),
    );
    await _microtask(modulo5, 'Aula 22: aritmética de ponteiros');
    await _microtask(modulo5, 'Exercícios do módulo');
    await _microtask(modulo5, 'Escrever um resumo');
    await _modulo(ponteiros, 'Módulo 6: structs e memória');
    await _modulo(ponteiros, 'Módulo 7: alocação dinâmica');
    await _modulo(ponteiros, 'Módulo 8: arquivos');
    await _modulo(ponteiros, 'Módulo 9: depuração');

    await _fonte(
      lowlevel,
      TipoFonte.livro,
      'Computer Systems',
      (i) => i
          .comStatus(Status.emAndamento, _semanasAtras(1))
          .planejadoPara(_semana.anterior, dias: const [DiaSemana.quinta]),
    );
    await _fonte(
      lowlevel,
      TipoFonte.artigo,
      'Smashing the Stack for Fun and Profit',
      (i) => i.planejadoPara(_semana, dias: const [DiaSemana.sabado]),
    );
    final shell = await _fonte(lowlevel, TipoFonte.projeto, 'Mini shell em C');
    await _modulo(shell, 'Marco 1: ler e interpretar comandos');
    await _modulo(shell, 'Marco 2: fork e exec');
    await _modulo(shell, 'Marco 3: pipes e redirecionamento');
    await _modulo(shell, 'Publicar um post no blog sobre o projeto');

    // Forense
    final forense = await _objetivo('Forense');
    final memoria = await _fonte(
      forense,
      TipoFonte.curso,
      'Memória',
      (i) => i.comStatus(Status.emPausa, _semanasAtras(6)),
    );
    final analise = await _fonte(
      forense,
      TipoFonte.curso,
      'Análise de memória',
    );
    for (var n = 1; n <= 8; n++) {
      await _modulo(
        memoria,
        'Módulo $n',
        n <= 3
            ? (i) => i.comStatus(Status.concluido, _semanasAtras(10 - n))
            : null,
      );
    }

    // Pentest
    final pentest = await _objetivo('Pentest');
    final redes = await _fonte(
      pentest,
      TipoFonte.curso,
      'Redes (base)',
      (i) => i.comStatus(Status.concluido, _semanasAtras(9)),
    );
    final ad = await _fonte(pentest, TipoFonte.curso, 'Active Directory');
    final pos = await _fonte(pentest, TipoFonte.curso, 'Pós-exploração');
    final subredes = await _fonte(
      pentest,
      TipoFonte.artigo,
      'Redes: sub-redes avançadas',
    );
    for (final (n, titulo) in ['Estrutura do domínio', 'Kerberos'].indexed) {
      await _modulo(
        ad,
        titulo,
        (i) => i.comStatus(Status.concluido, _semanasAtras(4 - n)),
      );
    }
    await _modulo(
      ad,
      'Lab AD: enumeração',
      (i) => i
          .comStatus(Status.emAndamento, _semanasAtras(1))
          .planejadoPara(_semana, dias: const [DiaSemana.quarta]),
    );
    await _modulo(ad, 'Movimentação lateral');
    await _modulo(ad, 'Relatório do laboratório');

    for (final aresta in [
      Aresta.requisito(fundamentos, ponteiros),
      Aresta.requisito(ponteiros, assembly),
      Aresta.requisito(assembly, reversa),
      Aresta.requisito(memoria, analise),
      Aresta.requisito(redes, ad),
      Aresta.requisito(ad, pos),
      Aresta.requisito(redes, subredes),
      Aresta.relacionado(ponteiros, analise),
      Aresta.relacionado(analise, ad),
    ]) {
      final erro = await _repo.criarAresta(aresta);
      if (erro != null) throw StateError('$aresta: ${erro.mensagem}');
    }
  }

  Future<int> _objetivo(String titulo) => _criar(Nivel.objetivo, titulo);

  Future<int> _fonte(
    int pai,
    TipoFonte tipo,
    String titulo, [
    Item Function(Item)? mudanca,
  ]) => _criar(Nivel.fonte, titulo, pai: pai, tipo: tipo, mudanca: mudanca);

  Future<int> _modulo(int pai, String titulo, [Item Function(Item)? mudanca]) =>
      _criar(Nivel.modulo, titulo, pai: pai, mudanca: mudanca);

  Future<int> _microtask(
    int pai,
    String titulo, [
    Item Function(Item)? mudanca,
  ]) => _criar(Nivel.microtask, titulo, pai: pai, mudanca: mudanca);

  Future<int> _criar(
    Nivel nivel,
    String titulo, {
    int? pai,
    TipoFonte? tipo,
    Item Function(Item)? mudanca,
  }) async {
    final item = await _repo.criarItem(
      nivel: nivel,
      titulo: titulo,
      paiId: pai,
      tipoFonte: tipo,
    );
    if (mudanca != null) await _repo.atualizarItem(item.id, mudanca);
    return item.id;
  }
}
