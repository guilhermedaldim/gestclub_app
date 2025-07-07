import 'package:flutter_bloc/flutter_bloc.dart';

class FootballYearState {
  final String selectedYear;
  final List<String> availableYears;

  FootballYearState({required this.selectedYear, required this.availableYears});

  FootballYearState copyWith({
    String? selectedYear,
    List<String>? availableYears,
  }) {
    return FootballYearState(
      selectedYear: selectedYear ?? this.selectedYear,
      availableYears: availableYears ?? this.availableYears,
    );
  }
}

class FootballYearCubit extends Cubit<FootballYearState> {
  FootballYearCubit()
    : super(
        FootballYearState(
          selectedYear: DateTime.now().year.toString(),
          availableYears: [],
        ),
      );

  void setAvailableYears(List<String> years) {
    emit(
      state.copyWith(
        availableYears: years,
        selectedYear: years.isNotEmpty ? years.first : state.selectedYear,
      ),
    );
  }

  void changeYear(String year) => emit(state.copyWith(selectedYear: year));
}
