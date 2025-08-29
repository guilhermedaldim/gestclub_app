import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class UserCategoryCubit extends Cubit<CategoryType?> {
  UserCategoryCubit() : super(CategoryType.partner);

  void select(CategoryType category) => emit(category);
}
