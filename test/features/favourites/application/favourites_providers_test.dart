import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_application_1/core/utils/app_assets.dart';
import 'package:flutter_application_1/features/favourites/application/favourites_providers.dart';
import 'package:flutter_application_1/features/favourites/data/favourites_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

class MockFavouritesRepository extends Mock implements FavouritesRepository {}

Product product(int id) => Product(
      id: id,
      name: 'Lamp $id',
      category: 'Home',
      price: 1899,
      rating: 4,
      description: 'Table lamp',
      image: AppAssets.productImage(null),
    );

void main() {
  late MockFavouritesRepository repository;
  late ProviderContainer container;

  FavouritesNotifier notifier() => container.read(favouritesProvider.notifier);
  FavouritesState state() => container.read(favouritesProvider);

  setUp(() {
    repository = MockFavouritesRepository();
    container = ProviderContainer(
      overrides: [
        favouritesRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);

    when(() => repository.addFavorite(any())).thenAnswer((_) async {});
    when(() => repository.removeFavorite(any())).thenAnswer((_) async {});
  });

  test('initial state is empty', () {
    expect(state().products, isEmpty);
    expect(state().favouriteIds, isEmpty);
    expect(state().isLoading, isFalse);
    expect(state().errorMessage, isNull);
  });

  test('loadFavorites shows loading, then products', () async {
    final pending = Completer<List<Product>>();
    when(() => repository.getFavorites()).thenAnswer((_) => pending.future);

    final future = notifier().loadFavorites();
    expect(state().isLoading, isTrue);

    pending.complete([product(1)]);
    await future;

    expect(state().isLoading, isFalse);
    expect(state().favouriteIds, {1});
  });

  test('loadFavorites failure sets error', () async {
    final error = Exception('boom');
    when(() => repository.getFavorites()).thenAnswer((_) async => throw error);

    await notifier().loadFavorites();

    expect(state().isLoading, isFalse);
    expect(state().errorMessage, FavouritesRepository.errorMessage(error));
  });

  test('toggle adds a favourite', () async {
    final result = await notifier().toggleFavorite(5);

    expect(result, isTrue);
    expect(state().favouriteIds, {5});
    verify(() => repository.addFavorite(5)).called(1);
  });

  test('second toggle removes it', () async {
    await notifier().toggleFavorite(5);
    final result = await notifier().toggleFavorite(5);

    expect(result, isTrue);
    expect(state().favouriteIds, isEmpty);
    verify(() => repository.removeFavorite(5)).called(1);
  });

  test('toggle removes a loaded product', () async {
    when(() => repository.getFavorites())
        .thenAnswer((_) async => [product(1), product(2)]);
    await notifier().loadFavorites();

    await notifier().toggleFavorite(1);

    expect(state().favouriteIds, {2});
  });

  test('toggle failure returns false and keeps state', () async {
    final error = Exception('boom');
    when(() => repository.addFavorite(5))
        .thenAnswer((_) async => throw error);

    final result = await notifier().toggleFavorite(5);

    expect(result, isFalse);
    expect(state().favouriteIds, isEmpty);
    expect(state().errorMessage, FavouritesRepository.errorMessage(error));
  });
}