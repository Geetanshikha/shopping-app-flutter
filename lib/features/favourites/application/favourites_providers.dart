import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/favourites_repository.dart';
import '../../products/domain/product.dart';

final favouritesRepositoryProvider = Provider<FavouritesRepository>((ref) {
  return FavouritesRepository();
});

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, FavouritesState>(
  FavouritesNotifier.new,
);

class FavouritesState {
  const FavouritesState({
    this.products = const [],
    this.localFavoriteIds = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Product> products;
  final Set<int> localFavoriteIds;
  final bool isLoading;
  final String? errorMessage;

  Set<int> get favouriteIds => {
        ...products.map((product) => product.id),
        ...localFavoriteIds,
      };

  FavouritesState copyWith({
    List<Product>? products,
    Set<int>? localFavoriteIds,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FavouritesState(
      products: products ?? this.products,
      localFavoriteIds: localFavoriteIds ?? this.localFavoriteIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class FavouritesNotifier extends Notifier<FavouritesState> {
  @override
  FavouritesState build() => const FavouritesState();

  Future<void> loadFavorites() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final products =
          await ref.read(favouritesRepositoryProvider).getFavorites();
      state = FavouritesState(products: products);
    } catch (error) {
      state = FavouritesState(
        errorMessage: FavouritesRepository.errorMessage(error),
      );
    }
  }

  Future<bool> toggleFavorite(int productId) async {
    final isFavorite = state.favouriteIds.contains(productId);

    try {
      if (isFavorite) {
        await ref.read(favouritesRepositoryProvider).removeFavorite(productId);
        state = state.copyWith(
          products: state.products
              .where((product) => product.id != productId)
              .toList(),
          localFavoriteIds: {...state.localFavoriteIds}..remove(productId),
        );
      } else {
        await ref.read(favouritesRepositoryProvider).addFavorite(productId);
        state = state.copyWith(
          localFavoriteIds: {...state.localFavoriteIds, productId},
        );
      }
      return true;
    } catch (error) {
      state = state.copyWith(
        errorMessage: FavouritesRepository.errorMessage(error),
      );
      return false;
    }
  }
}
