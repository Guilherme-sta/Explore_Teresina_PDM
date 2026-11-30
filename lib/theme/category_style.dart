import 'package:flutter/material.dart';

String normalizeSearch(String value) {
  const accents = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const plain = 'aaaaaeeeeiiiiooooouuuuc';
  return value
      .toLowerCase()
      .trim()
      .replaceAllMapped(
        RegExp('[$accents]'),
        (match) => plain[accents.indexOf(match[0]!)],
      )
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll(RegExp(r'[-_\s]+'), ' ');
}

enum CategoryStyle {
  tourist('Ponto turístico', 'ponto-turistico', Color(0xff6a2bd9)),
  nature('Natureza', 'natureza', Color(0xff14693c)),
  leisure('Lazer', 'lazer', Color(0xff125f82)),
  history('História', 'historia', Color(0xff8c431e)),
  culture('Cultura', 'cultura', Color(0xff972b70)),
  craft('Artesanato', 'artesanato', Color(0xff725213));

  const CategoryStyle(this.label, this.slug, this.color);
  final String label;
  final String slug;
  final Color color;
  String get icon => 'assets/icones/categorias/$slug.svg';
  String get pin => 'assets/png/pins/pin-$slug@3x.png';

  static CategoryStyle from(String category) {
    final name = normalizeSearch(category);
    if (name == 'historia e cultura') return history;
    return values.firstWhere(
      (style) => normalizeSearch(style.label) == name,
      orElse: () => tourist,
    );
  }
}
