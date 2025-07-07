// Exemplo de TennisClassState e TennisClassCubit

import 'package:flutter_bloc/flutter_bloc.dart';

class TennisClassState {
  final String selectedClass;
  final List<String> availableClasses;

  TennisClassState({
    required this.selectedClass,
    required this.availableClasses,
  });

  TennisClassState copyWith({
    String? selectedClass,
    List<String>? availableClasses,
  }) {
    return TennisClassState(
      selectedClass: selectedClass ?? this.selectedClass,
      availableClasses: availableClasses ?? this.availableClasses,
    );
  }
}

class TennisClassCubit extends Cubit<TennisClassState> {
  TennisClassCubit()
    : super(TennisClassState(selectedClass: 'A', availableClasses: []));

  void setAvailableClasses(List<String> classes) {
    emit(
      state.copyWith(
        availableClasses: classes,
        selectedClass: classes.isNotEmpty ? classes.first : state.selectedClass,
      ),
    );
  }

  void changeClass(String className) =>
      emit(state.copyWith(selectedClass: className));
}
