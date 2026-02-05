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
  late final ClubsBloc _clubsBloc;
  late final HomeNavigationCubit _navCubit;
  late final HomeClubCubit _clubCubit;

  @override
  void initState() {
    super.initState();
    _authBloc = context.getIt.get<AuthBloc>();
    _eventsBloc = context.getIt.get<EventsBloc>();
    _clubsBloc = context.getIt.get<ClubsBloc>();
    _navCubit = context.getIt.get<HomeNavigationCubit>();
    _clubCubit = context.getIt.get<HomeClubCubit>();

    final authLocalDatabase = context.getIt.get<AuthLocalDatabase>();
    authLocalDatabase.getUser().then((userId) {
      if (userId != null) {
        _authBloc.add(CurrentUser());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _navCubit),
        BlocProvider.value(value: _clubCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (prev, curr) =>
                curr is SuccessAuthState ||
                curr is SuccessUpdateState ||
                curr is SuccessUpdateUserState,
            listener: (context, state) {
              final user = switch (state) {
                SuccessAuthState(:final user) => user,
                SuccessUpdateUserState(:final user) => user,
                _ => null,
              };

              if (user != null) {
                _eventsBloc.add(GetEvents(clubId: user.clubId ?? ''));
                _clubsBloc.add(GetClubByIdEvent(clubId: user.clubId ?? ''));
              }
            },
          ),
          BlocListener<ClubsBloc, ClubsState>(
            listener: (context, state) {
              if (state is SuccessClubByIdState) {
                _clubCubit.select(state.club);
              }
            },
          ),
        ],
        child: BlocBuilder<HomeClubCubit, ClubEntity?>(
          builder: (context, club) {
            return BlocBuilder<AuthBloc, AuthState>(
              bloc: _authBloc,
              builder: (context, state) {
                final user = switch (state) {
                  SuccessAuthState(:final user) => user,
                  SuccessUpdateUserState(:final user) => user,
                  _ => null,
                };

                if (state is SuccessLogoutState) {
                  _clubCubit.clear();
                  context.go(GestClubConstants.pathLogin);
                }

                return BlocBuilder<HomeNavigationCubit, int>(
                  builder: (context, index) {
                    return Scaffold(
                      appBar: index == 0
                          ? AppBar(
                              title: Text(
                                AppLocalizations.of(context)!.homeAppBarTitle,
                                style: GestClubTypography.body,
                              ),
                              centerTitle: true,
                              actions: [
                                IconButton(
                                  icon: const Icon(Icons.logout),
                                  onPressed: () =>
                                      _authBloc.add(const AuthEvent.signOut()),
                                ),
                              ],
                              leading: Image.asset(
                                'assets/images/escudo.png',
                                fit: BoxFit.contain,
                              ),
                            )
                          : null,
                      body: user != null
                          ? IndexedStack(
                              index: index,
                              children: [
                                _buildHomeContent(user: user),
                                ClassificationsPage(user: user),
                                AppointmentsPage(user: user, club: club),
                                PaymentsHistoryPage(club: club, user: user),
                                user.category == CategoryType.admin
                                    ? AdminPage(club: club, user: user)
                                    : SizedBox.shrink(),
                              ],
                            )
                          : SizedBox.shrink(),
                      bottomNavigationBar: user == null
                          ? null
                          : BlocBuilder<HomeNavigationCubit, int>(
                              builder: (context, index) {
                                final isAdmin =
                                    user.category == CategoryType.admin;

                                return SizedBox(
                                  height: GestClubSizes.seventyTwo,
                                  child: BottomNavigationBar(
                                    currentIndex: index,
                                    onTap: _navCubit.setIndex,
                                    type: BottomNavigationBarType.fixed,
                                    showUnselectedLabels: false,
                                    items: [
                                      BottomNavigationBarItem(
                                        icon: Icon(Icons.home),
                                        label: AppLocalizations.of(
                                          context,
                                        )!.homeItemHome,
                                      ),
                                      BottomNavigationBarItem(
                                        icon: const Icon(Icons.leaderboard),
                                        label: AppLocalizations.of(
                                          context,
                                        )!.homeItemClassificacoes,
                                      ),
                                      BottomNavigationBarItem(
                                        icon: const Icon(Icons.schedule),
                                        label: AppLocalizations.of(
                                          context,
                                        )!.homeItemAgendamentos,
                                      ),
                                      BottomNavigationBarItem(
                                        icon: const Icon(Icons.payment),
                                        label: AppLocalizations.of(
                                          context,
                                        )!.homeItemPagamentos,
                                      ),
                                      if (isAdmin)
                                        BottomNavigationBarItem(
                                          icon: Icon(
                                            Icons.admin_panel_settings,
                                          ),
                                          label: AppLocalizations.of(
                                            context,
                                          )!.homeItemAdministracao,
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHomeContent({required UserEntity user}) {
    return Column(
      children: [
        BlocBuilder<ClubsBloc, ClubsState>(
          builder: (context, state) {
            if (state is LoadingClubByIdState) {
              return Padding(
                padding: const EdgeInsets.all(GestClubSizes.sixteen),
                child: GestClubUserCardShimmer(),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: GestClubUserCard(
                image: user.image,
                initials: user.name?.initials,
                name: user.name ?? '',
                category: user.category?.translated ?? '',
                clubName: _clubCubit.state?.name ?? '',
                clubLogo: _clubCubit.state?.logoUrl,
              ),
            );
          },
        ),
        Expanded(
          child: BlocBuilder<EventsBloc, EventsState>(
            bloc: _eventsBloc,
            builder: (context, eventsState) {
              if (eventsState is LoadingEventsState) {
                return Padding(
                  padding: const EdgeInsets.only(
                    top: GestClubSizes.eight,
                    right: GestClubSizes.sixteen,
                    left: GestClubSizes.sixteen,
                    bottom: GestClubSizes.sixteen,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: GestClubSizes.eight,
                      children: const [
                        GestClubCardShimmer(isEvent: true),
                        GestClubCardShimmer(isEvent: true),
                      ],
                    ),
                  ),
                );
              }

              if (eventsState is ErrorEventsState) {
                return Center(
                  child: Text(
                    eventsState.error!,
                    style: GestClubTypography.body,
                  ),
                );
              }

              if (eventsState is SuccessEventsState) {
                final events = eventsState.events;

                return SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    top: GestClubSizes.eight,
                    right: GestClubSizes.sixteen,
                    left: GestClubSizes.sixteen,
                    bottom: GestClubSizes.sixteen,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: GestClubSizes.eight,
                        runSpacing: GestClubSizes.eight,
                        children: events.map((event) {
                          return GestClubCard(
                            title: event.title,
                            description: event.description,
                            icon: event.type == EventType.event
                                ? Icons.event
                                : Icons.article,
                            imageUrl: event.image,
                            date: event.date?.formatDate(),
                            isEvent: true,
                            onPressed: () =>
                                GestClubAppOpenlinkService.openLink(
                                  context,
                                  event.url,
                                ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }
}
