import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class CreateClassificationPage extends StatefulWidget {
  final UserEntity user;

  const CreateClassificationPage({super.key, required this.user});

  @override
  State<CreateClassificationPage> createState() =>
      _CreateClassificationPageState();
}

class _CreateClassificationPageState extends State<CreateClassificationPage> {
  late ClassificationsBloc _classificationsBloc;
  late SportCubit _sportCubit;
  late ClassCubit _classCubit;
  late PlayerImageCubit _playerImageCubit;

  final _formKey = GlobalKey<FormState>();
  final _formKeyModal = GlobalKey<FormState>();

  final TextEditingController playerNameController = TextEditingController();
  final TextEditingController playerPointsController = TextEditingController();
  final TextEditingController playerRankController = TextEditingController();
  final TextEditingController inputModalController = TextEditingController();

  bool isLoading = false;
  bool isLoadingClasses = false;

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
    _playerImageCubit.clearImage();
    playerNameController.clear();
    playerPointsController.clear();
    playerRankController.clear();
    inputModalController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SportCubit>.value(value: _sportCubit),
        BlocProvider<ClassCubit>.value(value: _classCubit),
        BlocProvider<PlayerImageCubit>.value(value: _playerImageCubit),
      ],
      child: BlocListener<ClassificationsBloc, ClassificationsState>(
        bloc: _classificationsBloc,
        listener: (context, state) {
          if (state is LoadingCreatePlayerState) {
            isLoading = true;
          }

          if (state is LoadingCreateClassState) {
            isLoadingClasses = true;
          }

          if (state is ErrorCreatePlayerState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is ErrorCreateClassState) {
            isLoadingClasses = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is ErrorCreateSportState) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessCreateSportState) {
            // Aqui você já tem o SportEntity com ID
            final newSport = state.sport;

            // Pega a lista atual de esportes do cubit
            final currentSports = List<SportEntity>.from(_sportCubit.sports);

            // Remove qualquer esporte que já tenha a mesma category
            currentSports.removeWhere((s) => s.category == newSport.category);

            // Adiciona o novo esporte
            currentSports.add(newSport);

            // Atualiza o cubit com a lista nova
            _sportCubit.setSports(currentSports);

            // Por fim, seleciona o esporte recém criado
            _sportCubit.select(newSport);

            _classificationsBloc.add(
              GetSportsByClubIdEvent(clubId: widget.user.clubId ?? ''),
            );

            if (_classCubit.state != null) {
              _classificationsBloc.add(
                CreateClassEvent(
                  classe: ClassEntity(
                    name: inputModalController.text.trim(),
                    sportId: newSport.id!,
                    clubId: widget.user.clubId ?? '',
                  ),
                ),
              );
            }
          }

          if (state is SuccessCreateClassState) {
            isLoadingClasses = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminCadastrarClasseSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            if (_sportCubit.state?.category == 'tenis') {
              _classificationsBloc.add(
                GetTennisClassesEvent(sportId: _sportCubit.state?.id ?? ''),
              );
            } else {
              _classificationsBloc.add(
                GetBeachTennisClassesEvent(
                  sportId: _sportCubit.state?.id ?? '',
                ),
              );
            }
          }

          if (state is SuccessCreatePlayerState) {
            isLoading = false;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminCadastrarJogadorSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            playerNameController.clear();
            playerPointsController.clear();
            playerRankController.clear();
            context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(
                context,
              )!.adminCadastrarClassificacaoAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Dropdown de esportes
                    BlocBuilder<ClassificationsBloc, ClassificationsState>(
                      bloc: _classificationsBloc,
                      buildWhen: (previous, current) {
                        return current is LoadingSportsByClubIdState ||
                            current is ErrorSportsByClubIdState ||
                            current is SuccessSportsByClubIdState;
                      },
                      builder: (context, state) {
                        final isLoadingSports =
                            state is LoadingSportsByClubIdState;

                        if (state is SuccessSportsByClubIdState) {
                          var sports = List<SportEntity>.from(state.sports);

                          // Se não tiver esportes cadastrados, adiciona Tennis e Beach Tennis manualmente
                          final fixedSports = [
                            SportEntity(
                              clubId: widget.user.clubId ?? '',
                              name: "Tenis",
                              category: 'tenis',
                            ),
                            SportEntity(
                              clubId: widget.user.clubId ?? '',
                              name: "Beach Tennis",
                              category: 'beach_tennis',
                            ),
                          ];

                          // Adiciona os que ainda não existem no banco
                          for (final fixed in fixedSports) {
                            final exists = sports.any(
                              (s) => s.category == fixed.category,
                            );
                            if (!exists) {
                              sports.add(
                                fixed,
                              ); // id fica null => será criado depois
                            }
                          }

                          _sportCubit.setSports(sports);
                        }

                        return BlocBuilder<SportCubit, SportEntity?>(
                          bloc: _sportCubit,
                          builder: (context, selectedSport) {
                            return DropdownButtonFormField<SportEntity>(
                              initialValue: selectedSport,
                              isExpanded: true,
                              icon: isLoadingSports
                                  ? const SizedBox(
                                      height: GestClubSizes.twentyFour,
                                      width: GestClubSizes.twentyFour,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.0,
                                      ),
                                    )
                                  : const Icon(Icons.arrow_drop_down),
                              items: _sportCubit.sports.map((s) {
                                return DropdownMenuItem<SportEntity>(
                                  value: s,
                                  child: Text(
                                    s.name,
                                    style: GestClubTypography.body.copyWith(
                                      fontWeight: GestClubFontWeights.normal,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  _sportCubit.select(value);

                                  _classCubit.clear();
                                  _classCubit.classes.clear();

                                  if (value.category == 'tenis') {
                                    _classificationsBloc.add(
                                      GetTennisClassesEvent(
                                        sportId: value.id ?? '',
                                      ),
                                    );
                                  } else {
                                    _classificationsBloc.add(
                                      GetBeachTennisClassesEvent(
                                        sportId: value.id ?? '',
                                      ),
                                    );
                                  }
                                }
                              },
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(
                                  context,
                                )!.adminCadastrarEsporteInputNome,
                              ),
                              validator: (value) =>
                                  GestClubAppValidators.genericValidator(
                                    value?.name,
                                    AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEsporteInputNomeValidator,
                                  ),
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: GestClubSizes.sixteen),

                    /// Dropdown de classes
                    BlocBuilder<ClassificationsBloc, ClassificationsState>(
                      bloc: _classificationsBloc,
                      buildWhen: (previous, current) {
                        return current is LoadingClassesByClubIdState ||
                            current is LoadingBeachTennisClassesState ||
                            current is LoadingTennisClassesState ||
                            current is ErrorSportsByClubIdState ||
                            current is SuccessSportsByClubIdState ||
                            current is SuccessTennisClassesState ||
                            current is SuccessBeachTennisClassesState;
                      },
                      builder: (context, state) {
                        final isLoadingClasses =
                            state is LoadingClassesByClubIdState ||
                            state is LoadingBeachTennisClassesState ||
                            state is LoadingTennisClassesState;

                        if (state is SuccessTennisClassesState) {
                          _classCubit.setClasses(state.classes);
                        } else if (state is SuccessBeachTennisClassesState) {
                          _classCubit.setClasses(state.classes);
                        }

                        return BlocBuilder<ClassCubit, ClassEntity?>(
                          bloc: _classCubit,
                          builder: (context, selectedClass) {
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: GestClubSizes.eight,
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<ClassEntity>(
                                    initialValue: selectedClass,
                                    isExpanded: true,
                                    icon: isLoadingClasses
                                        ? const SizedBox(
                                            height: GestClubSizes.twentyFour,
                                            width: GestClubSizes.twentyFour,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.0,
                                            ),
                                          )
                                        : const Icon(Icons.arrow_drop_down),
                                    items: _classCubit.classes.map((c) {
                                      return DropdownMenuItem<ClassEntity>(
                                        value: c,
                                        child: Text(
                                          c.name,
                                          style: GestClubTypography.body
                                              .copyWith(
                                                fontWeight:
                                                    GestClubFontWeights.normal,
                                              ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) async {
                                      if (value == null) return;
                                      _classCubit.select(value);
                                    },
                                    decoration: InputDecoration(
                                      labelText: "Classe",
                                    ),
                                    validator: (value) {
                                      if (value == null) {
                                        return AppLocalizations.of(
                                          context,
                                        )!.adminCadastrarClasseInputNomeValidator;
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                IconButton.outlined(
                                  onPressed: () async {
                                    final newClassName =
                                        await showModalBottomSheet<String>(
                                          context: context,
                                          isScrollControlled: true,
                                          builder: (context) =>
                                              createClassModal,
                                        );

                                    if (newClassName != null) {
                                      final selectedSport = _sportCubit.state;

                                      if (selectedSport != null &&
                                          selectedSport.id != null) {
                                        // Cria a classe no banco
                                        _classificationsBloc.add(
                                          CreateClassEvent(
                                            classe: ClassEntity(
                                              sportId: selectedSport.id!,
                                              name: newClassName,
                                              clubId: widget.user.clubId ?? '',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  icon: Icon(Icons.add),
                                  style: IconButton.styleFrom(
                                    side: BorderSide(
                                      color:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? GestClubColors.borderDark
                                          : GestClubColors.borderGrey,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    SizedBox(height: GestClubSizes.sixteen),

                    /// Inputs de player
                    GestClubInput(
                      controller: playerNameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarJogadorInputNome,

                      validator: (value) =>
                          GestClubAppValidators.genericValidator(
                            value,
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarJogadorInputNomeValidator,
                          ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: playerPointsController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarJogadorInputPontos,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: playerRankController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarJogadorInputRank,
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Text('Imagem do jogador: ', style: GestClubTypography.body),
                    SizedBox(height: GestClubSizes.sixteen),
                    BlocBuilder<PlayerImageCubit, String?>(
                      builder: (context, imageUrl) {
                        return Center(
                          child: InkWell(
                            onTap: () async =>
                                await _playerImageCubit.pickLogo(),
                            child: imageUrl == null
                                ? gestClubAppNoImagePreview(
                                    context,
                                    text: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarJogadorNenhumaImagemSelecionada,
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
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: BlocBuilder<ClassificationsBloc, ClassificationsState>(
              bloc: _classificationsBloc,
              builder: (context, state) {
                isLoading = state is LoadingCreatePlayerState;

                return BlocBuilder<SportCubit, SportEntity?>(
                  builder: (context, selectedSport) {
                    return BlocBuilder<ClassCubit, ClassEntity?>(
                      builder: (context, selectedClass) {
                        return GestClubElevatedButton(
                          text: AppLocalizations.of(
                            context,
                          )!.adminCadastrarJogadorButton,
                          isLoading: isLoading,
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              final selectedSport = _sportCubit.state;
                              final selectedClass = _classCubit.state;

                              if (selectedSport == null ||
                                  selectedClass == null) {
                                return;
                              }

                              final finalImageUrl = await _playerImageCubit
                                  .uploadImage(context: context);

                              if (selectedSport.id == null) {
                                // Esporte ainda não existe -> cria primeiro
                                _classificationsBloc.add(
                                  CreateSportEvent(
                                    sport: SportEntity(
                                      name: selectedSport.name,
                                      clubId: widget.user.clubId ?? '',
                                      category: selectedSport.category,
                                    ),
                                  ),
                                );

                                _classificationsBloc.add(
                                  CreatePlayerEvent(
                                    player: PlayerEntity(
                                      name: playerNameController.text.trim(),
                                      points: int.tryParse(
                                        playerPointsController.text.trim(),
                                      ),
                                      rank: int.tryParse(
                                        playerRankController.text.trim(),
                                      ),
                                      clubId: widget.user.clubId ?? '',
                                      classId: selectedClass.id ?? '',
                                      image: finalImageUrl,
                                    ),
                                  ),
                                );
                              } else {
                                // Esporte já existe -> cria player direto
                                _classificationsBloc.add(
                                  CreatePlayerEvent(
                                    player: PlayerEntity(
                                      name: playerNameController.text.trim(),
                                      points: int.tryParse(
                                        playerPointsController.text.trim(),
                                      ),
                                      rank: int.tryParse(
                                        playerRankController.text.trim(),
                                      ),
                                      clubId: widget.user.clubId ?? '',
                                      classId: selectedClass.id ?? '',
                                      image: finalImageUrl,
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget get createClassModal {
    return Form(
      key: _formKeyModal,
      child: Padding(
        padding: EdgeInsets.only(
          left: GestClubSizes.sixteen,
          right: GestClubSizes.sixteen,
          top: GestClubSizes.twentyFour,
          bottom:
              MediaQuery.of(context).viewInsets.bottom + GestClubSizes.sixteen,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.adminCadastrarClasseModalTitle,
              style: GestClubTypography.headingMedium,
            ),
            SizedBox(height: GestClubSizes.sixteen),
            GestClubInput(
              controller: inputModalController,
              label: AppLocalizations.of(
                context,
              )!.adminCadastrarClasseModalInputNome,
              validator: (v) => GestClubAppValidators.genericValidator(
                v,
                AppLocalizations.of(
                  context,
                )!.adminCadastrarClasseModalInputNomeValidator,
              ),
            ),
            SizedBox(height: GestClubSizes.twentyFour),
            BlocBuilder<ClassificationsBloc, ClassificationsState>(
              bloc: _classificationsBloc,
              builder: (context, state) {
                return GestClubElevatedButton(
                  text: AppLocalizations.of(
                    context,
                  )!.adminCadastrarClasseButton,
                  isLoading: isLoadingClasses,
                  onPressed: cadastrarClasse,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void cadastrarClasse() {
    if (_formKeyModal.currentState!.validate()) {
      context.pop();

      _classificationsBloc.add(
        CreateClassEvent(
          classe: ClassEntity(
            name: inputModalController.text.trim(),
            sportId: _sportCubit.state?.id,
            clubId: widget.user.clubId ?? '',
          ),
          sport: SportEntity(
            id: _sportCubit.state?.id,
            name: _sportCubit.state?.name ?? '',
            clubId: _sportCubit.state?.clubId ?? '',
            category: _sportCubit.state?.category ?? '',
          ),
        ),
      );

      inputModalController.clear();
    }
  }
}
