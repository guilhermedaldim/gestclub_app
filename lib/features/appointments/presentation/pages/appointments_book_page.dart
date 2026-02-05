import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class AppointmentsBookPage extends StatefulWidget {
  final UserEntity user;
  final SpaceEntity space;
  final ClubEntity club;

  const AppointmentsBookPage({
    super.key,
    required this.user,
    required this.space,
    required this.club,
  });

  @override
  State<AppointmentsBookPage> createState() => _AppointmentsBookPageState();
}

class _AppointmentsBookPageState extends State<AppointmentsBookPage> {
  late final AppointmentsBloc _appointmentsBloc;
  late final CalendarCubit _calendarCubit;

  late DateTime _initialDate;

  @override
  void initState() {
    super.initState();
    _calendarCubit = context.getIt.get<CalendarCubit>();

    _initialDate = _calendarCubit.state;

    _appointmentsBloc = context.getIt.get<AppointmentsBloc>()
      ..add(
        AppointmentsEvent.getAppointmentsByDate(
          date: _initialDate,
          spaceId: widget.space.id ?? '',
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.appointmentsBookAppBarTitle,
          style: GestClubTypography.body,
        ),
        centerTitle: true,
      ),
      body: BlocProvider<CalendarCubit>(
        create: (context) => context.getIt.get<CalendarCubit>(),
        child: BlocBuilder<CalendarCubit, DateTime>(
          bloc: _calendarCubit,
          builder: (context, currentDate) {
            return Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Center(
                        child: Chip(
                          labelPadding: EdgeInsets.zero,
                          labelStyle: GestClubTypography.paragraph,
                          label: Text(
                            '${AppLocalizations.of(context)!.appointmentsBookChip} ${widget.space.name}',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Divider(),
                    SizedBox(height: GestClubSizes.eight),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppLocalizations.of(context)!.appointmentsBookData,
                        style: GestClubTypography.body,
                      ),
                    ),
                    const SizedBox(height: GestClubSizes.sixteen),
                    GestClubCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.utc(DateTime.now().year + 1, 12, 31),
                      initialDate: _initialDate,
                      selectedDay: currentDate,
                      onSelectionChanged: (selectedDay) =>
                          _onSelectionChanged(selectedDay),
                    ),
                    Divider(),
                    const SizedBox(height: GestClubSizes.eight),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppLocalizations.of(context)!.appointmentsBookHorario,
                        style: GestClubTypography.body,
                      ),
                    ),
                    const SizedBox(height: GestClubSizes.sixteen),
                    BlocBuilder<AppointmentsBloc, AppointmentsState>(
                      bloc: _appointmentsBloc,
                      builder: (context, state) {
                        if (state is LoadingAppointmentByDateState ||
                            state is LoadingAppointmentCreateState) {
                          return GestClubHoursShimmer();
                        }

                        if (state is ErrorAppointmentByDateState) {
                          return Center(
                            child: Text(
                              state.error!,
                              style: GestClubTypography.body,
                            ),
                          );
                        }

                        if (state is ErrorAppointmentCreateState) {
                          return Center(
                            child: Text(
                              state.error!,
                              style: GestClubTypography.body,
                            ),
                          );
                        }

                        if (state is SuccessAppointmentCreateState) {
                          final appointment = state.appointment;

                          final reservation = {
                            'location': appointment.space.name,
                            'label': DateFormat(
                              'HH:mm',
                            ).format(appointment.date ?? DateTime.now()),
                            'date': appointment.date?.formatFullDateTime(),
                            'reservedBy': appointment.user.name,
                          };

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            showGestClubSnackBar(
                              context: context,
                              message:
                                  '${AppLocalizations.of(context)!.appointmentsBookAgendadoComSucesso} ${currentDate.formatFullDateTime()}',
                              backgroundColor: GestClubColors.green,
                              actionLabel: 'Compartilhar',
                              actionBackgroundColor:
                                  GestClubColors.backgroundLighter,
                              actionTextColor: GestClubColors.green,
                              onActionPressed: () =>
                                  shareReservation(reservation),
                              duration: Duration(seconds: 8),
                            );
                          });

                          // Recarrega os agendamentos para o dia selecionado
                          _appointmentsBloc.add(
                            AppointmentsEvent.getAppointmentsByDate(
                              date: currentDate,
                              spaceId: widget.space.id ?? '',
                            ),
                          );
                        }

                        if (state is SuccessAppointmentByDateState) {
                          // Monte os slots disponíveis para o dia
                          final periodSlots = _buildPeriodSlots(
                            widget.space.availableSlotsForDate(currentDate),
                            state.appointments,
                          );

                          return GestClubHours(
                            periodSlots: periodSlots,
                            onSlotSelected: (slot) =>
                                _onSlotSelected(context, slot),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _onSelectionChanged(DateTime selectedDay) {
    _calendarCubit.onDaySelected(selectedDay);
    _initialDate = selectedDay;

    _appointmentsBloc.add(
      AppointmentsEvent.getAppointmentsByDate(
        date: selectedDay,
        spaceId: widget.space.id ?? '',
      ),
    );
  }

  Map<String, List<Map<String, dynamic>>> _buildPeriodSlots(
    List<Map<String, Map<String, dynamic>>> slots,
    List<AppointmentEntity> appointments,
  ) {
    final now = DateTime.now();
    const int nextDayOpenHour = 18; // 18h

    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final allSlots = slots
        .map((slotMap) {
          final label = slotMap.keys.first;
          final slot = slotMap.values.first;
          final slotStart = slot['start'] as DateTime;
          final slotEnd = slot['end'] as DateTime;

          final slotDay = DateTime(
            slotStart.year,
            slotStart.month,
            slotStart.day,
          );

          // REGRA 1: não mostrar horários no passado (se for hoje)
          if (slotDay == today && slotStart.isBefore(now)) {
            return null;
          }

          // REGRA 2: só abrir amanhã após 18h
          if (slotDay == tomorrow && widget.space.type == SpaceType.court) {
            final openTomorrowAt = DateTime(
              today.year,
              today.month,
              today.day,
              nextDayOpenHour,
            );

            if (now.isBefore(openTomorrowAt)) {
              return null;
            }
          }

          // REGRA 3: bloquear dias depois de amanhã
          if (slotDay.isAfter(tomorrow) &&
              widget.space.type == SpaceType.court) {
            return null;
          }

          final reservedAppointment = appointments
              .where((a) => a.date?.isAtSameMomentAs(slotStart) ?? false)
              .cast<AppointmentEntity?>()
              .toList()
              .firstOrNull;

          return {
            'label': label,
            'start': slotStart,
            'end': slotEnd,
            'isReserved': reservedAppointment != null,
            'reservedBy': reservedAppointment?.user.name,
          };
        })
        .whereType<Map<String, dynamic>>()
        .toList();

    return {
      'Manhã': allSlots.where((date) {
        DateTime dateTime = date['start'] as DateTime;
        return dateTime.hour >= 6 && dateTime.hour < 12;
      }).toList(),
      'Tarde': allSlots.where((date) {
        DateTime dateTime = date['start'] as DateTime;
        return dateTime.hour >= 12 && dateTime.hour < 18;
      }).toList(),
      'Noite': allSlots.where((date) {
        DateTime dateTime = date['start'] as DateTime;
        return dateTime.hour >= 18;
      }).toList(),
    };
  }

  Future<void> _onSlotSelected(
    BuildContext context,
    Map<String, dynamic> slot,
  ) async {
    _calendarCubit.onDaySelected(slot['start']);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AppointmentConfirmationDialog(
          spaceName: widget.space.name,
          date: _calendarCubit.state.formatFullDateTime(),
          onPressedConfirm: () => context.pop(true),
          onPressedCancel: () => context.pop(false),
        );
      },
    );

    if (confirmed == true) {
      _appointmentsBloc.add(
        AppointmentsEvent.createAppointment(
          appointmentEntity: AppointmentEntity(
            id: '',
            user: widget.user,
            userId: widget.user.id,
            spaceId: widget.space.id ?? '',
            space: widget.space,
            date: _calendarCubit.state,
          ),
        ),
      );
    }
  }

  void shareReservation(Map<String, dynamic> reservation) {
    final text =
        '''📅 *Reserva confirmada no ${widget.club.name}!*

📍 Local: ${reservation['location'] ?? 'Gest Club'}
🕒 Horário: ${reservation['label']}
📆 Data: ${reservation['date']}
👤 Reservado por: ${reservation['reservedBy']}

Qualquer coisa me avisa 👍''';

    SharePlus.instance.share(ShareParams(text: text));
  }
}
