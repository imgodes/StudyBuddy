import 'package:flutter_riverpod/flutter_riverpod.dart';

sealed class Destino {
  const Destino();
}

final class VerSemana extends Destino {
  const VerSemana();
}

final class VerRoadmap extends Destino {
  const VerRoadmap();
}

final class VerObjetivos extends Destino {
  const VerObjetivos();
}

final class VerObjetivo extends Destino {
  const VerObjetivo(this.id, {this.fonte});

  final int id;

  /// Fonte destacada ao abrir.
  final int? fonte;
}

final class VerRetomar extends Destino {
  const VerRetomar();
}

final class VerAjuda extends Destino {
  const VerAjuda();
}

final navegacaoProvider = NotifierProvider<Navegacao, Destino>(Navegacao.new);

class Navegacao extends Notifier<Destino> {
  @override
  Destino build() => const VerSemana();

  void ir(Destino destino) => state = destino;
}
