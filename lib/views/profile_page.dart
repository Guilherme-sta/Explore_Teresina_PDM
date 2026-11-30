import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../services/places_service.dart';
import '../theme/app_theme.dart';
import '../widgets/filtered_photo.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.user,
    required this.saved,
    required this.mapped,
  });
  final User user;
  final int saved;
  final int mapped;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _busy = false;

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _edit() async {
    var input = widget.user.displayName ?? '';
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextFormField(
          initialValue: input,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) => input = value,
          decoration: const InputDecoration(labelText: 'Nome'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, input.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (!mounted || name == null || name.isEmpty) return;
    setState(() => _busy = true);
    try {
      await widget.user.updateDisplayName(name);
      await PlacesService().saveProfile(widget.user);
    } catch (_) {
      _message('Não foi possível concluir a atualização do perfil.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _busy = true);
    try {
      await AuthController().signOut();
    } catch (_) {
      _message('Não foi possível sair da conta.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user.displayName?.trim() ?? '';
    final photo = widget.user.photoURL;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 232,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const FilteredPhoto(
                      id: 'ponte-estaiada',
                      protectText: true,
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            'Perfil',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppTheme.darkPurple,
                      foregroundColor: Colors.white,
                      foregroundImage: photo == null || photo.isEmpty
                          ? null
                          : NetworkImage(photo),
                      onForegroundImageError: photo == null || photo.isEmpty
                          ? null
                          : (_, _) {},
                      child: Text(
                        name.isEmpty
                            ? 'V'
                            : name.characters.first.toUpperCase(),
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      name.isEmpty ? 'Viajante' : name,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (widget.user.email != null)
                      Text(
                        widget.user.email!,
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _Counter(widget.saved, 'Salvos'),
                                  _Counter(widget.mapped, 'Pontos no mapa'),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.edit_outlined),
                                  title: const Text('Editar perfil'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: _busy ? null : _edit,
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.notifications_outlined,
                                  ),
                                  title: const Text('Notificações'),
                                  subtitle: const Text('Em breve'),
                                  onTap: () => _message('Em breve'),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.info_outline),
                                  title: const Text('Sobre'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => showAboutDialog(
                                    context: context,
                                    applicationName: 'Explore Teresina',
                                    children: const [
                                      Text(
                                        'Guia de pontos turísticos de Teresina, Piauí.',
                                      ),
                                    ],
                                  ),
                                ),
                                ListTile(
                                  leading: const Icon(Icons.logout),
                                  title: const Text('Sair da conta'),
                                  onTap: _busy ? null : _signOut,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(this.count, this.label);
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        '$count',
        style: const TextStyle(
          fontSize: 23,
          color: AppTheme.darkPurple,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(label),
    ],
  );
}
