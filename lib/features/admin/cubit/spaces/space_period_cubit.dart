import 'package:flutter_bloc/flutter_bloc.dart';

enum SpacePeriod { morning, afternoon, night }

extension SpacePeriodExtension on SpacePeriod {
  String get text {
    switch (this) {
      case SpacePeriod.morning:
        return 'Manhã';
      case SpacePeriod.afternoon:
        return 'Tarde';
      case SpacePeriod.night:
        return 'Noite';
    }
  }
}

class SpacePeriodCubit extends Cubit<List<SpacePeriod>> {
  SpacePeriodCubit() : super([]);

  void togglePeriod(SpacePeriod period) {
    if (state.contains(period)) {
      emit(List.from(state)..remove(period));
    } else {
      emit(List.from(state)..add(period));
    }
  }

  void clear() => emit([]);

  void setPeriods(List<SpacePeriod> periods) {
    emit(List.from(periods));
  }
}
