import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/abrir_banco.dart';
import '../../data/banco.dart';
import '../../data/roadmap_repositorio.dart';
import '../../domain/domain.dart';
import 'acoes.dart';

final bancoProvider = Provider<Banco>((ref) {
  final banco = abrirBanco();
  ref.onDispose(banco.close);
  return banco;
});

final repositorioProvider = Provider<RoadmapRepositorio>(
  (ref) => RoadmapRepositorio(ref.watch(bancoProvider)),
);

/// Hora local, trocável nos testes.
final relogioProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final acoesProvider = Provider<Acoes>(
  (ref) =>
      Acoes(ref.watch(repositorioProvider), agora: ref.watch(relogioProvider)),
);

/// Um erro do banco aparece na tela em vez de ser repetido em silêncio.
final roadmapProvider = StreamProvider<Roadmap>(
  (ref) => ref.watch(repositorioProvider).observar(),
  retry: (_, _) => null,
);

/// Semana de hoje. Acompanha a virada com o app aberto, sem gravar nada.
final semanaAtualProvider = NotifierProvider<SemanaAtual, SemanaIso>(
  SemanaAtual.new,
);

class SemanaAtual extends Notifier<SemanaIso> {
  @override
  SemanaIso build() {
    final agora = ref.watch(relogioProvider);
    final timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => state = SemanaIso.de(agora()),
    );
    ref.onDispose(timer.cancel);
    return SemanaIso.de(agora());
  }
}

/// Semana aberta na tela. Começa na atual e volta para ela quando a semana
/// vira.
final semanaVistaProvider = NotifierProvider<SemanaVista, SemanaIso>(
  SemanaVista.new,
);

class SemanaVista extends Notifier<SemanaIso> {
  @override
  SemanaIso build() => ref.watch(semanaAtualProvider);

  void anterior() => state = state.anterior;
  void proxima() => state = state.proxima;
  void voltarParaAtual() => state = ref.read(semanaAtualProvider);
}

final planejamentoProvider = Provider<AsyncValue<Planejamento>>((ref) {
  final atual = ref.watch(semanaAtualProvider);
  return ref
      .watch(roadmapProvider)
      .whenData((roadmap) => Planejamento(roadmap, atual: atual));
});
