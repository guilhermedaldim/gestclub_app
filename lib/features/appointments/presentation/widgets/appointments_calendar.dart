import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AppointmentsCalendar extends StatefulWidget {
  final UserEntity user;
  final SpaceEntity space;

  const AppointmentsCalendar({
    super.key,
    required this.user,
    required this.space,
  });

  @override
  State<AppointmentsCalendar> createState() => _AppointmentsCalendarState();
}

class _AppointmentsCalendarState extends State<AppointmentsCalendar> {
  late final AppointmentsBloc _appointmentsBloc;
  late final CalendarCubit _calendarCubit;

  late DateTime _initialDate;

  @override
  void initState() {
    super.initState();

    _initialDate = DateTime.now();

    _appointmentsBloc = context.getIt.get<AppointmentsBloc>()
      ..add(
        AppointmentsEvent.getAppointmentsByDate(
          date: _initialDate,
          spaceId: widget.space.id,
        ),
      );

    _calendarCubit = context.getIt.get<CalendarCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Escolha Data e Horário', style: GestClubTypography.body),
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
                            'Agendando horário em: ${widget.space.name}',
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
                        'Selecione uma data:',
                        style: GestClubTypography.body,
                      ),
                    ),
                    const SizedBox(height: GestClubSizes.sixteen),
                    GestClubCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.utc(DateTime.now().year + 2, 12, 31),
                      initialDate: DateTime.now(),
                      selectedDay: currentDate,
                      onSelectionChanged: (DateTime selectedDay) {
                        _calendarCubit.onDaySelected(selectedDay);
                        _initialDate = selectedDay;
                        _appointmentsBloc.add(
                          AppointmentsEvent.getAppointmentsByDate(
                            date: selectedDay,
                            spaceId: widget.space.id,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: GestClubSizes.sixteen),
                    Divider(),
                    const SizedBox(height: GestClubSizes.eight),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Selecione um horário:',
                        style: GestClubTypography.body,
                      ),
                    ),
                    const SizedBox(height: GestClubSizes.sixteen),
                    BlocBuilder<AppointmentsBloc, AppointmentsState>(
                      bloc: _appointmentsBloc,
                      builder: (context, state) {
                        if (state is LoadingAppointmentByDataState ||
                            state is LoadingAppointmentCreateState) {
                          return GestClubHoursShimmer();
                        }

                        if (state is ErrorAppointmentByDataState) {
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
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            showGestClubSnackBar(
                              context: context,
                              message:
                                  'Agendamento realizado com sucesso para o dia ${currentDate.formatFullDateTime()}',
                              backgroundColor: GestClubColors.green,
                            );
                          });

                          // Recarrega os agendamentos para o dia selecionado
                          _appointmentsBloc.add(
                            AppointmentsEvent.getAppointmentsByDate(
                              date: currentDate,
                              spaceId: widget.space.id,
                            ),
                          );
                        }

                        if (state is SuccessAppointmentByDataState) {
                          final appointments = state.appointments;

                          final reservedAppointments = appointments
                              .where((a) => isSameDay(a.date, _initialDate))
                              .toList();

                          final reservedHoursMap = {
                            for (var a in reservedAppointments)
                              a.date.hour: a.user.name,
                          };

                          final availableHours = List.generate(
                            18,
                            (index) => index + 6,
                          ); // 6h–21h

                          //TODO regra vai alterar dependendendo do type de space

                          return GestClubHours(
                            availableHours: availableHours,
                            reservedHoursMap: reservedHoursMap,
                            onHourSelected: (int hour) async {
                              final selectedDate = DateTime(
                                currentDate.year,
                                currentDate.month,
                                currentDate.day,
                                hour,
                              );

                              currentDate = selectedDate;

                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    title: const Text(
                                      'Confirmação de agendamento',
                                      style: GestClubTypography.headingMedium,
                                    ),
                                    content: Text(
                                      'Tem certeza que deseja reservar ${widget.space.name} para o dia '
                                      '${selectedDate.formatFullDateTime()}?',
                                      style: GestClubTypography.body,
                                    ),
                                    actions: [
                                      GestClubElevatedButton.red(
                                        onPressed: () => context.pop(false),
                                        text: 'Cancelar',
                                      ),
                                      SizedBox(height: GestClubSizes.eight),
                                      GestClubElevatedButton.green(
                                        onPressed: () => context.pop(true),
                                        text: 'Confirmar',
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (confirmed == true) {
                                _appointmentsBloc.add(
                                  AppointmentsEvent.createAppointment(
                                    appointmentEntity: AppointmentEntity(
                                      id: '',
                                      user: widget.user,
                                      spaceId: widget.space.id,
                                      space: widget.space,
                                      date: selectedDate,
                                    ),
                                  ),
                                );
                              }
                            },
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
}
