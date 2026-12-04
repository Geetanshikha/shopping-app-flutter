import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavouritesNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() => <int>{};

  void toggle(int productId) {
    final updated = {...state};

    if (!updated.add(productId)) {
      updated.remove(productId);
    }

    state = updated;
  }
}

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, Set<int>>(FavouritesNotifier.new);
