import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../atualizacao/atualizador.dart';
import '../../atualizacao/versao.dart';

sealed class EstadoDaAtualizacao {
  const EstadoDaAtualizacao();
}

/// Build de desenvolvimento, sem número de versão: não há o que comparar.
final class SemVersao extends EstadoDaAtualizacao {
  const SemVersao();
}

final class Parado extends EstadoDaAtualizacao {
  const Parado();
}

final class Verificando extends EstadoDaAtualizacao {
  const Verificando();
}

final class EmDia extends EstadoDaAtualizacao {
  const EmDia();
}

final class Disponivel extends EstadoDaAtualizacao {
  const Disponivel(this.lancamento);
  final Lancamento lancamento;
}

final class Instalando extends EstadoDaAtualizacao {
  const Instalando(this.lancamento);
  final Lancamento lancamento;
}

final class Falhou extends EstadoDaAtualizacao {
  const Falhou(this.mensagem, {this.lancamento});
  final String mensagem;

  /// Presente se a falha foi ao instalar, para tentar de novo.
  final Lancamento? lancamento;
}

final versaoDoAppProvider = Provider<Versao?>((ref) => versaoDoApp);

final atualizadorProvider = Provider<Atualizador>((ref) => Atualizador());

/// Fecha o app depois que o instalador assume. Trocado nos testes.
final sairProvider = Provider<void Function()>(
  (ref) =>
      () => exit(0),
);

final atualizacaoProvider = NotifierProvider<Atualizacao, EstadoDaAtualizacao>(
  Atualizacao.new,
);

/// Confere uma vez ao abrir o app, em silêncio, e quando o usuário pedir.
class Atualizacao extends Notifier<EstadoDaAtualizacao> {
  @override
  EstadoDaAtualizacao build() {
    if (ref.watch(versaoDoAppProvider) == null) return const SemVersao();
    Future.microtask(() => verificar(silencioso: true));
    return const Parado();
  }

  /// Em silêncio, uma falha de rede não aparece: só some o aviso.
  Future<void> verificar({bool silencioso = false}) async {
    final atual = ref.read(versaoDoAppProvider);
    if (atual == null || state is Verificando || state is Instalando) return;
    state = const Verificando();
    try {
      final ultimo = await ref.read(atualizadorProvider).buscarUltimo();
      if (!ref.mounted) return;
      state = ultimo != null && ultimo.versao.maisNovaQue(atual)
          ? Disponivel(ultimo)
          : const EmDia();
    } on Object {
      if (!ref.mounted) return;
      state = silencioso
          ? const Parado()
          : const Falhou('Não foi possível verificar agora.');
    }
  }

  Future<void> instalar(Lancamento lancamento) async {
    state = Instalando(lancamento);
    try {
      final fim = await ref.read(atualizadorProvider).instalar(lancamento);
      if (fim == FimDaInstalacao.reiniciar) {
        ref.read(sairProvider)();
      } else if (ref.mounted) {
        state = Disponivel(lancamento);
      }
    } on Object {
      if (!ref.mounted) return;
      state = Falhou(
        'Não foi possível instalar agora.',
        lancamento: lancamento,
      );
    }
  }
}
