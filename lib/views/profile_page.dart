import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../models/tourist_spot.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/filtered_photo.dart';
import '../widgets/place_widgets.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.user,
    required this.saved,
    required this.mapped,
    required this.spots,
    required this.open,
  });
  final User user;
  final int saved;
  final int mapped;
  final List<TouristSpot> spots;
  final OpenSpot open;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

enum _PhotoAction { gallery, camera, remove }

class _ProfilePageState extends State<ProfilePage> {
  final _controller = ProfileController();
  late final _profile = _controller.watch(widget.user.uid);
  bool _busy = false;

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _changePhoto(UserProfile profile) async {
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(context, _PhotoAction.gallery),
            ),
            ListTile(
              leading: const AppIcon(AppIcons.camera),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.pop(context, _PhotoAction.camera),
            ),
            if (profile.photo != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remover foto'),
                onTap: () => Navigator.pop(context, _PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final photo = switch (action) {
        _PhotoAction.gallery => await _controller.pickPhoto(
          ImageSource.gallery,
        ),
        _PhotoAction.camera => await _controller.pickPhoto(ImageSource.camera),
        _PhotoAction.remove => null,
      };
      if (photo == null && action != _PhotoAction.remove) return;
      await _controller.updatePhoto(widget.user.uid, photo);
      _message(photo == null ? 'Foto removida.' : 'Foto atualizada.');
    } on PhotoTooLargeException {
      _message('A imagem é muito grande. Escolha outra.');
    } catch (_) {
      _message('Não foi possível atualizar a foto.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(UserProfile profile) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditProfilePage(
          user: widget.user,
          profile: profile,
          spots: widget.spots,
        ),
      ),
    );
    if (saved == true) _message('Perfil atualizado.');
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
  Widget build(BuildContext context) => StreamBuilder<UserProfile>(
    stream: _profile,
    builder: (context, snapshot) =>
        _content(context, snapshot.data ?? const UserProfile()),
  );

  Widget _content(BuildContext context, UserProfile profile) {
    final name = profile.name.isNotEmpty
        ? profile.name
        : widget.user.displayName?.trim() ?? '';
    final favorite = widget.spots
        .where((spot) => spot.id == profile.favoriteSpotId)
        .firstOrNull;
    final sectionTitle = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800);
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
                offset: const Offset(0, -48),
                child: Column(
                  children: [
                    _EditableAvatar(
                      profile: profile,
                      user: widget.user,
                      name: name,
                      busy: _busy,
                      onChange: () => _changePhoto(profile),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 10, 28, 0),
                      child: profile.bio.isEmpty
                          ? TextButton.icon(
                              onPressed: _busy ? null : () => _edit(profile),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Adicionar uma descrição'),
                            )
                          : Text(profile.bio, textAlign: TextAlign.center),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            margin: EdgeInsets.zero,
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
                          const SizedBox(height: 20),
                          Text('Lugar favorito', style: sectionTitle),
                          const SizedBox(height: 8),
                          Card(
                            margin: EdgeInsets.zero,
                            clipBehavior: Clip.antiAlias,
                            child: favorite == null
                                ? ListTile(
                                    leading: const AppIcon(
                                      AppIcons.favorito,
                                      color: AppTheme.purple,
                                    ),
                                    title: const Text(
                                      'Escolha seu lugar favorito',
                                    ),
                                    subtitle: const Text(
                                      'Mostre qual lugar de Teresina você mais gosta.',
                                    ),
                                    trailing: const AppIcon(AppIcons.chevron),
                                    onTap: _busy ? null : () => _edit(profile),
                                  )
                                : _FavoritePlace(
                                    spot: favorite,
                                    open: widget.open,
                                  ),
                          ),
                          const SizedBox(height: 20),
                          Text('Conta', style: sectionTitle),
                          const SizedBox(height: 8),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const AppIcon(AppIcons.editar),
                                  title: const Text('Editar perfil'),
                                  subtitle: const Text(
                                    'Nome, descrição e lugar favorito',
                                  ),
                                  trailing: const AppIcon(AppIcons.chevron),
                                  onTap: _busy ? null : () => _edit(profile),
                                ),
                                ListTile(
                                  leading: const AppIcon(AppIcons.camera),
                                  title: const Text('Trocar foto de perfil'),
                                  trailing: const AppIcon(AppIcons.chevron),
                                  onTap: _busy
                                      ? null
                                      : () => _changePhoto(profile),
                                ),
                                ListTile(
                                  leading: const AppIcon(AppIcons.notificacao),
                                  title: const Text('Notificações'),
                                  subtitle: const Text('Em breve'),
                                  onTap: () => _message('Em breve'),
                                ),
                                ListTile(
                                  leading: const AppIcon(AppIcons.info),
                                  title: const Text('Sobre'),
                                  trailing: const AppIcon(AppIcons.chevron),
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
                                  leading: const AppIcon(AppIcons.sair),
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

class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({
    required this.profile,
    required this.user,
    required this.name,
    required this.busy,
    required this.onChange,
  });
  final UserProfile profile;
  final User user;
  final String name;
  final bool busy;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final url = profile.photoUrl ?? user.photoURL;
    final ImageProvider? image = profile.photo != null
        ? MemoryImage(profile.photo!)
        : url == null || url.isEmpty
        ? null
        : NetworkImage(url);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white,
          child: CircleAvatar(
            radius: 46,
            backgroundColor: AppTheme.darkPurple,
            foregroundColor: Colors.white,
            foregroundImage: image,
            onForegroundImageError: image == null ? null : (_, _) {},
            child: busy
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    name.isEmpty ? 'V' : name.characters.first.toUpperCase(),
                    style: const TextStyle(fontSize: 34),
                  ),
          ),
        ),
        Positioned(
          right: -4,
          bottom: -4,
          child: IconButton.filled(
            tooltip: 'Trocar foto',
            onPressed: busy ? null : onChange,
            icon: const AppIcon(AppIcons.camera, size: 20),
          ),
        ),
      ],
    );
  }
}

class _FavoritePlace extends StatelessWidget {
  const _FavoritePlace({required this.spot, required this.open});
  final TouristSpot spot;
  final OpenSpot open;

  @override
  Widget build(BuildContext context) {
    final tag = 'perfil-${spot.id}';
    return InkWell(
      onTap: () => open(spot, tag),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Hero(tag: tag, child: FilteredPhoto.spot(spot)),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryLabel(spot.category),
                  const SizedBox(height: 4),
                  Text(
                    spot.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  SpotInfoLine(icon: AppIcons.local, text: spot.address),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: AppIcon(AppIcons.chevron),
          ),
        ],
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
