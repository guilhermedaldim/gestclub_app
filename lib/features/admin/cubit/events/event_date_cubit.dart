import 'package:flutter_bloc/flutter_bloc.dart';

class EventDateCubit extends Cubit<DateTime?> {
  EventDateCubit() : super(null);

  void setDate(DateTime date) => emit(date);

  void clearDate() => emit(null);
}
