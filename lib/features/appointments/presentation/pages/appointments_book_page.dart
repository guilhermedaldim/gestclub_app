import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AppointmentsBookPage extends StatefulWidget {
  final UserEntity user;
  final SpaceEntity space;

  const AppointmentsBookPage({
    super.key,
    required this.user,
    required this.space,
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
          spaceId: widget.space.id,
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
                        AppLocalizations.of(context)!.appointmentsBookHorario,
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
                                  '${AppLocalizations.of(context)!.appointmentsBookAgendadoComSucesso} ${currentDate.formatFullDateTime()}',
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
                          return GestClubHours(
                            space: widget.space,
                            baseDate: currentDate,
                            reservedAppointments: state.appointments,
                            onSlotSelected: (start, end) async {
                              currentDate = start;

                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) {
                                  return AppointmentConfirmationDialog(
                                    spaceName: widget.space.name,
                                    date: start.formatFullDateTime(),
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
                                      spaceId: widget.space.id,
                                      space: widget.space,
                                      date: start,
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
