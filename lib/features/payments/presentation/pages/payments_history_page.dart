import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class PaymentsHistoryPage extends StatefulWidget {
  final UserEntity user;
  final ClubEntity? club;

  const PaymentsHistoryPage({
    super.key,
    required this.user,
    required this.club,
  });

  @override
  State<PaymentsHistoryPage> createState() => _PaymentsHistoryPageState();
}

class _PaymentsHistoryPageState extends State<PaymentsHistoryPage> {
  late final PaymentsBloc _paymentsBloc;

  @override
  void initState() {
    _paymentsBloc = context.getIt.get<PaymentsBloc>()
      ..add(PaymentsEvent.getPayments(userId: widget.user.id));

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => context.getIt.get<PaymentsBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context)!.paymentsHistoricAppBarTitle,
            style: GestClubTypography.body,
          ),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => context.go(GestClubConstants.pathHome),
          ),
        ),
        body: BlocBuilder<PaymentsBloc, PaymentsState>(
          bloc: _paymentsBloc,
          builder: (context, state) {
            if (state is LoadingPaymentsState) {
              return Padding(
                padding: const EdgeInsets.all(GestClubSizes.sixteen),
                child: SingleChildScrollView(
                  child: Column(
                    spacing: GestClubSizes.eight,
                    children: const [
                      GestClubPaymentCardShimmer(),
                      GestClubPaymentCardShimmer(),
                      GestClubPaymentCardShimmer(),
                    ],
                  ),
                ),
              );
            }

            if (state is ErrorPaymentsState) {
              return Center(
                child: Text(state.error!, style: GestClubTypography.body),
              );
            }

            if (state is SuccessPaymentsState) {
              return ListView.separated(
                padding: const EdgeInsets.all(GestClubSizes.sixteen),
                itemCount: state.payments.length,
                separatorBuilder: (_, __) {
                  return const SizedBox(height: GestClubSizes.eight);
                },
                itemBuilder: (context, index) {
                  final PaymentEntity payment = state.payments[index];

                  return GestClubPaymentCard(
                    icon: getIcon(payment.status),
                    amount: payment.amount,
                    description: payment.description,
                    createdAt: payment.createdAt?.formatDate() ?? '',
                    paidAt: payment.paidAt?.formatDate(),
                    status: getStatus(payment.status),
                    onPressed: () async {
                      await context.pushNamed(
                        GestClubConstants.pathPayments,
                        extra: {
                          'payment': state.payments[index],
                          'club': widget.club,
                        },
                      );

                      _paymentsBloc.add(
                        PaymentsEvent.getPayments(userId: widget.user.id),
                      );
                    },
                  );
                },
              );
            }

            return SizedBox.shrink();
          },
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

  String getStatus(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return 'paid';
      case PaymentStatus.pending:
        return 'pending';
      case PaymentStatus.expired:
        return 'expired';
    }
  }
}
