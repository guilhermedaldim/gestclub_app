import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class SpaceTypeCubit extends Cubit<SpaceType?> {
  SpaceTypeCubit() : super(SpaceType.court);

  void select(SpaceType type) => emit(type);
}
