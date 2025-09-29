import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class SpaceAllowedCategoryTypeCubit extends Cubit<List<CategoryType>> {
  SpaceAllowedCategoryTypeCubit() : super([]);

  /// Seleciona ou remove uma categoria
  void toggleCategory(CategoryType category) {
    final current = List<CategoryType>.from(state);

    if (current.contains(category)) {
      current.remove(category);
    } else {
      current.add(category);
    }

    emit(current);
  }

  /// Define categorias diretamente
  void setCategories(List<CategoryType> categories) => emit(categories);

  /// Limpa todas as categorias
  void clear() => emit([]);
}
