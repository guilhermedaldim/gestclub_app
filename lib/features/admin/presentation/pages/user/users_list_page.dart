import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/components/molecules/gest_club_list_tile_shimmer.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class UsersListPage extends StatefulWidget {
  final UserEntity user;

  const UsersListPage({super.key, required this.user});

  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  late UsersBloc _usersBloc;

  @override
  void initState() {
    _usersBloc = context.getIt.get<UsersBloc>()
      ..add(GetUsers(clubId: widget.user.clubId!));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UsersBloc>(
      create: (context) => context.getIt.get<UsersBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Selecionar usuário', style: GestClubTypography.body),
          centerTitle: true,
        ),
        body: BlocBuilder<UsersBloc, UsersState>(
          bloc: _usersBloc,
          builder: (context, state) {
            if (state is LoadingUsersState) {
              return Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  vertical: GestClubSizes.sixteen,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    spacing: GestClubSizes.eight,
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: GestClubListTileShimmer(showLeading: true),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: GestClubListTileShimmer(showLeading: true),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: GestClubListTileShimmer(showLeading: true),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is ErrorUsersState) {
              return Center(
                child: Text(state.error!, style: GestClubTypography.body),
              );
            }

            if (state is SuccessUsersState) {
              return ListView.separated(
                itemCount: state.users.length,
                padding: const EdgeInsets.symmetric(
                  vertical: GestClubSizes.sixteen,
                ),
                separatorBuilder: (_, __) {
                  return const Divider();
                },
                itemBuilder: (context, index) {
                  final user = state.users[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GestClubSizes.sixteen,
                    ),
                    child: GestClubListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.0),
                      title: Text(
                        user?.name ?? '',
                        style: GestClubTypography.paragraph,
                      ),
                      leading: GestClubUserAvatar(
                        text: user?.name?.initials ?? '',
                      ),
                      onTap: () {
                        context
                            .pushNamed(
                              GestClubConstants.adminEditUser,
                              extra: user,
                            )
                            .then((_) {
                              _usersBloc.add(
                                GetUsers(clubId: widget.user.clubId!),
                              );
                            });
                      },
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
