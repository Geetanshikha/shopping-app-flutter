import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String productId) {
    final updated = {...state};

    if (!updated.add(productId)) {
      updated.remove(productId);
    }

    state = updated;
  }
}

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);
