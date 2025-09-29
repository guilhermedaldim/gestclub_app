import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentDateCubit extends Cubit<DateTime?> {
  PaymentDateCubit() : super(null);

  void select(DateTime date) => emit(date);

  void clear() => emit(null);
}
