import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class PaymentUserCubit extends Cubit<UserEntity?> {
  PaymentUserCubit() : super(null);

  void select(UserEntity user) => emit(user);

  void clear() => emit(null);
}
