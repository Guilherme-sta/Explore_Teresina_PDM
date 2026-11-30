import 'package:flutter/material.dart';

import '../models/tourist_spot.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import '../widgets/filtered_photo.dart';
import '../widgets/place_widgets.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.displayName,
    required this.spots,
    required this.favoriteIds,
    required this.favorite,
    required this.open,
    required this.nearby,
    required this.loading,
    required this.error,
  });
  final String? displayName;
  final List<TouristSpot> spots;
  final Set<String> favoriteIds;
  final FavoriteAction favorite;
  final OpenSpot open;
  final VoidCallback nearby;
  final bool loading;
  final bool error;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _controller = TextEditingController();
  String _query = '';
  CategoryStyle? _category;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.displayName?.trim() ?? '';
    final firstName = name.isEmpty
        ? 'viajante'
        : name.split(RegExp(r'\s+')).first;
    final filtered = filterSpots(widget.spots, _query, _category);
    final featured = widget.spots.where((spot) => spot.featured).toList();
    final headings = Theme.of(context).textTheme.titleLarge;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                sliver: SliverList.list(
                  children: [
                    Text(
                      'Olá, $firstName!',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'O que vamos explorar hoje?',
                      style: TextStyle(color: AppTheme.muted),
                    ),
                    const SizedBox(height: AppTheme.gap),
                    SpotFilters(
                      controller: _controller,
                      selected: _category,
                      onCategory: (value) => setState(() => _category = value),
                      onSearch: (value) => setState(() => _query = value),
                      onClear: _query.isEmpty
                          ? null
                          : () {
                              _controller.clear();
                              setState(() => _query = '');
                            },
                    ),
                    if (_query.trim().isEmpty && _category == null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                        child: SizedBox(
                          height: 126,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const FilteredPhoto(
                                id: 'ponte-estaiada',
                                protectText: true,
                              ),
                              const ColoredBox(color: Color(0x7d271352)),
                              Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  onTap: widget.nearby,
                                  child: const Padding(
                                    padding: EdgeInsets.all(18),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Perto de você',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              Text(
                                                'Veja os lugares no mapa',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.near_me_outlined,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (featured.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Text(
                          'Em destaque',
                          style: headings?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 226,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: featured.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) => SizedBox(
                              width: 192,
                              child: placeCard(
                                featured[index],
                                'destaque',
                                widget.favoriteIds,
                                widget.favorite,
                                widget.open,
                                compact: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 20),
                    Text(
                      'Lugares para explorar',
                      style: headings?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              if (widget.loading)
                const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (widget.error || filtered.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: widget.error ? Icons.cloud_off : Icons.search_off,
                    message: widget.error
                        ? 'Não foi possível carregar os lugares.'
                        : 'Nenhum lugar encontrado.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  sliver: SliverList.list(
                    children: [
                      for (final spot in filtered)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: placeCard(
                            spot,
                            'inicio',
                            widget.favoriteIds,
                            widget.favorite,
                            widget.open,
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
