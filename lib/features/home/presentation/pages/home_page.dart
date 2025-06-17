import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AuthBloc _authBloc;
  late final EventsBloc _eventsBloc;

  @override
  void initState() {
    _authBloc = context.getIt.get<AuthBloc>();
    _eventsBloc = context.getIt.get<EventsBloc>();
    _eventsBloc.add(EventsEvent.getEvents());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => context.getIt.get<EventsBloc>(),
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final user = state is SuccessAuthState ? state.user : null;

          if (state is LogoutSuccessAuthState) {
            context.router.go(GestClubConstants.pathLogin);
          }

          return Scaffold(
            appBar: AppBar(
              title: Text('GestClub', style: GestClubTypography.body),
              centerTitle: true,
            ),
            drawer: Drawer(
              child: Column(
                children: [
                  if (user != null) ...[
                    UserAccountsDrawerHeader(
                      accountName: Text(
                        user.name!,
                        style: GestClubTypography.body,
                      ),
                      accountEmail: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: GestClubSizes.eight,
                        children: [
                          Text(user.email, style: GestClubTypography.paragraph),
                          Text(
                            user.category ?? '',
                            style: GestClubTypography.paragraph,
                          ),
                        ],
                      ),
                      currentAccountPicture: GestClubUserAvatar(
                        text: user.name!.initials,
                      ),
                      currentAccountPictureSize: Size.square(
                        GestClubSizes.fortyEight,
                      ),
                    ),
                  ],
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: const [
                        GestClubListTile(
                          leading: Icon(Icons.leaderboard),
                          title: Text(
                            'Ranking',
                            style: GestClubTypography.body,
                          ),
                        ),
                        GestClubListTile(
                          leading: Icon(Icons.schedule),
                          title: Text(
                            'Agendamentos',
                            style: GestClubTypography.body,
                          ),
                        ),
                        GestClubListTile(
                          leading: Icon(Icons.event),
                          title: Text(
                            'Eventos',
                            style: GestClubTypography.body,
                          ),
                        ),
                        GestClubListTile(
                          leading: Icon(Icons.payment),
                          title: Text(
                            'Pagamentos',
                            style: GestClubTypography.body,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestClubListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Sair'),
                    onTap: () => _authBloc.add(const AuthEvent.signOut()),
                  ),
                ],
              ),
            ),
            body: BlocBuilder<EventsBloc, EventsState>(
              builder: (context, state) {
                if (state is LoadingEventsState) {
                  return Column(
                    spacing: GestClubSizes.eight,
                    children: const [
                      GestClubCardShimmer(),
                      GestClubCardShimmer(),
                      GestClubCardShimmer(),
                    ],
                  );
                }

                if (state is ErrorEventsState) {
                  return Center(
                    child: Text(
                      state.error ?? 'Erro ao carregar eventos',
                      style: GestClubTypography.body,
                    ),
                  );
                }

                if (state is SuccessEventsState) {
                  final events = state.events;

                  return Padding(
                    padding: const EdgeInsets.all(GestClubSizes.twelve),
                    child: SingleChildScrollView(
                      child: Column(
                        spacing: GestClubSizes.eight,
                        children: events.map((event) {
                          return GestClubCard(
                            title: event.title,
                            description: event.description,
                            icon: event.type == EventType.event
                                ? Icons.event
                                : Icons.article,
                            imageUrl: event.image,
                            date: TimestampSerializer().fromJson(event.date),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink(); // fallback
              },
            ),
          );
        },
      ),
    );
  }
}
