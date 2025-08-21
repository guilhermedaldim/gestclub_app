import 'package:flutter/material.dart';
import 'package:gestclub_app/lib.dart';
import 'package:gestclub_core/gestclub_core.dart';
import 'package:gestclub_design_system/gestclub_design_system.dart';
import 'package:go_router/go_router.dart';

class AdminPage extends StatelessWidget {
  final UserEntity user;

  const AdminPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Painel Administrativo',
          style: GestClubTypography.body,
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: GestClubSizes.sixteen),
        children: [
          _buildExpansionTile(
            title: 'Gerenciar Usuário',
            leadingIcon: Icons.person,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: 'Cadastrar usuário',
                onTap: () {
                  context.pushNamed(
                    GestClubConstants.pathAdminCreateUser,
                    extra: user,
                  );
                },
              ),
              _buildListTile(
                icon: Icons.edit,
                title: 'Editar usuário',
                onTap: () {
                  context.pushNamed(
                    GestClubConstants.pathAdminListUsers,
                    extra: user,
                  );
                },
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: 'Gerenciar Clube',
            leadingIcon: Icons.apartment,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: 'Cadastrar clube',
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: 'Editar clube',
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: 'Gerenciar Eventos',
            leadingIcon: Icons.event,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: 'Cadastrar evento',
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: 'Editar evento',
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: 'Gerenciar Espaços',
            leadingIcon: Icons.place,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: 'Cadastrar espaço',
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: 'Editar espaço',
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: 'Gerenciar Esportes',
            leadingIcon: Icons.sports_tennis,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: 'Cadastrar esporte',
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: 'Editar esporte',
                onTap: () {},
              ),
            ],
          ),
          //TODO cadastrar esportes, classes e jogadores
        ],
      ),
    );
  }

  Widget _buildExpansionTile({
    required String title,
    required IconData leadingIcon,
    required List<Widget> children,
  }) {
    return ExpansionTile(
      title: Text(title, style: GestClubTypography.body),
      leading: Icon(leadingIcon),
      childrenPadding: const EdgeInsets.symmetric(
        horizontal: GestClubSizes.sixteen,
      ),
      children: children,
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestClubListTile(
      leading: Icon(icon),
      title: Text(title, style: GestClubTypography.body),
      onTap: onTap,
    );
  }
}
