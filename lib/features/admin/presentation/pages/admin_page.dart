// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AdminPage extends StatefulWidget {
  final UserEntity user;
  final ClubEntity? club;

  const AdminPage({super.key, required this.user, required this.club});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late ClubsBloc _clubsBloc;
  late UsersBloc _usersBloc;
  late ClubEntity? _club;
  late UserEntity? _user;

  @override
  void initState() {
    _clubsBloc = context.getIt.get<ClubsBloc>()
      ..add(GetClubByOwnerUserIdEvent(userId: widget.user.id));
    _usersBloc = context.getIt.get<UsersBloc>();

    _club = widget.club;
    _user = widget.user;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => context.getIt.get<ClubLogoCubit>()),
        BlocProvider(create: (context) => context.getIt.get<UsersBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ClubsBloc, ClubsState>(
            bloc: _clubsBloc,
            listener: (context, state) {
              if (state is SuccessClubByOwnerUserIdState) {
                _club = state.club;
              }
              if (state is SuccessClubByIdState) {
                _club = state.club;
              }
            },
          ),
          BlocListener<UsersBloc, UsersState>(
            bloc: _usersBloc,
            listener: (context, state) {
              if (state is SuccessGetUserByIdState) {
                _user = state.user;
              }
            },
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.adminAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(
              vertical: GestClubSizes.sixteen,
            ),
            children: [
              _buildExpansionTile(
                title: AppLocalizations.of(context)!.adminGerenciarUsuarioTitle,
                leadingIcon: Icons.person,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarUsuarioTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminCreateUser,
                        extra: _user,
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(
                      context,
                    )!.adminEditarUsuarioTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminListUsers,
                        extra: _user,
                      );
                    },
                  ),
                ],
              ),
              Divider(),
              _buildExpansionTile(
                title: AppLocalizations.of(context)!.adminGerenciarClubeTitle,
                leadingIcon: Icons.apartment,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarClubeTitle,
                    onTap: () => createClub(),
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(context)!.adminEditarClubeTitle,
                    onTap: () => editClub(),
                  ),
                ],
              ),
              Divider(),
              _buildExpansionTile(
                title: AppLocalizations.of(context)!.adminGerenciarEventoTitle,
                leadingIcon: Icons.event,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarEventoTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminCreateEvent,
                        extra: _club,
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(context)!.adminEditarEventoTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminListEvents,
                        extra: _club,
                      );
                    },
                  ),
                ],
              ),
              Divider(),
              _buildExpansionTile(
                title: AppLocalizations.of(context)!.adminGerenciarEspacoTitle,
                leadingIcon: Icons.place,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarEspacoTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminCreateSpace,
                        extra: _user,
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(context)!.adminEditarEspacoTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminListSpaces,
                        extra: _user,
                      );
                    },
                  ),
                ],
              ),
              Divider(),
              _buildExpansionTile(
                title: AppLocalizations.of(
                  context,
                )!.adminGerenciarClassificacoesTitle,
                leadingIcon: Icons.leaderboard,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarClassificacoesTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminCreateClassification,
                        extra: _user,
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(
                      context,
                    )!.adminEditarClassificacoesTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminEditClassification,
                        extra: _user,
                      );
                    },
                  ),
                ],
              ),
              Divider(),
              _buildExpansionTile(
                title: AppLocalizations.of(
                  context,
                )!.adminGerenciarPagamentosTitle,
                leadingIcon: Icons.credit_card,
                children: [
                  _buildListTile(
                    icon: Icons.add,
                    title: AppLocalizations.of(
                      context,
                    )!.adminCadastrarPagamentosTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminCreatePayment,
                        extra: _user,
                      );
                    },
                  ),
                  _buildListTile(
                    icon: Icons.edit,
                    title: AppLocalizations.of(
                      context,
                    )!.adminEditarPagamentosTitle,
                    onTap: () {
                      context.pushNamed(
                        GestClubConstants.pathAdminListPayments,
                        extra: _user,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpansionTile({
    required String title,
    required IconData leadingIcon,
    required List<Widget> children,
  }) {
    return ExpansionTile(
      title: Text(title, style: GestClubTypography.body),
      leading: Icon(leadingIcon),
      childrenPadding: const EdgeInsets.symmetric(
        horizontal: GestClubSizes.sixteen,
      ),
      children: children,
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestClubListTile(
      leading: Icon(icon),
      title: Text(title, style: GestClubTypography.body),
      onTap: onTap,
    );
  }

  void createClub() {
    final state = _clubsBloc.state;

    if (_user?.clubId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(
            context,
          )!.adminCadastrarClubeUserWithClub,
          backgroundColor: GestClubColors.red,
        );
      });
    } else if (state is SuccessClubByOwnerUserIdState &&
        _user?.id == state.club.ownerUserId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(context)!.adminCadastrarClubeClubAdded,
          backgroundColor: GestClubColors.red,
        );
      });
    } else {
      context.pushNamed(GestClubConstants.adminCreateClub, extra: _user);
    }
  }

  void editClub() {
    if (_user?.clubId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showGestClubSnackBar(
          context: context,
          message: AppLocalizations.of(
            context,
          )!.adminEditarClubeUserWithoutClub,
          backgroundColor: GestClubColors.red,
        );
      });
    } else {
      context.pushNamed(GestClubConstants.adminEditClub, extra: _club);
    }
  }
}
