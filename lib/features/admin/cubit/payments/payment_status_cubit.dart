import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class PaymentStatusCubit extends Cubit<PaymentStatus> {
  PaymentStatusCubit() : super(PaymentStatus.pending);

  void select(PaymentStatus status) => emit(status);
}
