import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class EditUserPage extends StatefulWidget {
  final UserEntity user;

  const EditUserPage({super.key, required this.user});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  late UsersBloc _usersBloc;
  late UserCategoryCubit _categoryCubit;
  late UserImageCubit _imageCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController emailController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _usersBloc = context.getIt.get<UsersBloc>();
    _categoryCubit = context.getIt.get<UserCategoryCubit>();
    _imageCubit = context.getIt.get<UserImageCubit>();

    // Preenche os controllers com os dados do usuário recebido
    nameController = TextEditingController(text: widget.user.name);
    emailController = TextEditingController(text: widget.user.email);
    _categoryCubit.select(
      CategoryType.values.firstWhere(
        (c) => c == widget.user.category,
        orElse: () => CategoryType.values.first,
      ),
    );
    _imageCubit.setImageUrl(widget.user.image);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _imageCubit,
      child: BlocListener<UsersBloc, UsersState>(
        bloc: _usersBloc,
        listener: (context, state) {
          if (state is LoadingUpdateState || state is LoadingDeleteUserState) {
            isLoading = true;
          }

          if (state is ErrorUpdateState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is ErrorDeleteUserState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessUpdateState) {
            isLoading = false;

            if (state.user != null && state.user?.id == widget.user.id) {
              context.getIt.get<AuthBloc>().add(
                UpdateLoggedUser(
                  user: UserEntity(
                    id: state.user!.id,
                    name: state.user!.name,
                    email: state.user!.email,
                    category: state.user!.category,
                    clubId: state.user!.clubId,
                    image: state.user!.image,
                  ),
                ),
              );
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminEditarUsuarioUpdateSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            context.pop();
          }

          if (state is SuccessDeleteUserState) {
            isLoading = false;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminEditarUsuarioDeleteSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.adminEditarUsuarioAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
            actionsPadding: EdgeInsets.only(right: GestClubSizes.eight),
            actions: [
              IconButton(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => GestClubDeleteDialog(
                      title: AppLocalizations.of(
                        context,
                      )!.adminEditarUsuarioDeleteTitle,
                      content: AppLocalizations.of(
                        context,
                      )!.adminEditarUsuarioDeleteText,
                    ),
                  );

                  if (confirm == true) {
                    _usersBloc.add(DeleteUser(userId: widget.user.id));
                  }
                },
                icon: Icon(Icons.delete),
                tooltip: AppLocalizations.of(
                  context,
                )!.adminEditarUsuarioDeleteButtonTooltip,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: GestClubSizes.four),
                  GestClubInput(
                    controller: nameController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminEditarUsuarioInputNome,
                    validator: GestClubAppValidators.nameValidator,
                  ),
                  SizedBox(height: GestClubSizes.sixteen),
                  GestClubInput(
                    controller: emailController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminEditarUsuarioInputEmail,
                    validator: GestClubAppValidators.emailValidator,
                  ),
                  SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<UserCategoryCubit, CategoryType?>(
                    builder: (context, selectedCategory) {
                      return DropdownButtonFormField<CategoryType>(
                        initialValue: selectedCategory,
                        items: CategoryType.values.map((category) {
                          return DropdownMenuItem<CategoryType>(
                            value: category,
                            child: Text(
                              category.text,
                              style: GestClubTypography.body.copyWith(
                                fontWeight: GestClubFontWeights.normal,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            _categoryCubit.select(value);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          )!.adminEditarUsuarioSelectCategoria,
                          labelStyle: GestClubTypography.body,
                          border: OutlineInputBorder(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<UserImageCubit, String?>(
                    bloc: _imageCubit,
                    builder: (context, imageUrl) {
                      return Center(
                        child: InkWell(
                          onTap: () async => await _imageCubit.pickLogo(),
                          child: imageUrl == null
                              ? gestClubAppNoImagePreview(
                                  context,
                                  text: AppLocalizations.of(
                                    context,
                                  )!.adminEditarUsuarioTextNenhumaImagemSelecionada,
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
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: BlocBuilder<UsersBloc, UsersState>(
              bloc: _usersBloc,
              builder: (context, state) {
                isLoading =
                    state is LoadingUpdateState ||
                    state is LoadingDeleteUserState;

                return GestClubElevatedButton(
                  text: AppLocalizations.of(context)!.adminEditarUsuarioButton,
                  isLoading: isLoading,
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final finalImageUrl = await _imageCubit.uploadImage(
                        context: context,
                        userId: widget.user.id,
                      );

                      _usersBloc.add(
                        UpdateUser(
                          id: widget.user.id,
                          name: nameController.text,
                          email: emailController.text,
                          category: _categoryCubit.state?.toString(),
                          clubId: widget.user.clubId,
                          image: finalImageUrl,
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
