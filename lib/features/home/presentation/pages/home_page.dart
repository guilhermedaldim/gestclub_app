import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gestclub_app/core/extension/gestclub_app_extension.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AuthBloc _authBloc;

  @override
  void initState() {
    _authBloc = context.getIt.get<AuthBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is SuccessState ? state.user : null;

        return Scaffold(
          appBar: AppBar(
            title: Text('GestClub'),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  //TODO ajustar logout
                  _authBloc.add(const AuthEvent.signOut());

                  if (state is LogoutSuccessState) {
                    context.router.go(GestClubConstants.pathLogin);
                  }
                },
              ),
            ],
          ),
          drawer: Drawer(
            child: Column(
              children: [
                if (user != null)
                  UserAccountsDrawerHeader(
                    accountName: Text(user.name!),
                    accountEmail: Text(user.email),
                    currentAccountPicture: CircleAvatar(
                      child: Text(user.name![0].toUpperCase()),
                    ),
                    otherAccountsPictures: [
                      Text(
                        user.category ?? '',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ListTile(
                  leading: const Icon(Icons.event),
                  title: const Text('Eventos'),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.payment),
                  title: const Text('Pagamentos'),
                  onTap: () {},
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(GestClubSizes.twentyFour),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GestClubSizes.sixteen,
              children: [
                if (user != null) ...[
                  Text(
                    'Olá, ${user.name}!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
                /* const GestClubCard(
                  title: 'Próximo evento',
                  subtitle: 'Festa Junina - 24 de Junho',
                  icon: Icons.event,
                ),
                const GestClubCard(
                  title: 'Última notícia',
                  subtitle: 'Nova academia será inaugurada em breve!',
                  icon: Icons.newspaper,
                ), */
              ],
            ),
          ),
        );
      },
    );
  }
}
