import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EditEventPage extends StatefulWidget {
  final EventsEntity event;
  final ClubEntity club;

  const EditEventPage({super.key, required this.event, required this.club});

  @override
  State<EditEventPage> createState() => _EditEventPageState();
}

class _EditEventPageState extends State<EditEventPage> {
  late EventsBloc _eventsBloc;
  late EventImageCubit _eventImageCubit;
  late EventTypeCubit _eventTypeCubit;
  late EventDateCubit _eventDateCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController urlController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _eventsBloc = context.getIt.get<EventsBloc>();
    _eventImageCubit = context.getIt.get<EventImageCubit>();
    _eventTypeCubit = context.getIt.get<EventTypeCubit>();
    _eventDateCubit = context.getIt.get<EventDateCubit>();

    titleController = TextEditingController(text: widget.event.title);
    descriptionController = TextEditingController(
      text: widget.event.description,
    );
    urlController = TextEditingController(text: widget.event.url ?? '');

    _eventTypeCubit.select(widget.event.type);
    _eventDateCubit.setDate(widget.event.date ?? DateTime.now());
    _eventImageCubit.setImageUrl(widget.event.image);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => context.getIt.get<EventImageCubit>()),
        BlocProvider(create: (context) => context.getIt.get<EventTypeCubit>()),
        BlocProvider(create: (context) => context.getIt.get<EventDateCubit>()),
      ],
      child: BlocListener<EventsBloc, EventsState>(
        bloc: _eventsBloc,
        listener: (context, state) {
          if (state is LoadingUpdateEventState) {
            isLoading = true;
          }

          if (state is ErrorUpdateEventState) {
            callbackError(message: state.error!);
          }

          if (state is ErrorDeleteEventState) {
            callbackError(message: state.error!);
          }

          if (state is SuccessUpdateEventState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarEventoUpdateSuccess,
            );
          }

          if (state is SuccessDeleteEventState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarEventoDeleteSuccess,
            );
          }
        },
        child: BlocBuilder<EventImageCubit, String?>(
          bloc: _eventImageCubit,
          builder: (context, imageUrl) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  AppLocalizations.of(context)!.adminEditarEventoAppBarTitle,
                  style: GestClubTypography.body,
                ),
                centerTitle: true,
                actions: [
                  IconButton(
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
                            )!.adminEditarEventoDeleteTitle,
                            style: GestClubTypography.headingMedium,
                          ),
                          content: Text(
                            AppLocalizations.of(
                              context,
                            )!.adminEditarEventoDeleteText,
                            style: GestClubTypography.body,
                          ),
                          actionsPadding: EdgeInsets.all(GestClubSizes.sixteen),
                          actionsOverflowButtonSpacing: GestClubSizes.eight,
                          actions: [
                            GestClubElevatedButton(
                              onPressed: () => Navigator.pop(context, false),
                              text: AppLocalizations.of(
                                context,
                              )!.adminEditarEventoDeleteCancel,
                            ),
                            GestClubElevatedButton.red(
                              onPressed: () => Navigator.pop(context, true),
                              text: AppLocalizations.of(
                                context,
                              )!.adminEditarEventoDeleteConfirm,
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        _eventsBloc.add(
                          DeleteEventEvent(
                            eventId: widget.event.id!,
                            imageUrl: imageUrl ?? '',
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete),
                    tooltip: AppLocalizations.of(
                      context,
                    )!.adminEditarEventoDeleteButtonTooltip,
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
                        SizedBox(height: GestClubSizes.four),
                        GestClubInput(
                          controller: titleController,
                          label: AppLocalizations.of(
                            context,
                          )!.adminCadastrarEventoInputTitulo,
                          validator: (value) =>
                              GestClubAppValidators.genericValidator(
                                value,
                                AppLocalizations.of(
                                  context,
                                )!.adminCadastrarEventoInputTituloValidator,
                              ),
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        GestClubInput(
                          controller: descriptionController,
                          label: AppLocalizations.of(
                            context,
                          )!.adminCadastrarEventoInputDescricao,
                          validator: (value) =>
                              GestClubAppValidators.genericValidator(
                                value,
                                AppLocalizations.of(
                                  context,
                                )!.adminCadastrarEventoInputDescricaoValidator,
                              ),
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        BlocBuilder<EventTypeCubit, EventType?>(
                          bloc: _eventTypeCubit,
                          builder: (context, selectedType) {
                            return DropdownButtonFormField<EventType>(
                              initialValue: selectedType,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(
                                  context,
                                )!.adminCadastrarEventoInputTipo,
                              ),
                              items: EventType.values.map((type) {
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
                                if (type != null) _eventTypeCubit.select(type);
                              },
                            );
                          },
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        GestClubInput(
                          controller: urlController,
                          label: AppLocalizations.of(
                            context,
                          )!.adminCadastrarEventoInputUrl,
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        BlocBuilder<EventDateCubit, DateTime?>(
                          bloc: _eventDateCubit,
                          builder: (context, selectedDate) {
                            return GestClubInput(
                              controller: TextEditingController(
                                text: selectedDate == null
                                    ? ''
                                    : selectedDate.formatDate(),
                              ),
                              label: AppLocalizations.of(
                                context,
                              )!.adminCadastrarEventoInputDataLabel,
                              readOnly: true,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2100),
                                  );
                                  if (pickedDate != null) {
                                    _eventDateCubit.setDate(pickedDate);
                                  }
                                },
                              ),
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
                            )!.adminCadastrarEventoTextImagemSelecionada,
                            style: GestClubTypography.body,
                          ),
                        ),
                        SizedBox(height: GestClubSizes.sixteen),
                        Center(
                          child: GestureDetector(
                            onTap: () async => _eventImageCubit.pickImage(),
                            child: imageUrl == null
                                ? gestClubAppNoImagePreview(
                                    context,
                                    text: AppLocalizations.of(
                                      context,
                                    )!.adminCadastrarEventoTextNenhumaImagemSelecionada,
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
                child: BlocBuilder<EventsBloc, EventsState>(
                  bloc: _eventsBloc,
                  builder: (context, state) {
                    isLoading =
                        state is LoadingUpdateEventState ||
                        state is LoadingDeleteEventState;

                    return GestClubElevatedButton(
                      text: AppLocalizations.of(
                        context,
                      )!.adminEditarEventoButton,
                      isLoading: isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final finalImageUrl = await _eventImageCubit
                              .uploadImage(
                                context: context,
                                eventId: widget.event.id,
                              );

                          _eventsBloc.add(
                            UpdateEventEvent(
                              event: widget.event.copyWith(
                                title: titleController.text.trim(),
                                description: descriptionController.text.trim(),
                                type: _eventTypeCubit.state!,
                                url: urlController.text.trim().isEmpty
                                    ? null
                                    : urlController.text.trim(),
                                date: _eventDateCubit.state,
                                image: finalImageUrl,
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

  void callbackSuccess({required String message}) {
    isLoading = false;

    _eventsBloc.add(GetEvents(clubId: widget.club.id!));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    titleController.clear();
    descriptionController.clear();
    urlController.clear();
    _eventDateCubit.clearDate();
    _eventImageCubit.clear();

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
