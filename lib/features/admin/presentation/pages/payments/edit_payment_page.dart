import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_validators.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:brasil_fields/brasil_fields.dart';

class EditPaymentPage extends StatefulWidget {
  final PaymentEntity payment;

  const EditPaymentPage({super.key, required this.payment});

  @override
  State<EditPaymentPage> createState() => _EditPaymentPageState();
}

class _EditPaymentPageState extends State<EditPaymentPage> {
  late PaymentsBloc _paymentsBloc;
  late PaymentStatusCubit _paymentStatusCubit;
  late PaymentDateCubit _paymentDateCubit;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController amountController;
  late TextEditingController descriptionController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _paymentsBloc = context.getIt.get<PaymentsBloc>();
    _paymentStatusCubit = context.getIt.get<PaymentStatusCubit>();
    _paymentDateCubit = context.getIt.get<PaymentDateCubit>();

    amountController = TextEditingController(
      text: widget.payment.amount.toStringAsFixed(2),
    );
    descriptionController = TextEditingController(
      text: widget.payment.description,
    );

    _paymentStatusCubit.select(widget.payment.status);
    _paymentDateCubit.select(widget.payment.paidAt ?? DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PaymentStatusCubit>.value(value: _paymentStatusCubit),
        BlocProvider<PaymentDateCubit>.value(value: _paymentDateCubit),
      ],
      child: BlocListener<PaymentsBloc, PaymentsState>(
        bloc: _paymentsBloc,
        listener: (context, state) {
          if (state is LoadingUpdatePaymentState ||
              state is LoadingDeletePaymentState) {
            isLoading = true;
          }

          if (state is ErrorUpdatePaymentState) {
            callbackError(message: state.error!);
          }

          if (state is ErrorDeletePaymentState) {
            callbackError(message: state.error!);
          }

          if (state is SuccessUpdatePaymentState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarPagamentoUpdateSuccess,
            );
          }

          if (state is SuccessDeletePaymentState) {
            callbackSuccess(
              message: AppLocalizations.of(
                context,
              )!.adminEditarPagamentoDeleteSuccess,
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)!.adminEditarPagamentoAppBarTitle,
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
                        )!.adminEditarPagamentoDeleteTitle,
                        style: GestClubTypography.headingMedium,
                      ),
                      content: Text(
                        AppLocalizations.of(
                          context,
                        )!.adminEditarPagamentoDeleteText,
                        style: GestClubTypography.body,
                      ),
                      actionsPadding: const EdgeInsets.all(
                        GestClubSizes.sixteen,
                      ),
                      actionsOverflowButtonSpacing: GestClubSizes.eight,
                      actions: [
                        GestClubElevatedButton(
                          onPressed: () => Navigator.pop(context, false),
                          text: AppLocalizations.of(
                            context,
                          )!.adminEditarPagamentoDeleteCancel,
                        ),
                        GestClubElevatedButton.red(
                          onPressed: () => Navigator.pop(context, true),
                          text: AppLocalizations.of(
                            context,
                          )!.adminEditarPagamentoDeleteConfirm,
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    _paymentsBloc.add(
                      DeletePaymentEvent(id: widget.payment.id!),
                    );
                  }
                },
                icon: const Icon(Icons.delete),
                tooltip: AppLocalizations.of(
                  context,
                )!.adminEditarPagamentoDeleteTitle,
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
                    controller: amountController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminEditarPagamentoInputValor,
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
                          )!.adminEditarPagamentoInputValorValidator,
                        ),
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  GestClubInput(
                    controller: descriptionController,
                    label: AppLocalizations.of(
                      context,
                    )!.adminEditarPagamentoInputDescricao,
                    validator: (value) =>
                        GestClubAppValidators.genericValidator(
                          value,
                          AppLocalizations.of(
                            context,
                          )!.adminEditarPagamentoInputDescricaoValidator,
                        ),
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<PaymentStatusCubit, PaymentStatus>(
                    bloc: _paymentStatusCubit,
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
                          )!.adminEditarPagamentoSelectStatus,
                          border: const OutlineInputBorder(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: GestClubSizes.sixteen),
                  BlocBuilder<PaymentStatusCubit, PaymentStatus>(
                    bloc: _paymentStatusCubit,
                    builder: (context, status) {
                      if (status == PaymentStatus.paid) {
                        return BlocBuilder<PaymentDateCubit, DateTime?>(
                          bloc: _paymentDateCubit,
                          builder: (context, date) {
                            return GestClubInput(
                              controller: TextEditingController(
                                text: date == null ? '' : date.formatDate(),
                              ),
                              label: AppLocalizations.of(
                                context,
                              )!.adminEditarPagamentoInputDataPagamento,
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
                isLoading =
                    state is LoadingUpdatePaymentState ||
                    state is LoadingDeletePaymentState;

                return GestClubElevatedButton(
                  text: AppLocalizations.of(
                    context,
                  )!.adminEditarPagamentoButton,
                  isLoading: isLoading,
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _paymentsBloc.add(
                        UpdatePaymentEvent(
                          payment: widget.payment.copyWith(
                            amount:
                                double.tryParse(amountController.text) ??
                                widget.payment.amount,
                            description: descriptionController.text,
                            status: _paymentStatusCubit.state,
                            paidAt: _paymentDateCubit.state,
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

  void callbackSuccess({required String message}) {
    isLoading = false;

    _paymentsBloc.add(GetPaymentsEvent(userId: widget.payment.userId));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showGestClubSnackBar(
        context: context,
        message: message,
        backgroundColor: GestClubColors.green,
      );
    });

    amountController.clear();
    descriptionController.clear();
    _paymentDateCubit.clear();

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
