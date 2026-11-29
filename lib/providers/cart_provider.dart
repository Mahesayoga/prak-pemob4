// Tugas 4 — State Management dengan Riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/item.dart';

/// Mengelola state daftar item keranjang menggunakan Riverpod [Notifier].
class CartNotifier extends Notifier<List<Item>> {
  @override
  List<Item> build() => const [];

  void addItem(Item item) {
    state = [...state, item];
  }

  void removeItem(Item item) {
    final index = state.indexOf(item);
    if (index == -1) return;
    // Hapus hanya kemunculan pertama agar perilakunya identik dengan List.remove.
    state = [
      ...state.sublist(0, index),
      ...state.sublist(index + 1),
    ];
  }

  void clearCart() {
    state = const [];
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<Item>>(
  CartNotifier.new,
);

/// Provider turunan untuk menghitung total harga keranjang secara otomatis.
final cartTotalPriceProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.price);
});
