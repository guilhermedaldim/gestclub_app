import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class CreateClubPage extends StatefulWidget {
  final UserEntity user;

  const CreateClubPage({super.key, required this.user});

  @override
  State<CreateClubPage> createState() => _CreateClubPageState();
}

class _CreateClubPageState extends State<CreateClubPage> {
  late ClubsBloc _clubsBloc;
  late ClubLogoCubit _clubLogoCubit;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pixKeyController = TextEditingController();
  final TextEditingController pixNameController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _clubsBloc = context.getIt.get<ClubsBloc>()
      ..add(GetClubByOwnerUserIdEvent(userId: widget.user.id));
    _clubLogoCubit = context.getIt.get<ClubLogoCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClubsBloc, ClubsState>(
      bloc: _clubsBloc,
      listener: (context, state) {
        if (state is LoadingCreateClubState) {
          isLoading = true;
        }

        if (state is ErrorCreateClubState) {
          isLoading = false;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: state.error!,
              backgroundColor: GestClubColors.red,
            );
          });
        }

        if (state is SuccessCreateClubState) {
          isLoading = false;
          // Atualiza bloc de clubs
          context.getIt.get<ClubsBloc>().add(
            ClubsEvent.getClubById(clubId: state.club.id ?? ''),
          );

          // Atualiza bloc de users (para garantir que o user venha com clubId atualizado)
          context.getIt.get<UsersBloc>().add(
            GetUserById(userId: widget.user.id),
          );

          // Atualiza sessão (AuthBloc) com o user agora vinculado ao clube
          final updatedUser = widget.user.copyWith(clubId: state.club.id);
          context.getIt.get<AuthBloc>().add(
            UpdateLoggedUser(user: updatedUser),
          );

          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: AppLocalizations.of(context)!.adminCadastrarClubeSuccess,
              backgroundColor: GestClubColors.green,
            );
          });

          nameController.clear();
          cityController.clear();
          pixKeyController.clear();
          pixNameController.clear();

          context.pop();
        }
      },
      child: BlocBuilder<ClubLogoCubit, String?>(
        bloc: _clubLogoCubit,
        builder: (context, logoUrl) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)!.adminCadastrarClubeAppBarTitle,
                style: GestClubTypography.body,
              ),
              centerTitle: true,
            ),
            body: Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    GestClubInput(
                      controller: nameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarClubeInputNome,
                      validator: (value) =>
                          GestClubAppValidators.genericValidator(
                            value,
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarClubeInputNomeValidator,
                          ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: cityController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarClubeInputCidade,
                      validator: (value) =>
                          GestClubAppValidators.genericValidator(
                            value,
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarClubeInputCidadeValidator,
                          ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: pixKeyController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarClubeInputChavePix,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(
                            context,
                          )!.adminCadastrarClubeInputChavePixValidatorEmpty;
                        }

                        if (!PixQrCodeServiceImpl.isValidPixKey(value)) {
                          return AppLocalizations.of(
                            context,
                          )!.adminCadastrarClubeInputChavePixValidatorInvalida;
                        }

                        return null;
                      },
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: pixNameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarClubeInpuNomePix,
                      validator: (value) =>
                          GestClubAppValidators.genericValidator(
                            value,
                            AppLocalizations.of(
                              context,
                            )!.adminCadastrarClubeInputNomePixValidator,
                          ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Padding(
                      padding: const EdgeInsets.only(left: GestClubSizes.eight),
                      child: Text(
                        AppLocalizations.of(
                          context,
                        )!.adminCadastrarClubeTextLogoSelecionada,
                        style: GestClubTypography.body,
                      ),
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    Center(
                      child: logoUrl == null
                          ? Text(
                              AppLocalizations.of(
                                context,
                              )!.adminCadastrarClubeTextNenhumaLogoSelecionada,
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
                  ],
                ),
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async => await _clubLogoCubit.pickLogo(),
              tooltip: AppLocalizations.of(
                context,
              )!.adminCadastrarClubeAdicionarLogoTooltip,
              child: Icon(
                Icons.add,
                color: Theme.of(context).brightness == Brightness.dark
                    ? GestClubColors.textLighter
                    : null,
              ),
            ),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: BlocBuilder<ClubsBloc, ClubsState>(
                bloc: _clubsBloc,
                builder: (context, state) {
                  isLoading = state is LoadingCreateClubState;

                  return GestClubElevatedButton(
                    text: AppLocalizations.of(
                      context,
                    )!.adminCadastrarClubeButton,
                    isLoading: isLoading,
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final finalLogoUrl = await _clubLogoCubit.uploadLogo(
                          context: context,
                          clubName: nameController.text.trim(),
                        );

                        _clubsBloc.add(
                          CreateClubEvent(
                            club: ClubEntity(
                              name: nameController.text.trim(),
                              city: cityController.text.trim(),
                              pixKey: pixKeyController.text.trim(),
                              pixName: pixNameController.text.trim(),
                              ownerUserId: widget.user.id,
                              logoUrl: finalLogoUrl,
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
    );
  }
}
