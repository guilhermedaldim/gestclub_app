import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class SpacesListPage extends StatefulWidget {
  final UserEntity user;

  const SpacesListPage({super.key, required this.user});

  @override
  State<SpacesListPage> createState() => _SpacesListPageState();
}

class _SpacesListPageState extends State<SpacesListPage> {
  late SpacesBloc _spacesBloc;

  @override
  void initState() {
    super.initState();
    _spacesBloc = context.getIt.get<SpacesBloc>()
      ..add(GetSpaces(user: widget.user));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.adminGerenciarEspacoTitle,
          style: GestClubTypography.body,
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<SpacesBloc, SpacesState>(
        bloc: _spacesBloc,
        builder: (context, state) {
          if (state is LoadingSpacesState) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: GestClubSizes.sixteen,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: const [
                    GestClubListTileShimmer(showLeading: true),
                    SizedBox(height: GestClubSizes.eight),
                    GestClubListTileShimmer(showLeading: true),
                    SizedBox(height: GestClubSizes.eight),
                    GestClubListTileShimmer(showLeading: true),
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
            final spaces = state.spaces;

            return ListView.separated(
              itemCount: spaces.length,
              padding: const EdgeInsets.symmetric(
                vertical: GestClubSizes.sixteen,
              ),
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final space = spaces[index];
                return GestClubListTile(
                  title: Text(space.name, style: GestClubTypography.body),
                  leading: space.image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(
                            GestClubSizes.twentyFour,
                          ),
                          child: Image.network(
                            space.image!,
                            width: GestClubSizes.fortyEight,
                            height: GestClubSizes.fortyEight,
                            fit: BoxFit.cover,
                          ),
                        )
                      : null,
                  subtitle: space.description != null
                      ? Text(
                          space.description!,
                          style: GestClubTypography.paragraph,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  onTap: () {
                    context
                        .pushNamed(
                          GestClubConstants.adminEditSpace,
                          extra: {
                            'user': widget.user,
                            'space': space,
                            'clubId': widget.user.clubId,
                          },
                        )
                        .then((_) {
                          // Recarrega lista após edição
                          _spacesBloc.add(GetSpaces(user: widget.user));
                        });
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
