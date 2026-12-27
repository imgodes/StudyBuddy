import '../../data/roadmap_repositorio.dart';
import '../../domain/domain.dart';

/// O que se preenche ao criar ou editar um item.
typedef DadosDoItem = ({
  String titulo,
  TipoFonte? tipo,
  String? nota,
  List<String> links,
});

/// O que o usuário pode fazer com um item a partir das telas.
class Acoes {
  const Acoes(this._repo, {required this._agora});

  final RoadmapRepositorio _repo;
  final DateTime Function() _agora;

  Future<void> marcarStatus(int id, Status status) =>
      _repo.atualizarItem(id, (i) => i.comStatus(status, _agora()));

  /// Planejar algo em pausa também o retoma, com o progresso guardado.
  Future<void> planejar(
    int id,
    SemanaIso semana, {
    Iterable<DiaSemana> dias = const [],
  }) => _repo.atualizarItem(id, (i) {
    final ativo = i.status == Status.emPausa
        ? i.comStatus(Status.emAndamento, _agora())
        : i;
    return ativo.planejadoPara(semana, dias: dias);
  });

  Future<void> trazerParaEstaSemana(int id) =>
      planejar(id, SemanaIso.de(_agora()));

  Future<void> devolverAoRoadmap(int id) =>
      _repo.atualizarItem(id, (i) => i.semPlano());

  /// Desfaz um plano: o item volta a ser como era.
  Future<void> restaurar(Item antes) =>
      _repo.atualizarItem(antes.id, (_) => antes);

  Future<void> informarProgresso(int id, double valor) =>
      _repo.atualizarItem(id, (i) => i.comProgresso(valor, _agora()));

  Future<Item> criarObjetivo(String titulo) =>
      _repo.criarItem(nivel: Nivel.objetivo, titulo: titulo);

  Future<Item> criarFonte(int objetivo, TipoFonte tipo, String titulo) =>
      _repo.criarItem(
        nivel: Nivel.fonte,
        paiId: objetivo,
        tipoFonte: tipo,
        titulo: titulo,
      );

  Future<Item> criarModulo(int fonte, String titulo) =>
      _repo.criarItem(nivel: Nivel.modulo, paiId: fonte, titulo: titulo);

  Future<Item> criarMicrotask(int modulo, String titulo) =>
      _repo.criarItem(nivel: Nivel.microtask, paiId: modulo, titulo: titulo);

  Future<void> editar(int id, DadosDoItem dados) => _repo.atualizarItem(
    id,
    (i) => i.editado(
      titulo: dados.titulo,
      tipoFonte: dados.tipo,
      nota: dados.nota,
      links: dados.links,
    ),
  );

  Future<void> excluir(int id) => _repo.excluirItem(id);

  Future<void> importar(PlanoDeImportacao plano) =>
      _repo.importar(plano, _agora());

  Future<int> criarEtapa(int objetivo, String titulo, {String? nota}) =>
      _repo.criarEtapa(objetivo, titulo, nota: nota);

  Future<void> editarEtapa(int id, {required String titulo, String? nota}) =>
      _repo.editarEtapa(id, titulo: titulo, nota: nota);

  Future<void> excluirEtapa(int id) => _repo.excluirEtapa(id);

  Future<void> ordenarEtapas(List<int> ids) => _repo.ordenarEtapas(ids);

  Future<void> definirPassos(int etapa, List<Passo> passos) =>
      _repo.definirPassos(etapa, passos);

  Future<ErroAresta?> ligar(Aresta aresta) => _repo.criarAresta(aresta);

  Future<void> desligar(Aresta aresta) => _repo.removerAresta(aresta);
}
