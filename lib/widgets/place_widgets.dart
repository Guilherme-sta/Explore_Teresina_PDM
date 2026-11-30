import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/tourist_spot.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import 'filtered_photo.dart';

class SpotFilters extends StatelessWidget {
  const SpotFilters({
    super.key,
    required this.selected,
    required this.onCategory,
    required this.onSearch,
    this.onClear,
    this.controller,
  });
  final CategoryStyle? selected;
  final ValueChanged<CategoryStyle?> onCategory;
  final ValueChanged<String> onSearch;
  final VoidCallback? onClear;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: controller,
        onChanged: onSearch,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Busque por nome ou categoria',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: onClear == null
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                ),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [null, ...CategoryStyle.values]
              .map(
                (style) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: ChoiceChip(
                      backgroundColor: Colors.white,
                      avatar: style == null
                          ? const Icon(Icons.apps, size: 18)
                          : SvgPicture.asset(
                              style.icon,
                              width: 18,
                              height: 18,
                              colorFilter: ColorFilter.mode(
                                style.color,
                                BlendMode.srcIn,
                              ),
                            ),
                      label: Text(style?.label ?? 'Todos'),
                      selected: selected == style,
                      onSelected: (_) => onCategory(style),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    ],
  );
}

Iterable<TouristSpot> filterSpots(
  Iterable<TouristSpot> spots,
  String query,
  CategoryStyle? selected,
) {
  final search = normalizeSearch(query);
  return spots.where((spot) {
    final category = CategoryStyle.from(spot.category);
    return (selected == null || selected == category) &&
        (normalizeSearch(spot.name).contains(search) ||
            normalizeSearch(spot.category).contains(search) ||
            normalizeSearch(category.label).contains(search));
  });
}

class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.category, {super.key});
  final String category;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.from(category);
    return Text(
      style.label,
      style: TextStyle(
        color: style.color,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.saved,
    required this.onPressed,
  });
  final bool saved;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: saved ? 'Remover dos salvos' : 'Salvar lugar',
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: AppTheme.darkPurple,
    ),
    onPressed: onPressed,
    icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
  );
}

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.spot,
    required this.heroTag,
    required this.saved,
    required this.onOpen,
    this.onFavorite,
    this.compact = false,
  });
  final TouristSpot spot;
  final String heroTag;
  final bool saved;
  final bool compact;
  final VoidCallback onOpen;
  final VoidCallback? onFavorite;

  @override
  Widget build(BuildContext context) {
    final photo = Hero(tag: heroTag, child: FilteredPhoto.spot(spot));
    final title = Text(
      spot.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w800),
    );
    final address = Text(
      spot.address,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppTheme.muted, fontSize: 12),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CategoryLabel(spot.category),
        const SizedBox(height: 4),
        title,
        const SizedBox(height: 4),
        address,
      ],
    );
    final heart = FavoriteButton(saved: saved, onPressed: onFavorite);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        photo,
                        Positioned(right: 6, top: 6, child: heart),
                      ],
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(12), child: info),
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 96, height: 108, child: photo),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: info,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: heart,
                  ),
                ],
              ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });
  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.purple, size: 42),
          const SizedBox(height: AppTheme.gap),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: AppTheme.gap),
            action!,
          ],
        ],
      ),
    ),
  );
}

typedef OpenSpot = void Function(TouristSpot spot, String heroTag);
typedef FavoriteAction = VoidCallback? Function(TouristSpot spot);

PlaceCard placeCard(
  TouristSpot spot,
  String section,
  Set<String> ids,
  FavoriteAction favorite,
  OpenSpot open, {
  bool compact = false,
}) {
  final tag = '$section-${spot.id}';
  return PlaceCard(
    spot: spot,
    heroTag: tag,
    saved: ids.contains(spot.id),
    onOpen: () => open(spot, tag),
    onFavorite: favorite(spot),
    compact: compact,
  );
}
