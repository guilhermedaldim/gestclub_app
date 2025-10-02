import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EditSpacePage extends StatefulWidget {
  final UserEntity user;
  final SpaceEntity space;
  final String clubId;

  const EditSpacePage({
    super.key,
    required this.user,
    required this.space,
    required this.clubId,
  });

  @override
  State<EditSpacePage> createState() => _EditSpacePageState();
}

class _EditSpacePageState extends State<EditSpacePage> {
  late SpacesBloc _spacesBloc;
  late SpaceImageCubit _spaceImageCubit;
  late SpaceTypeCubit _spaceTypeCubit;
  late SpaceAllowedCategoryTypeCubit _spaceAllowedCategoryTypeCubit;
  late SpacePeriodCubit _spacePeriodCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController scheduleStartController;
  late TextEditingController scheduleEndController;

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

    nameController = TextEditingController(text: widget.space.name);
    descriptionController = TextEditingController(
      text: widget.space.description ?? '',
    );
    scheduleStartController = TextEditingController(
      text: widget.space.scheduleStart ?? '',
    );
    scheduleEndController = TextEditingController(
      text: widget.space.scheduleEnd ?? '',
    );

    _spaceImageCubit.setImageUrl(widget.space.image);
    _spaceTypeCubit.select(widget.space.type);
    _spaceAllowedCategoryTypeCubit.setCategories(
      widget.space.allowedCategories?.map((e) {
            // Converte string para CategoryType
            return CategoryType.values.firstWhere(
              (c) => c.toString() == e,
              orElse: () => CategoryType.partner,
            );
          }).toList() ??
          [],
    );

