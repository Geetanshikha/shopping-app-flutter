import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/favourites/application/favourites_providers.dart';
import 'package:flutter_application_1/features/favourites/data/favourites_repository.dart';
import 'package:flutter_application_1/features/favourites/presentation/screen/favourites_screen.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/category_filter.dart';

class MockRepository extends Mock implements FavouritesRepository {}

Product product(int id, String category) => Product(
      id: id,
      name: 'Item $id',
      category: category,
      price: 100,
      rating: 4,
      description: 'Test',
      image: AppAssets.productImage(null),
    );

void main() {
  late MockRepository repository;

  setUp(() => repository = MockRepository());

  void respondWith(List<Product> products) {
    when(() => repository.getFavorites()).thenAnswer((_) async => products);
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const FavouritesScreen()),
        GoRoute(
          path: '/:rest(.*)',
          builder: (_, __) => const Text('details page'),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favouritesRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  Finder chip(String label) => find.descendant(
        of: find.byType(CategoryFilter),
        matching: find.text(label),
      );

  testWidgets('shows a loader', (tester) async {
    final pending = Completer<List<Product>>();
    when(() => repository.getFavorites()).thenAnswer((_) => pending.future);
    await pumpScreen(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the empty message', (tester) async {
    respondWith([]);
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(find.text('No favourite products yet'), findsOneWidget);
  });

  testWidgets('shows the error message', (tester) async {
    when(() => repository.getFavorites())
        .thenAnswer((_) async => throw Exception('boom'));
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to update favourites. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('filters by category', (tester) async {
    respondWith([product(1, 'Home'), product(2, 'Footwear')]);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(chip('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsNothing);
  });

  testWidgets('tapping a product opens details', (tester) async {
    respondWith([product(1, 'Home')]);
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Item 1'));
    await tester.pumpAndSettle();

    expect(find.text('details page'), findsOneWidget);
  });

  testWidgets('shows message when a category becomes empty', (tester) async {
    respondWith([product(1, 'Home'), product(2, 'Footwear')]);
    when(() => repository.removeFavorite(1)).thenAnswer((_) async {});
    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await tester.tap(chip('Home'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FavouritesScreen)),
    );
    await container.read(favouritesProvider.notifier).toggleFavorite(1);
    await tester.pumpAndSettle();

    expect(find.text('No favourites in this category'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads favourites', (tester) async {
  respondWith([product(1, 'Home')]);
  await pumpScreen(tester);
  await tester.pumpAndSettle();

  await tester.fling(find.text('Item 1'), const Offset(0, 600), 1000);
  await tester.pumpAndSettle();

  verify(() => repository.getFavorites()).called(2);
});

}