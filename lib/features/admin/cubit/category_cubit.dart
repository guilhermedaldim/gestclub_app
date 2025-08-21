import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class CategoryCubit extends Cubit<CategoryType?> {
  CategoryCubit() : super(CategoryType.partner);

  void select(CategoryType category) => emit(category);
}
