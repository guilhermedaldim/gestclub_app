import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class HomeClubCubit extends Cubit<ClubEntity?> {
  HomeClubCubit() : super(null);

  void select(ClubEntity club) => emit(club);

  void clear() => emit(null);
}
