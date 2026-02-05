import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AppointmentsPage extends StatefulWidget {
  final UserEntity user;
  final ClubEntity? club;

  const AppointmentsPage({super.key, required this.user, required this.club});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final SpacesBloc _spacesBloc;
  late final AppointmentsBloc _appointmentsBloc;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _spacesBloc = context.getIt.get<SpacesBloc>()
      ..add(SpacesEvent.getSpaces(user: widget.user));

    _appointmentsBloc = context.getIt.get<AppointmentsBloc>()
      ..add(AppointmentsEvent.getUserAppointments(userId: widget.user.id));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpacesBloc>(
      create: (context) => context.getIt.get<SpacesBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.appointmentsAppBarTitle,
            style: GestClubTypography.body,
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(
                text: AppLocalizations.of(
                  context,
                )!.appointmentsTabAgendarHorario,
              ),
              Tab(
                text: AppLocalizations.of(
                  context,
                )!.appointmentsTabMeusAgendamentos,
              ),
            ],
            onTap: _onTabPressed,
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            /// --- ABA 1: Agendar horário ---
            BlocBuilder<SpacesBloc, SpacesState>(
              bloc: _spacesBloc,
              builder: (context, state) {
                if (state is LoadingSpacesState) {
                  return Padding(
                    padding: const EdgeInsets.all(GestClubSizes.sixteen),
                    child: SingleChildScrollView(
                      child: Column(
                        spacing: GestClubSizes.eight,
                        children: const [
                          GestClubCardShimmer(),
                          GestClubCardShimmer(),
                          GestClubCardShimmer(),
                        ],
                      ),
                    ),
                  );
                }

                if (state is ErrorSpacesState) {
                  return Center(
                    child: Text(state.error!, style: GestClubTypography.body),
                  );
                }

                if (state is SuccessSpacesState) {
                  return Padding(
                    padding: const EdgeInsets.all(GestClubSizes.sixteen),
                    child: ListView.separated(
                      itemCount: state.spaces.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: GestClubSizes.eight),
                      itemBuilder: (context, index) {
                        final space = state.spaces[index];
                        return GestClubCard(
                          title: space.name,
                          description: space.description,
                          icon: getIcon(type: space.type),
                          imageUrl: space.image,
                          button: GestClubElevatedButton(
                            onPressed: () => context.pushNamed(
                              GestClubConstants.appointmentsBook,
                              extra: {
                                'space': space,
                                'user': widget.user,
                                'club': widget.club,
                              },
                            ),
                            text: AppLocalizations.of(
                              context,
                            )!.appointmentsButtonReservar,
                          ),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),

            /// --- ABA 2: Meus Agendamentos ---
            BlocBuilder<AppointmentsBloc, AppointmentsState>(
              bloc: _appointmentsBloc,
              builder: (context, state) {
                if (state is LoadingAppointmentsState) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(GestClubSizes.sixteen),
                      child: Column(
                        spacing: GestClubSizes.eight,
                        children: const [
                          SizedBox(height: GestClubSizes.sixteen),
                          GestClubAppointmentCardShimmer(),
                          GestClubAppointmentCardShimmer(),
                          SizedBox(height: GestClubSizes.sixteen),
                          GestClubAppointmentCardShimmer(),
                          GestClubAppointmentCardShimmer(),
                        ],
                      ),
                    ),
                  );
                }

                if (state is ErrorAppointmentsState) {
                  return Center(
                    child: Text(state.error!, style: GestClubTypography.body),
                  );
                }

                if (state is SuccessAppointmentsState) {
                  final now = DateTime.now();

                  final upcomingAppointments =
                      state.appointments
                          .where((a) => a.date != null && a.date!.isAfter(now))
                          .toList()
                        ..sort((a, b) => a.date!.compareTo(b.date!));

                  final pastAppointments =
                      state.appointments
                          .where((a) => a.date != null && a.date!.isBefore(now))
                          .toList()
                        ..sort((a, b) => b.date!.compareTo(a.date!));

                  return Padding(
                    padding: const EdgeInsets.all(GestClubSizes.sixteen),
                    child: ListView(
                      children: [
                        if (upcomingAppointments.isNotEmpty) ...[
                          Text(
                            'Próximos agendamentos',
                            style: GestClubTypography.headingMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: GestClubSizes.sixteen),
                          ...upcomingAppointments.map(
                            (appointment) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: GestClubSizes.eight,
                              ),
                              child: GestClubAppointmentCard(
                                spaceName: appointment.space.name,
                                userName: appointment.user.name!,
                                date:
                                    '${AppLocalizations.of(context)!.appointmentsCardData} ${appointment.date?.formatFullDateTime()}.',
                              ),
                            ),
                          ),
                          const SizedBox(height: GestClubSizes.sixteen),
                          Divider(),
                        ],
                        if (pastAppointments.isNotEmpty) ...[
                          SizedBox(height: GestClubSizes.eight),
                          Text(
                            'Agendamentos passados',
                            style: GestClubTypography.headingMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: GestClubSizes.sixteen),
                          ...pastAppointments.map(
                            (appointment) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: GestClubSizes.eight,
                              ),
                              child: GestClubAppointmentCard(
                                spaceName: appointment.space.name,
                                userName: appointment.user.name!,
                                date:
                                    '${AppLocalizations.of(context)!.appointmentsCardData} ${appointment.date?.formatFullDateTime()}.',
                              ),
                            ),
                          ),
                        ],
                        if (upcomingAppointments.isEmpty &&
                            pastAppointments.isEmpty)
                          Center(
                            child: Text(
                              'Nenhum agendamento encontrado.',
                              style: GestClubTypography.body,
                            ),
                          ),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData getIcon({required SpaceType type}) {
    switch (type) {
      case SpaceType.barbecue:
        return Icons.fireplace;
      case SpaceType.court:
        return Icons.sports_tennis;
      case SpaceType.eventHall:
        return Icons.home;
      case SpaceType.field:
        return Icons.sports_soccer;
      case SpaceType.kiosk:
        return Icons.outdoor_grill;
    }
  }

  void _onTabPressed(int value) {
    switch (value) {
      case 0:
        _spacesBloc.add(SpacesEvent.getSpaces(user: widget.user));
        break;
      case 1:
        _appointmentsBloc.add(
          AppointmentsEvent.getUserAppointments(userId: widget.user.id),
        );
        break;
    }
  }
}
