import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class CreateSpacePage extends StatefulWidget {
  final UserEntity user;

  const CreateSpacePage({super.key, required this.user});

  @override
  State<CreateSpacePage> createState() => _CreateSpacePageState();
}

class _CreateSpacePageState extends State<CreateSpacePage> {
  late SpacesBloc _spacesBloc;
  late SpaceImageCubit _spaceImageCubit;
  late SpaceTypeCubit _spaceTypeCubit;
  late SpaceAllowedCategoryTypeCubit _spaceAllowedCategoryTypeCubit;
  late SpacePeriodCubit _spacePeriodCubit;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController scheduleStartController = TextEditingController();
  final TextEditingController scheduleEndController = TextEditingController();

  List<String> selectedCategories = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _spacesBloc = context.getIt.get<SpacesBloc>();
    _spaceImageCubit = context.getIt.get<SpaceImageCubit>();
    _spaceTypeCubit = context.getIt.get<SpaceTypeCubit>();
    _spaceAllowedCategoryTypeCubit = context.getIt
        .get<SpaceAllowedCategoryTypeCubit>();
    _spacePeriodCubit = context.getIt.get<SpacePeriodCubit>();

    _spaceImageCubit.clear();
    _spaceAllowedCategoryTypeCubit.clear();
    _spacePeriodCubit.clear();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => context.getIt.get<SpaceImageCubit>()),
        BlocProvider(create: (context) => context.getIt.get<SpaceTypeCubit>()),
        BlocProvider(
          create: (context) =>
              context.getIt.get<SpaceAllowedCategoryTypeCubit>(),
        ),
        BlocProvider(
          create: (context) => context.getIt.get<SpacePeriodCubit>(),
        ),
      ],
      child: BlocListener<SpacesBloc, SpacesState>(
        bloc: _spacesBloc,
        listener: (context, state) {
          if (state is LoadingCreateSpaceState) {
            isLoading = true;
          }

          if (state is ErrorCreateSpaceState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessCreateSpaceState) {
            isLoading = false;

            /// Atualiza os espaços no state
            _spacesBloc.add(GetSpaces(user: widget.user));

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminCadastrarEspacoSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            nameController.clear();
            descriptionController.clear();
            scheduleStartController.clear();
            scheduleEndController.clear();
            _spaceImageCubit.clear();
            _spaceAllowedCategoryTypeCubit.clear();

            context.pop();
          }
        },
        child: BlocBuilder<SpaceImageCubit, String?>(
          bloc: _spaceImageCubit,
          builder: (context, imageUrl) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  AppLocalizations.of(context)!.adminCadastrarEspacoAppBarTitle,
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
                        SizedBox(height: GestClubSizes.four),
                        GestClubInput(
                          controller: nameController,
                          label: AppLocalizations.of(
                            context,
                          )!.adminCadastrarEspacoInputNome,
                          validator: (value) =>
                              GestClubAppValidators.genericValidator(
                                value,
                                AppLocalizations.of(
                                  context,
                                )!.adminCadastrarEspacoInputNomeValidator,
                              ),
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        GestClubInput(
                          controller: descriptionController,
                          label: AppLocalizations.of(
                            context,
                          )!.adminCadastrarEspacoInputDescricao,
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        BlocBuilder<SpaceTypeCubit, SpaceType?>(
                          bloc: _spaceTypeCubit,
                          builder: (context, selectedType) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DropdownButtonFormField<SpaceType>(
                                  initialValue: selectedType,
                                  decoration: InputDecoration(
                                    labelText: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEspacoSelectTipo,
                                  ),
                                  items: SpaceType.values.map((type) {
                                    return DropdownMenuItem(
                                      value: type,
                                      child: Text(
                                        type.text,
                                        style: GestClubTypography.body.copyWith(
                                          fontWeight:
                                              GestClubFontWeights.normal,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (type) {
                                    if (type != null) {
                                      _spaceTypeCubit.select(type);
                                    }
                                  },
                                ),
                                SizedBox(height: GestClubSizes.sixteen),
                                if (_spaceTypeCubit.state == SpaceType.court ||
                                    _spaceTypeCubit.state ==
                                        SpaceType.field) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: GestClubSizes.four,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.adminCadastrarEspacoLabelHorario,
                                      style: GestClubTypography.body,
                                    ),
                                  ),
                                  SizedBox(height: GestClubSizes.sixteen),
                                  GestClubInput(
                                    controller: scheduleStartController,
                                    label: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEspacoInputHorarioInicio,
                                    readOnly: true,
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.access_time),
                                      onPressed: () async {
                                        final picked = await showTimePicker(
                                          context: context,
                                          initialTime: TimeOfDay.now(),
                                        );
                                        if (picked != null) {
                                          scheduleStartController.text = picked
                                              // ignore: use_build_context_synchronously
                                              .format(context);
                                        }
                                      },
                                    ),
                                  ),
                                  SizedBox(height: GestClubSizes.sixteen),
                                  GestClubInput(
                                    controller: scheduleEndController,
                                    label: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEspacoInputHorarioFim,
                                    readOnly: true,
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.access_time),
                                      onPressed: () async {
                                        final picked = await showTimePicker(
                                          context: context,
                                          initialTime: TimeOfDay.now(),
                                        );
                                        if (picked != null) {
                                          scheduleEndController.text = picked
                                              // ignore: use_build_context_synchronously
                                              .format(context);
                                        }
                                      },
                                    ),
                                  ),
                                ] else ...[
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: GestClubSizes.four,
                                    ),
                                    child: Text(
                                      AppLocalizations.of(
                                        context,
                                      )!.adminCadastrarEspacoLabelPeriodos,
                                      style: GestClubTypography.body,
                                    ),
                                  ),
                                  SizedBox(height: GestClubSizes.eight),
                                  BlocBuilder<
                                    SpacePeriodCubit,
                                    List<SpacePeriod>
                                  >(
                                    bloc: _spacePeriodCubit,
                                    builder: (context, selectedPeriods) {
                                      return Wrap(
                                        spacing: GestClubSizes.sixteen,
                                        children: SpacePeriod.values.map((
                                          period,
                                        ) {
                                          final selected = selectedPeriods
                                              .contains(period);
                                          return ChoiceChip(
                                            label: Text(period.text),
                                            selected: selected,
                                            onSelected: (_) {
                                              _spacePeriodCubit.togglePeriod(
                                                period,
                                              );
                                            },
                                          );
                                        }).toList(),
                                      );
                                    },
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: GestClubSizes.four,
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarEspacoLabelCategorias,
                            style: GestClubTypography.body,
                          ),
                        ),
                        SizedBox(height: GestClubSizes.eight),
                        BlocBuilder<
                          SpaceAllowedCategoryTypeCubit,
                          List<CategoryType>
                        >(
                          bloc: _spaceAllowedCategoryTypeCubit,
                          builder: (context, selectedCategories) {
                            return Wrap(
                              spacing: GestClubSizes.sixteen,
                              runSpacing: GestClubSizes.eight,
                              children: CategoryType.values.map((category) {
                                final selected = selectedCategories.contains(
                                  category,
                                );
                                return ChoiceChip(
                                  label: Text(
                                    category.text,
                                    style: GestClubTypography.body,
                                  ),
                                  selected: selected,
                                  onSelected: (_) {
                                    _spaceAllowedCategoryTypeCubit
                                        .toggleCategory(category);
                                  },
                                );
                              }).toList(),
                            );
                          },
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        Padding(
                          padding: const EdgeInsets.only(
                            left: GestClubSizes.four,
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarEspacoLabelImagem,
                            style: GestClubTypography.body,
                          ),
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        Center(
                          child: InkWell(
                            onTap: () async =>
                                await _spaceImageCubit.pickImage(),
                            child: imageUrl == null
                                ? gestClubAppNoImagePreview(
                                    context,
                                    text: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEspacoTextNenhumaImagemSelecionada,
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      GestClubSizes.sixteen,
                                    ),
                                    child: gestClubAppImagePreview(imageUrl),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(GestClubSizes.sixteen),
                child: BlocBuilder<SpacesBloc, SpacesState>(
                  bloc: _spacesBloc,
                  builder: (context, state) {
                    isLoading = state is LoadingCreateSpaceState;

                    return GestClubElevatedButton(
                      text: AppLocalizations.of(
                        context,
                      )!.adminCadastrarEspacoButton,
                      isLoading: isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final finalImageUrl = await _spaceImageCubit
                              .uploadImage(context: context);

                          _spacesBloc.add(
                            SpacesEvent.createSpace(
                              space: SpaceEntity(
                                name: nameController.text.trim(),
                                description: descriptionController.text.trim(),
                                type: _spaceTypeCubit.state!,
                                image: finalImageUrl,
                                scheduleStart: buildScheduleStart(
                                  _spaceTypeCubit.state,
                                  scheduleStartController,
                                ),
                                scheduleEnd: buildScheduleEnd(
                                  _spaceTypeCubit.state,
                                  scheduleEndController,
                                ),
                                periods: buildPeriods(
                                  _spaceTypeCubit.state,
                                  _spacePeriodCubit.state,
                                ),
                                allowedCategories:
                                    _spaceAllowedCategoryTypeCubit.state
                                        .map((e) => e.toString())
                                        .toList(),
                              ),
                              clubId: widget.user.clubId ?? '',
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? buildScheduleStart(
    SpaceType? type,
    TextEditingController controller,
  ) {
    return ([SpaceType.field, SpaceType.court].contains(type))
        ? controller.text
        : null;
  }

  String? buildScheduleEnd(SpaceType? type, TextEditingController controller) {
    return ([SpaceType.field, SpaceType.court].contains(type))
        ? controller.text
        : null;
  }

  List<Map<String, String>>? buildPeriods(
    SpaceType? type,
    List<SpacePeriod> periods,
  ) {
    if ([SpaceType.field, SpaceType.court].contains(type)) {
      return null;
    }

    return periods.map((p) {
      switch (p) {
        case SpacePeriod.morning:
          return {"start": "06:00", "end": "12:00"};
        case SpacePeriod.afternoon:
          return {"start": "12:00", "end": "18:00"};
        case SpacePeriod.night:
          return {"start": "18:00", "end": "23:59"};
      }
    }).toList();
  }
}
