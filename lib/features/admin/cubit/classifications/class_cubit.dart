import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class ClassCubit extends Cubit<ClassEntity?> {
  ClassCubit() : super(null);

  /// Lista de classes carregados
  List<ClassEntity> classes = [];

  /// Atualiza a lista de classes
  void setClasses(List<ClassEntity> newClasses) {
    classes = newClasses.toSet().toList();
  }

  void select(ClassEntity c) => emit(c);
  void clear() => emit(null);
}
