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
        title: Text(
          AppLocalizations.of(context)!.adminAppBarTitle,
          style: GestClubTypography.body,
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: GestClubSizes.sixteen),
        children: [
          _buildExpansionTile(
            title: AppLocalizations.of(context)!.adminGerenciarUsuarioTitle,
            leadingIcon: Icons.person,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: AppLocalizations.of(context)!.adminCadastrarUsuarioTitle,
                onTap: () {
                  context.pushNamed(
                    GestClubConstants.pathAdminCreateUser,
                    extra: user,
                  );
                },
              ),
              _buildListTile(
                icon: Icons.edit,
                title: AppLocalizations.of(context)!.adminEditarUsuarioTitle,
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
            title: AppLocalizations.of(context)!.adminGerenciarClubeTitle,
            leadingIcon: Icons.apartment,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: AppLocalizations.of(context)!.adminCadastrarClubeTitle,
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: AppLocalizations.of(context)!.adminEditarClubeTitle,
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: AppLocalizations.of(context)!.adminGerenciarEventoTitle,
            leadingIcon: Icons.event,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: AppLocalizations.of(context)!.adminCadastrarEventoTitle,
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: AppLocalizations.of(context)!.adminEditarEventoTitle,
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: AppLocalizations.of(context)!.adminGerenciarEspacoTitle,
            leadingIcon: Icons.place,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: AppLocalizations.of(context)!.adminCadastrarEspacoTitle,
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: AppLocalizations.of(context)!.adminEditarEspacoTitle,
                onTap: () {},
              ),
            ],
          ),
          Divider(),
          _buildExpansionTile(
            title: AppLocalizations.of(context)!.adminGerenciarEsporteTitle,
            leadingIcon: Icons.sports_tennis,
            children: [
              _buildListTile(
                icon: Icons.add,
                title: AppLocalizations.of(context)!.adminCadastrarEsporteTitle,
                onTap: () {},
              ),
              _buildListTile(
                icon: Icons.edit,
                title: AppLocalizations.of(context)!.adminEditarEsporteTitle,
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
