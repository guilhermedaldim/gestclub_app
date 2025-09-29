import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class SportCubit extends Cubit<SportEntity?> {
  SportCubit() : super(null);

  /// Lista de esportes carregados
  List<SportEntity> sports = [];

  /// Atualiza a lista de esportes
  void setSports(List<SportEntity> newSports) {
    sports = newSports.toSet().toList();
  }

  /// Seleciona um esporte
  void select(SportEntity sport) => emit(sport);

  /// Limpa seleção
  void clear() => emit(null);
}
