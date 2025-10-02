import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class PaymentsListPage extends StatefulWidget {
  final UserEntity user;

  const PaymentsListPage({super.key, required this.user});

  @override
  State<PaymentsListPage> createState() => _PaymentsListPageState();
}

class _PaymentsListPageState extends State<PaymentsListPage> {
  late UsersBloc _usersBloc;
  late PaymentsBloc _paymentsBloc;
  late PaymentUserCubit _paymentUserCubit;

  @override
  void initState() {
    _usersBloc = context.getIt.get<UsersBloc>();
    _paymentsBloc = context.getIt.get<PaymentsBloc>();
    _paymentUserCubit = context.getIt.get<PaymentUserCubit>();

    _paymentUserCubit.clear();

    _usersBloc.add(GetUsers(clubId: widget.user.clubId ?? ''));

    super.initState();
  }

  void _loadPayments(UserEntity user) {
    _paymentsBloc.add(GetPaymentsEvent(userId: user.id));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PaymentUserCubit>.value(value: _paymentUserCubit),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.adminListarPagamentosAppBarTitle,
            style: GestClubTypography.body,
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(GestClubSizes.sixteen),
              child: BlocBuilder<UsersBloc, UsersState>(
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
                            _loadPayments(user);
                          }
                        },
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          )!.adminListarPagamentosSelectUsuario,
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
                      );
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: BlocBuilder<PaymentsBloc, PaymentsState>(
                bloc: _paymentsBloc,
                builder: (context, state) {
                  if (_paymentUserCubit.state == null) {
                    return Center(
                      child: Text(
                        AppLocalizations.of(
                          context,
                        )!.adminListarPagamentosSelectUsuarioHint,
                        style: GestClubTypography.body,
                      ),
                    );
                  }

                  if (state is LoadingPaymentsState) {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          GestClubListTileShimmer(
                            showLeading: true,
                            showSubtitle: true,
                          ),
                          Divider(),
                          GestClubListTileShimmer(
                            showLeading: true,
                            showSubtitle: true,
                          ),
                          Divider(),
                          GestClubListTileShimmer(
                            showLeading: true,
                            showSubtitle: true,
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is ErrorPaymentsState) {
                    return Center(
                      child: Text(
                        state.error ??
                            AppLocalizations.of(
                              context,
                            )!.adminListarPagamentosError,
                        style: GestClubTypography.body,
                      ),
                    );
                  }

                  if (state is SuccessPaymentsState) {
                    if (state.payments.isEmpty) {
                      return Center(
                        child: Text(
                          AppLocalizations.of(
                            context,
                          )!.adminListarPagamentosEmpty,
                          style: GestClubTypography.body,
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: state.payments.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        final payment = state.payments[index];
                        return GestClubListTile(
                          leading: getIcon(payment.status),
                          title: Text(
                            payment.description,
                            style: GestClubTypography.body,
                          ),
                          subtitle: Text(
                            "R\$ ${payment.amount.toStringAsFixed(2)} - ${payment.status.text}",
                            style: GestClubTypography.paragraph,
                          ),
                          onTap: () {
                            context.pushNamed(
                              GestClubConstants.pathAdminEditPayment,
                              extra: payment,
                            );
                          },
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget getIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return const Icon(Icons.check_circle, color: GestClubColors.green);
      case PaymentStatus.pending:
        return const Icon(Icons.hourglass_bottom, color: GestClubColors.orange);
      case PaymentStatus.expired:
        return const Icon(Icons.cancel, color: GestClubColors.red);
    }
  }
}
