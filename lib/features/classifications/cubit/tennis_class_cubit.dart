import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class TennisClassState {
  final ClassEntity? selectedClass;
  final List<ClassEntity> availableClasses;

  TennisClassState({
    required this.selectedClass,
    required this.availableClasses,
  });

  TennisClassState copyWith({
    ClassEntity? selectedClass,
    List<ClassEntity>? availableClasses,
  }) {
    return TennisClassState(
      selectedClass: selectedClass ?? this.selectedClass,
      availableClasses: availableClasses ?? this.availableClasses,
    );
  }
}

class TennisClassCubit extends Cubit<TennisClassState> {
  TennisClassCubit()
    : super(TennisClassState(selectedClass: null, availableClasses: []));

  void setAvailableClasses(List<ClassEntity> classes) {
    emit(
      state.copyWith(
        availableClasses: classes,
        selectedClass: classes.isNotEmpty ? classes.first : null,
      ),
    );
  }

  void changeClass(ClassEntity classOption) =>
      emit(state.copyWith(selectedClass: classOption));
}
