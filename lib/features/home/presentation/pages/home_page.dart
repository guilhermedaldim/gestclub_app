import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

        if (state is LogoutSuccessState) {
          context.router.go(GestClubConstants.pathLogin);
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('GestClub', style: GestClubTypography.body),
            centerTitle: true,
          ),
          drawer: Drawer(
            child: Column(
              children: [
                if (user != null) ...[
                  UserAccountsDrawerHeader(
                    accountName: Text(
                      user.name!,
                      style: GestClubTypography.body,
                    ),
                    accountEmail: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: GestClubSizes.eight,
                      children: [
                        Text(user.email, style: GestClubTypography.paragraph),
                        Text(
                          user.category ?? '',
                          style: GestClubTypography.paragraph,
                        ),
                      ],
                    ),
                    currentAccountPicture: GestClubUserAvatar(
                      text: user.name!.initials,
                    ),
                    currentAccountPictureSize: Size.square(
                      GestClubSizes.fortyEight,
                    ),
                  ),
                ],
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: const [
                      GestClubListTile(
                        leading: Icon(Icons.leaderboard),
                        title: Text('Ranking', style: GestClubTypography.body),
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.schedule),
                        title: Text(
                          'Agendamentos',
                          style: GestClubTypography.body,
                        ),
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.event),
                        title: Text('Eventos', style: GestClubTypography.body),
                      ),
                      GestClubListTile(
                        leading: Icon(Icons.payment),
                        title: Text(
                          'Pagamentos',
                          style: GestClubTypography.body,
                        ),
                      ),
                    ],
                  ),
                ),
                GestClubListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Sair'),
                  onTap: () => _authBloc.add(const AuthEvent.signOut()),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(GestClubSizes.twentyFour),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: GestClubSizes.sixteen,
                children: [
                  const GestClubCard(
                    title: 'Cadastre suas notícias, eventos e torneios aqui!',
                    subtitle:
                        'Aqui é onde os próximos eventos do seu clube será exibidos!',
                    icon: Icons.event,
                  ),
                  const GestClubCard(
                    title: 'Próximo evento - Torneio interno de Tênis',
                    subtitle: '24 de Junho de 2025',
                    icon: Icons.event,
                    image: NetworkImage(
                      'https://images.pexels.com/photos/5741292/pexels-photo-5741292.jpeg',
                    ),
                  ),
                  const GestClubCard(
                    title: 'Última notícia',
                    subtitle: 'Nova academia será inaugurada em breve!',
                    image: NetworkImage(
                      'https://images.pexels.com/photos/260352/pexels-photo-260352.jpeg',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
