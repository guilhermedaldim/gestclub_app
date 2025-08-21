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
  late CategoryCubit _categoryCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController emailController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _usersBloc = context.getIt.get<UsersBloc>();
    _categoryCubit = context.getIt.get<CategoryCubit>();

    // Preenche os controllers com os dados do usuário recebido
    nameController = TextEditingController(text: widget.user.name);
    emailController = TextEditingController(text: widget.user.email);
    _categoryCubit.select(
      CategoryType.values.firstWhere(
        (c) => c == widget.user.category,
        orElse: () => CategoryType.values.first,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersBloc, UsersState>(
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
                ),
              ),
            );
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            showGestClubSnackBar(
              context: context,
              message: 'Usuário atualizado com sucesso!',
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
              message: 'Usuário excluído com sucesso!',
              backgroundColor: GestClubColors.green,
            );
          });

          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Editar Usuário', style: GestClubTypography.body),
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
                    title: const Text(
                      'Confirma exclusão?',
                      style: GestClubTypography.headingMedium,
                    ),
                    content: const Text(
                      'Deseja realmente excluir este usuário?',
                      style: GestClubTypography.body,
                    ),
                    actionsPadding: EdgeInsets.all(GestClubSizes.sixteen),
                    actionsOverflowButtonSpacing: GestClubSizes.eight,
                    actions: [
                      GestClubElevatedButton(
                        onPressed: () => Navigator.pop(context, false),
                        text: 'Cancelar',
                      ),
                      GestClubElevatedButton.red(
                        onPressed: () => Navigator.pop(context, true),
                        text: 'Excluir',
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  _usersBloc.add(DeleteUser(userId: widget.user.id));
                }
              },
              icon: Icon(Icons.delete),
              tooltip: 'Exlcuir usuário',
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(GestClubSizes.sixteen),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GestClubInput(
                  controller: nameController,
                  label: 'Nome',
                  validator: GestclubAppValidators.nameValidator,
                ),
                SizedBox(height: GestClubSizes.sixteen),
                GestClubInput(
                  controller: emailController,
                  label: 'Email',
                  validator: GestclubAppValidators.emailValidator,
                ),
                SizedBox(height: GestClubSizes.sixteen),
                BlocBuilder<CategoryCubit, CategoryType?>(
                  builder: (context, selectedCategory) {
                    return DropdownButtonFormField<CategoryType>(
                      value: selectedCategory,
                      items: CategoryType.values.map((category) {
                        return DropdownMenuItem<CategoryType>(
                          value: category,
                          child: Text(
                            category.text,
                            style: GestClubTypography.body,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _categoryCubit.select(value);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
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
                text: 'Salvar Alterações',
                isLoading: isLoading,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _usersBloc.add(
                      UpdateUser(
                        id: widget.user.id,
                        name: nameController.text,
                        email: emailController.text,
                        category: _categoryCubit.state?.toString(),
                        clubId: widget.user.clubId,
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
