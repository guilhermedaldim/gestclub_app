import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class SportsCubit extends Cubit<List<SportEntity>> {
  SportsCubit() : super([]);

  void setSports(List<SportEntity> sports) => emit(sports);

  void addSport(SportEntity sport) => emit([...state, sport]);

  void clear() => emit([]);
}
