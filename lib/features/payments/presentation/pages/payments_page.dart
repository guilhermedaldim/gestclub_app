import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class PaymentsPage extends StatefulWidget {
  final PaymentEntity payment;
  final ClubEntity club;

  const PaymentsPage({super.key, required this.payment, required this.club});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  late final PaymentsBloc _paymentsBloc;

  @override
  void initState() {
    _paymentsBloc = context.getIt.get<PaymentsBloc>()
      ..add(
        PaymentsEvent.getPixCode(
          pixKey: widget.club.pixKey,
          name: widget.club.name,
          city: widget.club.city,
          amount: widget.payment.amount,
          description: widget.payment.description,
        ),
      );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.paymentsAppBarTitle,
          style: GestClubTypography.body,
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(GestClubSizes.sixteen),
        child: BlocBuilder(
          bloc: _paymentsBloc,
          builder: (context, state) {
            if (state is LoadingPixCodeState) {
              return const GestClubPixQrCodeShimmer();
            }

            if (state is ErrorPixCodeState) {
              return Center(
                child: Text(
                  state.error!,
                  style: GestClubTypography.body,
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (state is SuccessPixCodeState) {
              return GestClubPixQrCode(qrCode: state.pixCode);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
