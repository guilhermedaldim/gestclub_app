import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_core/gestclub_core.dart';

class EventTypeCubit extends Cubit<EventType?> {
  EventTypeCubit() : super(EventType.event);

  void select(EventType type) => emit(type);
}
