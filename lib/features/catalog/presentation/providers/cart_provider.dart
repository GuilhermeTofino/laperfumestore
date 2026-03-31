import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/cart_item.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  void addItem(Perfume perfume) {
    final exists = state.any((item) => item.perfume.id == perfume.id);
    
    if (exists) {
      // Se já existe, não fazemos nada (regra de 1 unidade por perfume)
      return;
    }
    
    state = [...state, CartItem(id: DateTime.now().toString(), perfume: perfume)];
  }

  void removeItem(String cartItemId) {
    state = state.where((item) => item.id != cartItemId).toList();
  }

  double get totalValue => state.fold(0, (sum, item) => sum + item.perfume.price);

  void clear() {
    state = [];
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);
