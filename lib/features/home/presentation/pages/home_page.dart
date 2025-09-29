import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AuthBloc _authBloc;
  late final EventsBloc _eventsBloc;
  late final ClubsBloc _clubsBloc;

  ClubEntity? _club;

  @override
  void initState() {
    _authBloc = context.getIt.get<AuthBloc>();
    _eventsBloc = context.getIt.get<EventsBloc>();
    _clubsBloc = context.getIt.get<ClubsBloc>();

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
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr is SuccessAuthState ||
          curr is SuccessUpdateState ||
          curr is SuccessUpdateUserState,
      listener: (context, state) {
        final user = state is SuccessAuthState
            ? state.user
            : state is SuccessUpdateUserState
            ? state.user
            : null;

        if (user != null) {
          _eventsBloc.add(GetEvents(clubId: user.clubId ?? ''));
          _clubsBloc.add(GetClubByIdEvent(clubId: user.clubId ?? ''));
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        bloc: _authBloc,
        builder: (context, state) {
          final user = state is SuccessAuthState
              ? state.user
              : state is SuccessUpdateUserState
              ? state.user
              : null;

          if (state is SuccessLogoutState) {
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
            drawer: BlocBuilder<ClubsBloc, ClubsState>(
              bloc: _clubsBloc,
              builder: (context, state) {
                _club = state is SuccessClubByIdState ? state.club : _club;

                return Drawer(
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
                        otherAccountsPictures: [
                          if (_club?.logoUrl != null) ...[
                            Image.network(_club!.logoUrl!),
                          ] else ...[
                            Image.asset(
                              'assets/images/logo.png',
                              color: GestClubColors.backgroundLighter,
                            ),
                          ],
                        ],
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            GestClubListTile(
                              leading: Icon(Icons.schedule),
                              title: Text(
                                AppLocalizations.of(
                                  context,
                                )!.homeDrawerAgendamentos,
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
                                  extra: user as UserEntity,
                                );
                              },
                            ),
                            GestClubListTile(
                              leading: Icon(Icons.payment),
                              title: Text(
                                AppLocalizations.of(
                                  context,
                                )!.homeDrawerPagamentos,
                                style: GestClubTypography.body,
                              ),
                              onTap: () {
                                context.pop();
                                context.pushNamed(
                                  GestClubConstants.pathPaymentsHistory,
                                  extra: {
                                    'user': user ?? '',
                                    'club': _club ?? '',
                                  },
                                );
                              },
                            ),
                            if (user?.category == CategoryType.admin)
                              GestClubListTile(
                                leading: Icon(Icons.admin_panel_settings),
                                title: Text(
                                  'Adminstração',
                                  style: GestClubTypography.body,
                                ),
                                onTap: () {
                                  context.pop();
                                  context.pushNamed(
                                    GestClubConstants.pathAdmin,
                                    extra: {
                                      'user': user ?? '',
                                      'club': _club ?? '',
                                    },
                                  );
                                },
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
                );
              },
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
                          GestClubCardShimmer(isEvent: true),
                          GestClubCardShimmer(isEvent: true),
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
                      child: Wrap(
                        spacing: GestClubSizes.eight,
                        runSpacing: GestClubSizes.eight,
                        runAlignment: WrapAlignment.center,
                        children: events.map((EventsEntity event) {
                          return GestClubCard(
                            title: event.title,
                            description: event.description,
                            icon: event.type == EventType.event
                                ? Icons.event
                                : Icons.article,
                            imageUrl: event.image,
                            date: event.date?.formatDate(),
                            isEvent: true,
                            onPressed: () => openLink(event.url),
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
      ),
    );
  }

  Future<void> openLink(String? url) async {
    if (url == null || url.isEmpty) return;

    final uri = Uri.parse(url);

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(context)!.homeOpenLinkEventError,
          backgroundColor: GestClubColors.red,
        );
      });
    }
  }
}
