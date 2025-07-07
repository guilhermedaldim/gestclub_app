import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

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
    _eventsBloc = context.getIt.get<EventsBloc>()..add(EventsEvent.getEvents());

    // Busca os dados do usuário se estiver logado
    final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
    authLocalDatabase.getUser().then((userId) {
      if (userId != null) {
        _authBloc.add(CurrentUser());
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is SuccessAuthState ? state.user : null;

        if (state is LogoutSuccessAuthState) {
          context.go(GestClubConstants.pathLogin);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.homeAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
          ),
          drawer: Drawer(
            child: Column(
              children: [
                UserAccountsDrawerHeader(
                  accountName: Text(
                    user?.name ?? '',
                    style: GestClubTypography.body,
                  ),
                  accountEmail: Text(
                    user?.category?.translated ?? '',
                    style: GestClubTypography.paragraph,
                  ),
                  currentAccountPicture: GestClubUserAvatar(
                    text: user?.name?.initials ?? '',
                  ),
                  currentAccountPictureSize: Size.square(
                    GestClubSizes.sixtyFour,
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      GestClubListTile(
                        leading: Icon(Icons.schedule),
                        title: Text(
                          AppLocalizations.of(context)!.homeDrawerAgendamentos,
                          style: GestClubTypography.body,
                        ),
                        onTap: () {
                          context.pop();
                          context.pushNamed(
                            GestClubConstants.pathAppointments,
                            extra: user as UserEntity,
                          );
                        },
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.leaderboard),
                        title: Text(
                          AppLocalizations.of(
                            context,
                          )!.homeDrawerClassificacoes,
                          style: GestClubTypography.body,
                        ),
                        onTap: () {
                          context.pop();
                          context.pushNamed(
                            GestClubConstants.pathClassifications,
                          );
                        },
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.event),
                        title: Text(
                          AppLocalizations.of(context)!.homeDrawerEventos,
                          style: GestClubTypography.body,
                        ),
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.payment),
                        title: Text(
                          AppLocalizations.of(context)!.homeDrawerPagamentos,
                          style: GestClubTypography.body,
                        ),
                      ),
                    ],
                  ),
                ),
                GestClubListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(
                    AppLocalizations.of(context)!.homeDrawerSair,
                    style: GestClubTypography.body,
                  ),
                  onTap: () => _authBloc.add(const AuthEvent.signOut()),
                ),
              ],
            ),
          ),
          body: BlocBuilder<EventsBloc, EventsState>(
            bloc: _eventsBloc,
            builder: (context, state) {
              if (state is LoadingEventsState) {
                return Padding(
                  padding: const EdgeInsets.all(GestClubSizes.sixteen),
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: GestClubSizes.eight,
                      children: const [
                        GestClubCardShimmer(),
                        GestClubCardShimmer(),
                      ],
                    ),
                  ),
                );
              }

              if (state is ErrorEventsState) {
                return Center(
                  child: Text(state.error!, style: GestClubTypography.body),
                );
              }

              if (state is SuccessEventsState) {
                final events = state.events;

                return Padding(
                  padding: const EdgeInsets.all(GestClubSizes.sixteen),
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
                          date: TimestampSerializer()
                              .fromJson(event.date)
                              .formatDate(),
                        );
                      }).toList(),
                    ),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        );
      },
    );
  }
}
