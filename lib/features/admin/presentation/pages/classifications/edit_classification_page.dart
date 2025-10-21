import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EditClassificationPage extends StatefulWidget {
  final UserEntity user;

  const EditClassificationPage({super.key, required this.user});

  @override
  State<EditClassificationPage> createState() => _EditClassificationPageState();
}

class _EditClassificationPageState extends State<EditClassificationPage> {
  late ClassificationsBloc _classificationsBloc;
  late SportCubit _sportCubit;
  late ClassCubit _classCubit;
  late PlayerImageCubit _playerImageCubit;

  final ExpansibleController _sportsController = ExpansibleController();
  final ExpansibleController _classesController = ExpansibleController();
  final ExpansibleController _playersController = ExpansibleController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _classificationsBloc = context.getIt.get<ClassificationsBloc>()
      ..add(GetSportsByClubIdEvent(clubId: widget.user.clubId ?? ''));

    _sportCubit = context.getIt.get<SportCubit>();
    _classCubit = context.getIt.get<ClassCubit>();
    _playerImageCubit = context.getIt.get<PlayerImageCubit>();

    _sportCubit.clear();
    _classCubit.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => context.getIt.get<PlayerImageCubit>(),
      child: BlocListener(
        bloc: _classificationsBloc,
        listener: (context, state) {
          if (state is LoadingUpdateSportState ||
              state is LoadingUpdateClassState ||
              state is LoadingUpdatePlayerState) {
            isLoading = true;
          }

          if (state is ErrorUpdateSportState ||
              state is ErrorUpdatePlayerState ||
              state is ErrorUpdateClassState ||
              state is ErrorDeleteSportState ||
              state is ErrorDeleteClassState ||
              state is ErrorDeletePlayerState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: (state as dynamic).error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessUpdateSportState) {
            _callbackSuccessSport(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesSportsUpdateSuccess,
            );
          }

          if (state is SuccessDeleteSportState) {
            _callbackSuccessSport(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesSportsDeleteSuccess,
            );
          }

          if (state is SuccessUpdateClassState) {
            _callbackSuccessClass(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesClassesUpdateSuccess,
            );
          }

          if (state is SuccessDeleteClassState) {
            _callbackSuccessClass(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesClassesDeleteSuccess,
            );
          }

          if (state is SuccessUpdatePlayerState) {
            _callbackSuccessPlayer(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesPlayersUpdateSuccess,
            );
          }

          if (state is SuccessDeletePlayerState) {
            _callbackSuccessPlayer(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesPlayersDeleteSuccess,
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(
                context,
              )!.adminEditarClassificacoesAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Esportes
                ExpansionTile(
                  controller: _sportsController,
                  title: Text(
                    AppLocalizations.of(
                      context,
                    )!.adminEditarClassificacoesSportsTitle,
                    style: GestClubTypography.headingMedium,
                  ),
                  initiallyExpanded: true,
                  onExpansionChanged: (value) {
                    if (value) {
                      _classificationsBloc.add(
                        GetSportsByClubIdEvent(
                          clubId: widget.user.clubId ?? '',
                        ),
                      );
                    }
                  },
                  children: [
                    BlocBuilder<ClassificationsBloc, ClassificationsState>(
                      bloc: _classificationsBloc,
                      buildWhen: (previous, current) {
                        return current is LoadingSportsByClubIdState ||
                            current is ErrorSportsByClubIdState ||
                            current is SuccessSportsByClubIdState;
                      },
                      builder: (context, state) {
                        if (state is LoadingSportsByClubIdState) {
                          return Padding(
                            padding: const EdgeInsets.all(
                              GestClubSizes.sixteen,
                            ),
                            child: Column(
                              children: [
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                              ],
                            ),
                          );
                        }

                        if (state is ErrorSportsByClubIdState) {
                          return Center(
                            child: Text(
                              state.error!,
                              style: GestClubTypography.body,
                            ),
                          );
                        }

                        if (state is SuccessSportsByClubIdState) {
                          final sports = state.sports;

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: sports.length,
                            separatorBuilder: (_, _) => Divider(),
                            itemBuilder: (context, index) {
                              final sport = sports[index];
                              return ListTile(
                                title: Text(
                                  sport.name,
                                  style: GestClubTypography.body,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () => _editSport(sport),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () => _deleteSport(sport),
                                    ),
                                  ],
                                ),
                                contentPadding: EdgeInsets.only(
                                  left: GestClubSizes.twentyFour,
                                  right: GestClubSizes.sixteen,
                                ),
                                onTap: () {
                                  _sportCubit.select(sport);
                                  _classificationsBloc.add(
                                    GetClassesByClubIdEvent(
                                      clubId: widget.user.clubId ?? '',
                                    ),
                                  );

                                  _sportsController.collapse();
                                  _classesController.expand();
                                },
                              );
                            },
                          );
                        }
                        return SizedBox.shrink();
                      },
                    ),
                  ],
                ),

                /// Classes
                ExpansionTile(
                  controller: _classesController,
                  title: Text(
                    AppLocalizations.of(
                      context,
                    )!.adminEditarClassificacoesClassesTitle,
                    style: GestClubTypography.headingMedium,
                  ),
                  onExpansionChanged: (value) {
                    if (value) {
                      _classificationsBloc.add(
                        GetClassesByClubIdEvent(
                          clubId: widget.user.clubId ?? '',
                        ),
                      );
                    }
                  },
                  children: [
                    BlocBuilder<ClassificationsBloc, ClassificationsState>(
                      bloc: _classificationsBloc,
                      builder: (context, state) {
                        if (state is LoadingClassesByClubIdState) {
                          return Padding(
                            padding: const EdgeInsets.all(
                              GestClubSizes.sixteen,
                            ),
                            child: Column(
                              children: [
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                              ],
                            ),
                          );
                        }

                        if (state is ErrorClassesByClubIdState) {
                          return Center(
                            child: Text(
                              state.error!,
                              style: GestClubTypography.body,
                            ),
                          );
                        }

                        if (state is SuccessClassesByClubIdState) {
                          final selectedSport = _sportCubit.state;
                          final classes = state.classes
                              .where((c) => c.sportId == selectedSport?.id)
                              .toList();

                          if (classes.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(
                                GestClubSizes.sixteen,
                              ),
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                )!.adminEditarClassificacoesClassesEmpty,
                                style: GestClubTypography.body,
                              ),
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: classes.length,
                            separatorBuilder: (_, _) => Divider(),
                            itemBuilder: (context, index) {
                              final classe = classes[index];
                              return ListTile(
                                title: Text(
                                  classe.name,
                                  style: GestClubTypography.body,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () => _editClass(classe),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () => _deleteClass(classe),
                                    ),
                                  ],
                                ),
                                contentPadding: EdgeInsets.only(
                                  left: GestClubSizes.twentyFour,
                                  right: GestClubSizes.sixteen,
                                ),
                                onTap: () {
                                  _classCubit.select(classe);
                                  if (_sportCubit.state?.category == 'tenis') {
                                    _classificationsBloc.add(
                                      GetTennisRankingEvent(
                                        classId: classe.id ?? '',
                                        clubId: widget.user.clubId ?? '',
                                      ),
                                    );
                                  } else {
                                    _classificationsBloc.add(
                                      GetBeachTennisClassificationEvent(
                                        classId: classe.id ?? '',
                                        clubId: widget.user.clubId ?? '',
                                      ),
                                    );
                                  }

                                  _classesController.collapse();
                                  _playersController.expand();
                                },
                              );
                            },
                          );
                        }
                        return SizedBox.shrink();
                      },
                    ),
                  ],
                ),

                /// Jogadores
                ExpansionTile(
                  controller: _playersController,
                  title: Text(
                    AppLocalizations.of(
                      context,
                    )!.adminEditarClassificacoesPlayersTitle,
                    style: GestClubTypography.headingMedium,
                  ),
                  children: [
                    BlocBuilder<ClassificationsBloc, ClassificationsState>(
                      bloc: _classificationsBloc,
                      builder: (context, state) {
                        if (state is LoadingTennisRankingState ||
                            state is LoadingBeachTennisClassificationState) {
                          return Padding(
                            padding: const EdgeInsets.all(
                              GestClubSizes.sixteen,
                            ),
                            child: Column(
                              children: [
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                                GestClubListTileShimmer(
                                  showLeading: false,
                                  showTrailing: true,
                                ),
                              ],
                            ),
                          );
                        }

                        if (state is ErrorBeachTennisClassificationState) {
                          return Padding(
                            padding: const EdgeInsets.all(
                              GestClubSizes.sixteen,
                            ),
                            child: Center(
                              child: Text(
                                state.error!,
                                style: GestClubTypography.body,
                              ),
                            ),
                          );
                        }

                        if (state is ErrorTennisRankingState) {
                          return Padding(
                            padding: const EdgeInsets.all(
                              GestClubSizes.sixteen,
                            ),
                            child: Center(
                              child: Text(
                                state.error!,
                                style: GestClubTypography.body,
                              ),
                            ),
                          );
                        }

                        if (state is SuccessTennisRankingState ||
                            state is SuccessBeachTennisClassificationState) {
                          final players = (state as dynamic).players;
                          if (players.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  GestClubSizes.sixteen,
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.adminEditarClassificacoesPlayersEmpty,
                                  style: GestClubTypography.body,
                                ),
                              ),
                            );
                          }

                          return playersList(players);
                        }

                        return SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget playersList(List<PlayerEntity> players) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: players.length,
      separatorBuilder: (_, _) => Divider(),
      itemBuilder: (context, index) {
        final player = players[index];
        return GestClubListTile(
          leading: GestClubUserAvatar(
            image: player.image,
            text: player.name.initials,
            rank: player.rank,
            showBadge: true,
            showMedal: false,
          ),
          title: Text(player.name, style: GestClubTypography.body),
          subtitle: Text(
            "${AppLocalizations.of(context)!.adminEditarClassificacoesPlayersInputPontos}: ${player.points ?? '-'}",
            style: GestClubTypography.paragraph,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit),
                onPressed: () => _editPlayer(player),
              ),
              IconButton(
                icon: Icon(Icons.delete),
                onPressed: () => _deletePlayer(player),
              ),
            ],
          ),
          contentPadding: EdgeInsets.only(
            left: GestClubSizes.twentyFour,
            right: GestClubSizes.sixteen,
          ),
        );
      },
    );
  }

  void _editSport(SportEntity sport) async {
    await editSportModal(
      context: context,
      sport: sport,
      onSave: (updated) {
        if (updated != sport) {
          _classificationsBloc.add(UpdateSportEvent(sport: updated));
        }
      },
    );
  }

  void _deleteSport(SportEntity sport) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => GestClubDeleteDialog(
        title: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesSportsDeleteTitle,
        content: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesSportsDeleteText,
      ),
    );

    if (confirm == true) {
      _classificationsBloc.add(DeleteSportEvent(id: sport.id ?? ''));
    }
  }

  void _callbackSuccessSport(String message) {
    isLoading = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    //Recarrega a lista de esportes após o update
    _classificationsBloc.add(
      GetSportsByClubIdEvent(clubId: widget.user.clubId ?? ''),
    );
  }

  void _editClass(ClassEntity classe) async {
    await editClassModal(
      context: context,
      classEntity: classe,
      onSave: (updated) {
        if (updated != classe) {
          _classificationsBloc.add(UpdateClassEvent(classe: updated));
        }
      },
    );
  }

  void _deleteClass(ClassEntity classe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => GestClubDeleteDialog(
        title: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesClassesDeleteTitle,
        content: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesClassesDeleteText,
      ),
    );

    if (confirm == true) {
      _classificationsBloc.add(DeleteClassEvent(id: classe.id ?? ''));
    }
  }

  void _callbackSuccessClass(String message) {
    isLoading = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    //Recarrega a lista de classes após o update
    _classificationsBloc.add(
      GetClassesByClubIdEvent(clubId: widget.user.clubId ?? ''),
    );
  }

  void _editPlayer(PlayerEntity player) async {
    await editPlayerModal(
      context: context,
      player: player,
      onSave: (updated) {
        if (updated != player) {
          _classificationsBloc.add(UpdatePlayerEvent(player: updated));
        }
      },
    );
  }

  void _deletePlayer(PlayerEntity player) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => GestClubDeleteDialog(
        title: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesPlayersDeleteTitle,
        content: AppLocalizations.of(
          context,
        )!.adminEditarClassificacoesPlayersDeleteText,
      ),
    );

    if (confirm == true) {
      _classificationsBloc.add(DeletePlayerEvent(id: player.id ?? ''));
    }
  }

  void _callbackSuccessPlayer(String message) {
    isLoading = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    //Recarrega a lista de jogadores após o update
    _classificationsBloc.add(
      GetTennisRankingEvent(
        classId: _classCubit.state?.id ?? '',
        clubId: widget.user.clubId ?? '',
      ),
    );
    _classificationsBloc.add(
      GetBeachTennisClassificationEvent(
        classId: _classCubit.state?.id ?? '',
        clubId: widget.user.clubId ?? '',
      ),
    );
  }

  Future<void> editSportModal({
    required BuildContext context,
    required SportEntity sport,
    required Function(SportEntity updated) onSave,
  }) async {
    final nameController = TextEditingController(text: sport.name);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: GestClubSizes.sixteen,
            right: GestClubSizes.sixteen,
            top: GestClubSizes.twentyFour,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                GestClubSizes.sixteen,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesSportsEditTitle,
                style: GestClubTypography.headingMedium,
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              GestClubInput(
                controller: nameController,
                label: AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesSportsInputNome,
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.min,
                spacing: GestClubSizes.sixteen,
                children: [
                  Flexible(
                    child: GestClubOutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      text: AppLocalizations.of(
                        context,
                      )!.adminEditarClassificacoesButtonCancelar,
                    ),
                  ),
                  BlocBuilder<ClassificationsBloc, ClassificationsState>(
                    bloc: _classificationsBloc,
                    builder: (context, state) {
                      isLoading = state is LoadingUpdateSportState;

                      return Flexible(
                        child: GestClubElevatedButton(
                          onPressed: () {
                            final updated = sport.copyWith(
                              name: nameController.text.trim(),
                            );
                            onSave(updated);
                            Navigator.of(context).pop();
                          },
                          text: AppLocalizations.of(
                            context,
                          )!.adminEditarClassificacoesButtonSalvar,
                          isLoading: isLoading,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> editClassModal({
    required BuildContext context,
    required ClassEntity classEntity,
    required Function(ClassEntity updated) onSave,
  }) async {
    final nameController = TextEditingController(text: classEntity.name);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: GestClubSizes.sixteen,
            right: GestClubSizes.sixteen,
            top: GestClubSizes.twentyFour,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                GestClubSizes.sixteen,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesClassesEditTitle,
                style: GestClubTypography.headingMedium,
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              GestClubInput(
                controller: nameController,
                label: AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesClassesInputNome,
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.min,
                spacing: GestClubSizes.sixteen,
                children: [
                  Flexible(
                    child: GestClubOutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      text: AppLocalizations.of(
                        context,
                      )!.adminEditarClassificacoesButtonCancelar,
                    ),
                  ),
                  BlocBuilder<ClassificationsBloc, ClassificationsState>(
                    bloc: _classificationsBloc,
                    builder: (context, state) {
                      isLoading = state is LoadingUpdateClassState;

                      return Flexible(
                        child: GestClubElevatedButton(
                          onPressed: () {
                            final updated = classEntity.copyWith(
                              name: nameController.text.trim(),
                            );
                            onSave(updated);
                            Navigator.of(context).pop();
                          },
                          text: AppLocalizations.of(
                            context,
                          )!.adminEditarClassificacoesButtonSalvar,
                          isLoading: isLoading,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> editPlayerModal({
    required BuildContext context,
    required PlayerEntity player,
    required Function(PlayerEntity updated) onSave,
  }) async {
    final nameController = TextEditingController(text: player.name);
    final pointsController = TextEditingController(
      text: player.points.toString(),
    );
    final rankController = TextEditingController(text: player.rank.toString());
    _playerImageCubit.setImageUrl(player.image);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: GestClubSizes.sixteen,
            right: GestClubSizes.sixteen,
            top: GestClubSizes.twentyFour,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                GestClubSizes.sixteen,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesPlayersEditTitle,
                style: GestClubTypography.headingMedium,
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              GestClubInput(
                controller: nameController,
                label: AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesPlayersInputNome,
              ),
              const SizedBox(height: GestClubSizes.sixteen),
              GestClubInput(
                controller: pointsController,
                label: AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesPlayersInputPontos,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: GestClubSizes.sixteen),
              GestClubInput(
                controller: rankController,
                label: AppLocalizations.of(
                  context,
                )!.adminEditarClassificacoesPlayersInputRank,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: GestClubSizes.sixteen),
              Text('Imagem do jogador: ', style: GestClubTypography.body),
              SizedBox(height: GestClubSizes.sixteen),
              BlocBuilder<PlayerImageCubit, String?>(
                bloc: _playerImageCubit,
                builder: (context, imageUrl) {
                  return Center(
                    child: InkWell(
                      onTap: () async => await _playerImageCubit.pickLogo(),
                      child: imageUrl == null
                          ? gestClubAppNoImagePreview(
                              context,
                              text: AppLocalizations.of(
                                context,
                              )!.adminEditarClassificacoesPlayersNenhumaImagemSelecionada,
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(
                                GestClubSizes.sixteen,
                              ),
                              child: gestClubAppImagePreview(imageUrl),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: GestClubSizes.twentyFour),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.min,
                spacing: GestClubSizes.sixteen,
                children: [
                  Flexible(
                    child: GestClubOutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      text: AppLocalizations.of(
                        context,
                      )!.adminEditarClassificacoesButtonCancelar,
                    ),
                  ),
                  BlocBuilder<ClassificationsBloc, ClassificationsState>(
                    bloc: _classificationsBloc,
                    builder: (context, state) {
                      isLoading = state is LoadingUpdatePlayerState;

                      return Flexible(
                        child: GestClubElevatedButton(
                          onPressed: () async {
                            final finalImageUrl = await _playerImageCubit
                                .uploadImage(
                                  context: context,
                                  playerId: player.id,
                                );

                            final updated = player.copyWith(
                              name: nameController.text.trim(),
                              points:
                                  int.tryParse(pointsController.text) ??
                                  player.points,
                              rank:
                                  int.tryParse(rankController.text) ??
                                  player.rank,
                              image: finalImageUrl,
                            );
                            onSave(updated);
                            // ignore: use_build_context_synchronously
                            context.pop();
                          },
                          text: AppLocalizations.of(
                            context,
                          )!.adminEditarClassificacoesButtonSalvar,
                          isLoading: isLoading,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
