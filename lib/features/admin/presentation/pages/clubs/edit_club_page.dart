import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EditClubPage extends StatefulWidget {
  final ClubEntity? club;

  const EditClubPage({super.key, required this.club});

  @override
  State<EditClubPage> createState() => _EditClubPageState();
}

class _EditClubPageState extends State<EditClubPage> {
  late ClubsBloc _clubsBloc;
  late ClubLogoCubit _clubLogoCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController cityController;
  late TextEditingController pixKeyController;
  late TextEditingController pixNameController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _clubsBloc = context.getIt.get<ClubsBloc>();
    _clubLogoCubit = context.getIt.get<ClubLogoCubit>();

    nameController = TextEditingController(text: widget.club?.name);
    cityController = TextEditingController(text: widget.club?.city);
    pixKeyController = TextEditingController(text: widget.club?.pixKey);
    pixNameController = TextEditingController(text: widget.club?.pixName);
    _clubLogoCubit.setLogoUrl(widget.club?.logoUrl);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClubsBloc, ClubsState>(
      bloc: _clubsBloc,
      listener: (context, state) {
        if (state is LoadingUpdateClubState ||
            state is LoadingDeleteClubState) {
          isLoading = true;
        }

        if (state is ErrorUpdateClubState) {
          isLoading = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: state.error!,
              backgroundColor: GestClubColors.red,
            );
          });
        }

        if (state is ErrorDeleteClubState) {
          isLoading = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: state.error!,
              backgroundColor: GestClubColors.red,
            );
          });
        }

        if (state is SuccessUpdateClubState) {
          isLoading = false;

          // Atualiza o clube na sessão atual
          _clubsBloc.add(ClubsEvent.getClubById(clubId: state.club.id ?? ''));

          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: AppLocalizations.of(
                context,
              )!.adminEditarClubeUpdateSuccess,
              backgroundColor: GestClubColors.green,
            );
          });

          context.pop();
        }

        if (state is SuccessDeleteClubState) {
          isLoading = false;

          final authState = context.getIt.get<AuthBloc>().state;

          if (authState is SuccessAuthState) {
            if (authState.user != null) {
              final user = authState.user;

              // Atualiza bloc de users para refletir clubId = null
              context.getIt.get<UsersBloc>().add(GetUserById(userId: user!.id));

              // Atualiza sessão com clubId = null
              context.getIt.get<AuthBloc>().add(
                UpdateLoggedUser(
                  user: UserEntity(
                    id: user.id,
                    name: user.name,
                    email: user.email,
                    category: user.category,
                    clubId: user.clubId,
                  ),
                ),
              );
            }
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: AppLocalizations.of(
                context,
              )!.adminEditarClubeDeleteSuccess,
              backgroundColor: GestClubColors.green,
            );
          });

          _clubLogoCubit.clearLogo();
          context.pop();
        }
      },
      child: BlocBuilder<ClubLogoCubit, String?>(
        bloc: _clubLogoCubit,
        builder: (context, logoUrl) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)!.adminEditarClubeAppBarTitle,
                style: GestClubTypography.body,
              ),
              centerTitle: true,
              actionsPadding: EdgeInsets.only(right: GestClubSizes.eight),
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
                          )!.adminEditarClubeDeleteTitle,
                          style: GestClubTypography.headingMedium,
                        ),
                        content: Text(
                          AppLocalizations.of(
                            context,
                          )!.adminEditarClubeDeleteText,
                          style: GestClubTypography.body,
                        ),
                        actionsPadding: EdgeInsets.all(GestClubSizes.sixteen),
                        actionsOverflowButtonSpacing: GestClubSizes.eight,
                        actions: [
                          GestClubElevatedButton(
                            onPressed: () => Navigator.pop(context, false),
                            text: AppLocalizations.of(
                              context,
                            )!.adminEditarClubeDeleteCancel,
                          ),
                          GestClubElevatedButton.red(
                            onPressed: () => Navigator.pop(context, true),
                            text: AppLocalizations.of(
                              context,
                            )!.adminEditarClubeDeleteConfirm,
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      _clubsBloc.add(DeleteClubEvent(clubId: widget.club!.id!));
                    }
                  },
                  icon: const Icon(Icons.delete),
                  tooltip: AppLocalizations.of(
                    context,
                  )!.adminEditarClubeDeleteButtonTooltip,
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestClubInput(
                      controller: nameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminEditarClubeInputNome,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: cityController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminEditarClubeInputCidade,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: pixKeyController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminEditarClubeInputPixKey,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: pixNameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminEditarClubeInputPixName,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Padding(
                      padding: const EdgeInsets.only(left: GestClubSizes.eight),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        )!.adminEditarClubeTextLogoSelecionada,
                        style: GestClubTypography.body,
                      ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Center(
                      child: GestureDetector(
                        onTap: () async => _clubLogoCubit.pickLogo(),
                        child: logoUrl == null
                            ? Text(
                                AppLocalizations.of(
                                  context,
                                )!.adminEditarClubeTextNenhumaLogoSelecionada,
                                style: GestClubTypography.body,
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  GestClubSizes.sixteen,
                                ),
                                child: File(logoUrl).existsSync()
                                    ? Image.file(
                                        File(logoUrl),
                                        height: 150,
                                        fit: BoxFit.contain,
                                      )
                                    : Image.network(
                                        logoUrl,
                                        height: 150,
                                        fit: BoxFit.contain,
                                      ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: BlocBuilder<ClubsBloc, ClubsState>(
                bloc: _clubsBloc,
                builder: (context, state) {
                  isLoading =
                      state is LoadingUpdateClubState ||
                      state is LoadingDeleteClubState;

                  return GestClubElevatedButton(
                    text: AppLocalizations.of(context)!.adminEditarClubeButton,
                    isLoading: isLoading,
                    onPressed: () async {
                      final finalLogoUrl = await _clubLogoCubit.uploadLogo(
                        context: context,
                        clubName: nameController.text.trim(),
                      );

                      _clubsBloc.add(
                        UpdateClubEvent(
                          club: widget.club!.copyWith(
                            name: nameController.text,
                            city: cityController.text,
                            pixKey: pixKeyController.text,
                            pixName: pixNameController.text,
                            logoUrl: finalLogoUrl,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
