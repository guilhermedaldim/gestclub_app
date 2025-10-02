import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:brasil_fields/brasil_fields.dart';

class CreatePaymentPage extends StatefulWidget {
  final UserEntity user;

  const CreatePaymentPage({super.key, required this.user});

  @override
  State<CreatePaymentPage> createState() => _CreatePaymentPageState();
}

class _CreatePaymentPageState extends State<CreatePaymentPage> {
  late PaymentsBloc _paymentsBloc;
  late UsersBloc _usersBloc;
  late PaymentStatusCubit _paymentStatusCubit;
  late PaymentDateCubit _paymentDateCubit;
  late PaymentUserCubit _paymentUserCubit;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    _paymentsBloc = context.getIt.get<PaymentsBloc>();
    _usersBloc = context.getIt.get<UsersBloc>();
    _paymentStatusCubit = context.getIt.get<PaymentStatusCubit>();
    _paymentDateCubit = context.getIt.get<PaymentDateCubit>();
    _paymentUserCubit = context.getIt.get<PaymentUserCubit>();

    _paymentUserCubit.clear();

    _usersBloc.add(GetUsers(clubId: widget.user.clubId ?? ''));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PaymentStatusCubit>.value(value: _paymentStatusCubit),
        BlocProvider<PaymentDateCubit>.value(value: _paymentDateCubit),
        BlocProvider<PaymentUserCubit>.value(value: _paymentUserCubit),
      ],
      child: BlocListener<PaymentsBloc, PaymentsState>(
        bloc: _paymentsBloc,
        listener: (context, state) {
          if (state is LoadingCreatePaymentState) isLoading = true;

          if (state is ErrorCreatePaymentState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: state.error!,
                backgroundColor: GestClubColors.red,
              );
            });
          }

          if (state is SuccessCreatePaymentState) {
            isLoading = false;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showGestClubSnackBar(
                context: context,
                message: AppLocalizations.of(
                  context,
                )!.adminCadastrarPagamentoSuccess,
                backgroundColor: GestClubColors.green,
              );
            });

            amountController.clear();
            descriptionController.clear();
            _paymentStatusCubit.select(PaymentStatus.pending);
            _paymentDateCubit.clear();
            _paymentUserCubit.clear();

            context.pop();
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.adminCadastrarPagamentoAppBarTitle,
              style: GestClubTypography.body,
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  BlocBuilder<UsersBloc, UsersState>(
                    bloc: _usersBloc,
                    builder: (context, state) {
                      return BlocBuilder<PaymentUserCubit, UserEntity?>(
                        bloc: _paymentUserCubit,
                        builder: (context, selectedUser) {
                          final users = state is SuccessUsersState
                              ? state.users
                              : <UserEntity>[];

                          return DropdownButtonFormField<UserEntity>(
                            initialValue: selectedUser,
                            items: users.map((user) {
                              return DropdownMenuItem<UserEntity>(
                                value: user,
                                child: Text(
                                  user?.name ?? user?.email ?? '',
                                  style: GestClubTypography.body.copyWith(
                                    fontWeight: GestClubFontWeights.normal,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (user) {
                              if (user != null) {
                                _paymentUserCubit.select(user);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(
                                context,
                              )!.adminCadastrarPagamentoSelectUsuario,
                              border: const OutlineInputBorder(),
                            ),
                            icon: state is LoadingUsersState
                                ? const SizedBox(
                                    height: GestClubSizes.twentyFour,
                                    width: GestClubSizes.twentyFour,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.0,
                                    ),
                                  )
                                : const Icon(Icons.arrow_drop_down),
                            validator: (value) => value == null
                                ? AppLocalizations.of(
                                    context,
                                  )!.adminCadastrarPagamentoValidatorUsuario
                                : null,
                          );
                        },
                      );
                    },
                  ),
                  SizedBox(height: GestClubSizes.sixteen),
                  GestClubInput(
                    controller: amountController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminCadastrarPagamentoInputValor,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      RealInputFormatter(),
                    ],
                    validator: (value) =>
                        GestClubAppValidators.genericValidator(
                          value,
                          AppLocalizations.of(
                            context,
                          )!.adminCadastrarPagamentoValidatorValor,
                        ),
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  GestClubInput(
                    controller: descriptionController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminCadastrarPagamentoInputDescricao,
                    validator: (value) =>
                        GestClubAppValidators.genericValidator(
                          value,
                          AppLocalizations.of(
                            context,
                          )!.adminCadastrarPagamentoValidatorDescricao,
                        ),
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<PaymentStatusCubit, PaymentStatus>(
                    builder: (context, status) {
                      return DropdownButtonFormField<PaymentStatus>(
                        initialValue: status,
                        items: PaymentStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(
                              status.text,
                              style: GestClubTypography.body.copyWith(
                                fontWeight: GestClubFontWeights.normal,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (status) {
                          if (status != null) {
                            _paymentStatusCubit.select(status);

                            if (status != PaymentStatus.paid) {
                              _paymentDateCubit.clear();
                            }
                          }
                        },
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          )!.adminCadastrarPagamentoSelectStatus,
                          border: const OutlineInputBorder(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<PaymentStatusCubit, PaymentStatus>(
                    builder: (context, status) {
                      if (status == PaymentStatus.paid) {
                        return BlocBuilder<PaymentDateCubit, DateTime?>(
                          builder: (context, date) {
                            return GestClubInput(
                              controller: TextEditingController(
                                text: date == null ? '' : date.formatDate(),
                              ),
                              label: AppLocalizations.of(
                                context,
                              )!.adminCadastrarPagamentoInputDataPagamento,
                              readOnly: true,
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  final pickedDate = await showDatePicker(
                                    context: context,
                                    initialDate: date ?? DateTime.now(),
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2100),
                                  );
                                  if (pickedDate != null) {
                                    _paymentDateCubit.select(pickedDate);
                                  }
                                },
                              ),
                            );
                          },
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(GestClubSizes.sixteen),
            child: BlocBuilder<PaymentsBloc, PaymentsState>(
              bloc: _paymentsBloc,
              builder: (context, state) {
                isLoading = state is LoadingCreatePaymentState;

                return GestClubElevatedButton(
                  text: AppLocalizations.of(
                    context,
                  )!.adminCadastrarPagamentoButton,
                  isLoading: isLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _paymentsBloc.add(
                        CreatePaymentEvent(
                          payment: PaymentEntity(
                            amount: double.parse(amountController.text),
                            description: descriptionController.text,
                            status: _paymentStatusCubit.state,
                            createdAt: DateTime.now(),
                            paidAt: _paymentDateCubit.state,
                            userId: _paymentUserCubit.state?.id ?? '',
                          ),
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
