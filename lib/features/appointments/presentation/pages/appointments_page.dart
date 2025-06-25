import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AppointmentsPage extends StatefulWidget {
  final UserEntity user;

  const AppointmentsPage({super.key, required this.user});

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
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => context.go(GestClubConstants.pathHome),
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
            onTap: (value) {
              switch (value) {
                case 0:
                  _spacesBloc.add(SpacesEvent.getSpaces(user: widget.user));
                  break;
                case 1:
                  _appointmentsBloc.add(
                    AppointmentsEvent.getUserAppointments(
                      userId: widget.user.id,
                    ),
                  );
                  break;
              }
            },
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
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
                      separatorBuilder: (_, __) {
                        return const SizedBox(height: GestClubSizes.eight);
                      },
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
                              extra: {'space': space, 'user': widget.user},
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
                          GestClubAppointmentCardShimmer(),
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
                  return Padding(
                    padding: const EdgeInsets.all(GestClubSizes.sixteen),
                    child: ListView.separated(
                      itemCount: state.appointments.length,
                      separatorBuilder: (_, __) {
                        return const SizedBox(height: GestClubSizes.eight);
                      },
                      itemBuilder: (context, index) {
                        final appointment = state.appointments[index];

                        return GestClubAppointmentCard(
                          spaceName: appointment.space.name,
                          userName: appointment.user.name!,
                          date:
                              '${AppLocalizations.of(context)!.appointmentsCardData} ${appointment.date.formatFullDateTime()}.',
                        );
                      },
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
}
