import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class BeachTennisClassState {
  final ClassEntity? selectedClass;
  final List<ClassEntity> availableClasses;

  BeachTennisClassState({
    required this.selectedClass,
    required this.availableClasses,
  });

  BeachTennisClassState copyWith({
    ClassEntity? selectedClass,
    List<ClassEntity>? availableClasses,
  }) {
    return BeachTennisClassState(
      selectedClass: selectedClass ?? this.selectedClass,
      availableClasses: availableClasses ?? this.availableClasses,
    );
  }
}

class BeachTennisClassCubit extends Cubit<BeachTennisClassState> {
  BeachTennisClassCubit()
    : super(BeachTennisClassState(selectedClass: null, availableClasses: []));

  void setAvailableClasses(List<ClassEntity> classes) {
    emit(
      state.copyWith(
        availableClasses: classes,
        selectedClass: classes.isNotEmpty ? classes.first : null,
      ),
    );
  }

  void changeClass(ClassEntity classe) =>
      emit(state.copyWith(selectedClass: classe));
}
