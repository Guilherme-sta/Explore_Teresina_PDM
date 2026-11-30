import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:trabalho_final_pdm/views/explore_page.dart';
import 'package:trabalho_final_pdm/widgets/spot_map.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trabalho_final_pdm/models/tourist_spot.dart';
import 'package:trabalho_final_pdm/theme/app_theme.dart';
import 'package:trabalho_final_pdm/theme/category_style.dart';
import 'package:trabalho_final_pdm/views/favorites_page.dart';
import 'package:trabalho_final_pdm/views/onboarding_page.dart';
import 'package:trabalho_final_pdm/views/onboarding_progress.dart';
import 'package:trabalho_final_pdm/widgets/place_widgets.dart';

void main() {
  test('busca por nome e categoria ignora caixa e acentos', () {
    final spot = TouristSpot.fromData('museu-do-piaui', {
      'name': 'Museu do Piauí',
      'category': 'História e cultura',
    });
    expect(filterSpots([spot], ' PIAUI ', null), [spot]);
    expect(filterSpots([spot], 'historia', CategoryStyle.history), [spot]);
    expect(filterSpots([spot], 'história', CategoryStyle.culture), isEmpty);
    expect(filterSpots([spot], 'sem resultado', null), isEmpty);
    expect(CategoryStyle.from('HISTÓRIA_E_CULTURA'), CategoryStyle.history);
  });

  test('Firestore aceita registros antigos e ignora metadados inválidos', () {
    final spot = TouristSpot.fromData('local', {
      'openingHours': [],
      'entryFee': 10.5,
      'photoCredit': '  ',
      'gallery': ['foto.jpg', null, 1, ' '],
      'latitude': -5,
      'longitude': -42,
    });
    expect(spot.openingHours, isNull);
    expect(spot.entryFee, 'R\$ 10,50');
    expect(spot.photoCredit, isNull);
    expect(spot.gallery, ['foto.jpg']);
    expect(spot.position?.latitude, -5);
    expect(TouristSpot.fromData('antigo', {}).gallery, isEmpty);
  });

  testWidgets(
    'boas-vindas percorre três telas em 390 × 844 e grava preferência',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final progress = OnboardingProgress();
      expect(await progress.read(), isFalse);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: OnboardingPage(onComplete: progress.complete),
        ),
      );
      expect(find.text('Descubra a cidade verde'), findsOneWidget);
      expect(tester.getSize(find.byType(FilledButton)).height, 56);
      for (var page = 0; page < 2; page++) {
        await tester.tap(find.text('Continuar'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Guarde seus favoritos'), findsOneWidget);
      await tester.tap(find.text('Começar'));
      await tester.pumpAndSettle();
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      expect(await OnboardingProgress().read(), isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('estado vazio dos salvos volta a explorar', (tester) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: FavoritesPage(
          spots: const [],
          remove: (_) => null,
          open: (_, _) {},
          loading: false,
          error: false,
          explore: () => opened = true,
        ),
      ),
    );
    expect(find.text('Você ainda não salvou nenhum lugar.'), findsOneWidget);
    await tester.tap(find.text('Explorar lugares'));
    expect(opened, isTrue);
  });

  testWidgets('busca e filtro ativos ocultam os destaques', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final spot = TouristSpot.fromData('museu-do-piaui', {
      'name': 'Museu do Piauí',
      'category': 'História e cultura',
      'isFeatured': true,
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ExplorePage(
            displayName: 'Ana Silva',
            spots: [spot],
            favoriteIds: const {},
            favorite: (_) => null,
            open: (_, _) {},
            nearby: () {},
            loading: false,
            error: false,
          ),
        ),
      ),
    );
    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(find.text('Em destaque'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'pIaUi');
    await tester.pumpAndSettle();
    expect(find.text('Em destaque'), findsNothing);
    expect(find.text('Museu do Piauí'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Em destaque'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Lazer'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Lazer'));
    await tester.pumpAndSettle();
    expect(find.text('Em destaque'), findsNothing);
    expect(find.text('Nenhum lugar encontrado.'), findsOneWidget);
  });

  testWidgets('Web informa que o mapa está indisponível sem chave', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpotMap(
            initialCameraPosition: CameraPosition(target: LatLng(-5, -42)),
            markers: {},
          ),
        ),
      ),
    );
    expect(find.text('Mapa indisponível nesta versão Web.'), findsOneWidget);
    expect(find.byType(GoogleMap), findsNothing);
  }, skip: !kIsWeb);
}
