import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';

class FavoritesNotifier extends Notifier<List<Perfume>> {
  @override
  List<Perfume> build() => [];

  void toggleFavorite(Perfume perfume) {
    if (state.any((p) => p.id == perfume.id)) {
      state = state.where((p) => p.id != perfume.id).toList();
    } else {
      state = [...state, perfume];
    }
  }

  bool isFavorite(String id) => state.any((p) => p.id == id);
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<Perfume>>(FavoritesNotifier.new);
