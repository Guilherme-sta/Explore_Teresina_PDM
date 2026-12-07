import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/app_icon.dart';

import '../controllers/profile_controller.dart';
import '../models/tourist_spot.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.user,
    required this.profile,
    required this.spots,
  });
  final User user;
  final UserProfile profile;
  final List<TouristSpot> spots;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const bioLimit = 160;
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.profile.name.isNotEmpty
        ? widget.profile.name
        : widget.user.displayName ?? '',
  );
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _spots = [...widget.spots]
    ..sort((a, b) => a.name.compareTo(b.name));
  late String? _favorite =
      _spots.any((spot) => spot.id == widget.profile.favoriteSpotId)
      ? widget.profile.favoriteSpotId
      : null;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ProfileController().updateDetails(
        widget.user,
        name: _name.text.trim(),
        bio: _bio.text.trim(),
        favoriteSpotId: _favorite,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar o perfil.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Editar perfil')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.gutter),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: AppIcon(AppIcons.perfil),
                ),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Informe seu nome.'
                    : null,
              ),
              const SizedBox(height: AppTheme.gap),
              TextFormField(
                controller: _bio,
                maxLength: bioLimit,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Conte um pouco sobre você e suas viagens.',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppTheme.gap),
              DropdownButtonFormField<String?>(
                initialValue: _favorite,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Lugar favorito',
                  prefixIcon: AppIcon(AppIcons.favorito),
                ),
                items: [
                  const DropdownMenuItem(child: Text('Nenhum')),
                  for (final spot in _spots)
                    DropdownMenuItem(
                      value: spot.id,
                      child: Text(spot.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() => _favorite = value),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
