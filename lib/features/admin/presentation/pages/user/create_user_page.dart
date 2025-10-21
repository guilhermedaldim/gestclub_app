import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class CreateUserPage extends StatefulWidget {
  final UserEntity user;

  const CreateUserPage({super.key, required this.user});

  @override
  State<CreateUserPage> createState() => _CreateUserPageState();
}

class _CreateUserPageState extends State<CreateUserPage> {
  late UsersBloc _usersBloc;
  late UserCategoryCubit _categoryCubit;
  late UserImageCubit _imageCubit;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  @override
  initState() {
    _usersBloc = context.getIt.get<UsersBloc>();
    _categoryCubit = context.getIt.get<UserCategoryCubit>();
    _imageCubit = context.getIt.get<UserImageCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => _imageCubit,
      child: BlocListener<UsersBloc, UsersState>(
        bloc: _usersBloc,
        listener: (context, state) {
          if (state is LoadingCreateState) {
            isLoading = true;
          }

          if (state is ErrorCreateState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessCreateState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminCadastrarUsuarioSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            emailController.clear();
            passwordController.clear();
            nameController.clear();
            _categoryCubit.select(CategoryType.values.first);

            context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.adminCadastrarUsuarioAppBarTitle,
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
                  children: [
                    SizedBox(height: GestClubSizes.four),
                    GestClubInput(
                      controller: nameController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarUsuarioInputNome,
                      validator: GestClubAppValidators.nameValidator,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: emailController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarUsuarioInputEmail,
                      validator: GestClubAppValidators.emailValidator,
                    ),
                    SizedBox(height: GestClubSizes.sixteen),
                    GestClubInput(
                      controller: passwordController,
                      label: AppLocalizations.of(
                        context,
                      )!.adminCadastrarUsuarioInputSenha,
                      obscure: true,
                      validator: GestClubAppValidators.passwordValidator,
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
                            )!.adminCadastrarUsuarioSelectCategoria,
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
                                    )!.adminCadastrarUsuarioTextNenhumaImagemSelecionada,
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
            child: BlocBuilder<UsersBloc, UsersState>(
              bloc: _usersBloc,
              builder: (context, state) {
                isLoading = state is LoadingCreateState;

                return GestClubElevatedButton(
                  text: AppLocalizations.of(
                    context,
                  )!.adminCadastrarUsuarioButton,
                  isLoading: isLoading,
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final finalImageUrl = await _imageCubit.uploadImage(
                        context: context,
                      );

                      _usersBloc.add(
                        CreateUser(
                          email: emailController.text,
                          password: passwordController.text,
                          name: nameController.text,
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
