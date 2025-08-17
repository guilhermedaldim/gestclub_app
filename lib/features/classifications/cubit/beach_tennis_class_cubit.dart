import 'package:flutter_bloc/flutter_bloc.dart';

class BeachTennisClassState {
  final String selectedClass;
  final List<String> availableClasses;

  BeachTennisClassState({
    required this.selectedClass,
    required this.availableClasses,
  });

  BeachTennisClassState copyWith({
    String? selectedClass,
    List<String>? availableClasses,
  }) {
    return BeachTennisClassState(
      selectedClass: selectedClass ?? this.selectedClass,
      availableClasses: availableClasses ?? this.availableClasses,
    );
  }
}

class BeachTennisClassCubit extends Cubit<BeachTennisClassState> {
  BeachTennisClassCubit()
    : super(
        BeachTennisClassState(
          selectedClass: 'Masculino A',
          availableClasses: [],
        ),
      );

  void setAvailableClasses(List<String> classes) {
    emit(
      state.copyWith(
        availableClasses: classes,
        selectedClass: classes.isNotEmpty ? classes.first : state.selectedClass,
      ),
    );
  }

  void changeClass(String classe) =>
      emit(state.copyWith(selectedClass: classe));
}