    if (widget.space.periods != null) {
      _spacePeriodCubit.setPeriods(
        widget.space.periods!.map((p) {
          if (p["start"] == "06:00") return SpacePeriod.morning;
          if (p["start"] == "12:00") return SpacePeriod.afternoon;
          if (p["start"] == "18:00") return SpacePeriod.night;
          return SpacePeriod.morning;
        }).toList(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => context.getIt.get<SpaceImageCubit>()),
        BlocProvider(create: (_) => context.getIt.get<SpaceTypeCubit>()),
        BlocProvider(
          create: (_) => context.getIt.get<SpaceAllowedCategoryTypeCubit>(),
        ),
        BlocProvider(create: (_) => context.getIt.get<SpacePeriodCubit>()),
      ],
      child: BlocListener<SpacesBloc, SpacesState>(
        bloc: _spacesBloc,
        listener: (context, state) {
          if (state is LoadingUpdateSpaceState) isLoading = true;

          if (state is ErrorUpdateSpaceState ||
              state is ErrorDeleteSpaceState) {
            callbackError(message: (state as dynamic).error!);
          }

          if (state is SuccessUpdateSpaceState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarEspacoUpdateSuccess,
            );
          }

          if (state is SuccessDeleteSpaceState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarEspacoDeleteSuccess,
            );
          }
        },
        child: BlocBuilder<SpaceImageCubit, String?>(
          bloc: _spaceImageCubit,
          builder: (context, imageUrl) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  AppLocalizations.of(context)!.adminEditarEspacoAppBarTitle,
                  style: GestClubTypography.body,
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: AppLocalizations.of(
                      context,
                    )!.adminEditarEspacoDeleteButtonTooltip,
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          title: Text(
                            AppLocalizations.of(
                              context,
                            )!.adminEditarEspacoDeleteTitle,
                            style: GestClubTypography.headingMedium,
                          ),
                          content: Text(
                            AppLocalizations.of(
                              context,
                            )!.adminEditarEspacoDeleteText,
                            style: GestClubTypography.body,
                          ),
                          actionsPadding: EdgeInsets.all(GestClubSizes.sixteen),
                          actionsOverflowButtonSpacing: GestClubSizes.eight,
                          actions: [
                            GestClubElevatedButton(
                              onPressed: () => Navigator.pop(context, false),
                              text: AppLocalizations.of(
                                context,
                              )!.adminEditarEspacoDeleteCancel,
                            ),
                            GestClubElevatedButton.red(
                              onPressed: () => Navigator.pop(context, true),
                              text: AppLocalizations.of(
                                context,
                              )!.adminEditarEspacoDeleteConfirm,
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        _spacesBloc.add(
                          SpacesEvent.deleteSpace(
                            spaceId: widget.space.id!,
                            imageUrl: imageUrl ?? '',
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              body: Padding(
                padding: const EdgeInsets.all(GestClubSizes.sixteen),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        _buildTypeAndSchedule(),
                        SizedBox(height: GestClubSizes.sixteen),
                        _buildCategories(),
                        SizedBox(height: GestClubSizes.sixteen),
                        _buildImagePicker(imageUrl),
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
                    isLoading =
                        state is LoadingUpdateSpaceState ||
                        state is LoadingDeleteSpaceState;

                    return GestClubElevatedButton(
                      text: AppLocalizations.of(
                        context,
                      )!.adminEditarEspacoButton,
                      isLoading: isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final finalImageUrl = await _spaceImageCubit
                              .uploadImage(
                                context: context,
                                spaceId: widget.space.id,
                              );

                          _spacesBloc.add(
                            SpacesEvent.updateSpace(
                              space: widget.space.copyWith(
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

  Widget _buildTypeAndSchedule() {
    return BlocBuilder<SpaceTypeCubit, SpaceType?>(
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
                      fontWeight: GestClubFontWeights.normal,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (type) {
                if (type != null) _spaceTypeCubit.select(type);
              },
            ),
            if (selectedType == SpaceType.court ||
                selectedType == SpaceType.field) ...[
              SizedBox(height: GestClubSizes.sixteen),
              Padding(
                padding: const EdgeInsets.only(left: GestClubSizes.four),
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
                      // ignore: use_build_context_synchronously
                      scheduleStartController.text = picked.format(context);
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
                      // ignore: use_build_context_synchronously
                      scheduleEndController.text = picked.format(context);
                    }
                  },
                ),
              ),
            ] else ...[
              SizedBox(height: GestClubSizes.sixteen),
              Padding(
                padding: const EdgeInsets.only(left: GestClubSizes.four),
                child: Text(
                  AppLocalizations.of(
                    context,
                  )!.adminCadastrarEspacoLabelPeriodos,
                  style: GestClubTypography.body,
                ),
              ),
              SizedBox(height: GestClubSizes.eight),
              BlocBuilder<SpacePeriodCubit, List<SpacePeriod>>(
                bloc: _spacePeriodCubit,
                builder: (context, selectedPeriods) {
                  return Wrap(
                    spacing: GestClubSizes.sixteen,
                    children: SpacePeriod.values.map((period) {
                      final selected = selectedPeriods.contains(period);
                      return ChoiceChip(
                        label: Text(period.text),
                        selected: selected,
                        onSelected: (_) {
                          _spacePeriodCubit.togglePeriod(period);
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
    );
  }

  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: GestClubSizes.eight),
        Padding(
          padding: const EdgeInsets.only(left: GestClubSizes.four),
          child: Text(
            AppLocalizations.of(context)!.adminCadastrarEspacoLabelCategorias,
            style: GestClubTypography.body,
          ),
        ),
        SizedBox(height: GestClubSizes.eight),
        BlocBuilder<SpaceAllowedCategoryTypeCubit, List<CategoryType>>(
          bloc: _spaceAllowedCategoryTypeCubit,
          builder: (context, selectedCategories) {
            return Wrap(
              spacing: GestClubSizes.sixteen,
              runSpacing: GestClubSizes.eight,
              children: CategoryType.values.map((category) {
                final selected = selectedCategories.contains(category);
                return ChoiceChip(
                  label: Text(category.text),
                  selected: selected,
                  onSelected: (_) {
                    _spaceAllowedCategoryTypeCubit.toggleCategory(category);
                  },
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImagePicker(String? imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: GestClubSizes.eight),
        Padding(
          padding: const EdgeInsets.only(left: GestClubSizes.four),
          child: Text(
            AppLocalizations.of(context)!.adminCadastrarEspacoLabelImagem,
            style: GestClubTypography.body,
          ),
        ),
        SizedBox(height: GestClubSizes.sixteen),
        Center(
          child: InkWell(
            onTap: () async => await _spaceImageCubit.pickImage(),
            child: imageUrl == null
                ? gestClubAppNoImagePreview(
                    context,
                    text: AppLocalizations.of(
                      context,
                    )!.adminCadastrarEspacoTextNenhumaImagemSelecionada,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(GestClubSizes.sixteen),
                    child: gestClubAppImagePreview(imageUrl),
                  ),
          ),
        ),
      ],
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

  void callbackSuccess({required String message}) {
    isLoading = false;
    _spacesBloc.add(GetSpaces(user: widget.user));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    context.pop();
  }

  void callbackError({required String message}) {
    isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.red,
      );
    });
  }
}
