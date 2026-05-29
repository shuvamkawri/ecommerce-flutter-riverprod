import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/cart_item.dart';
import '../../../products/domain/entities/product.dart';

// CartNotifier — manages the shopping cart as an in-memory list.
//
// WHY Notifier (not AsyncNotifier):
//  Cart operations (add, remove, update qty) are synchronous in-memory mutations.
//  There is no async work during state changes — only when persisting to an API,
//  which we handle as a fire-and-forget side-effect (TODO).
//
// WHY Notifier over StateNotifier:
//  Notifier is the modern Riverpod 2.x replacement for StateNotifier.
//  It has access to ref (so it can read other providers like authProvider for
//  userId when the cart API is integrated) and participates in the lifecycle.
//
// TO INTEGRATE CART API:
//  1. Make CartNotifier extend AsyncNotifier<List<CartItem>>.
//  2. build() calls GET /carts/user/{userId}.
//  3. addItem(), removeItem() call POST/PATCH/DELETE, then update local state.

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => []; // Cart starts empty on app launch.

  // ── Add / increment ────────────────────────────────────────────────────────
  void addItem(Product product) {
    final existing = state.where((i) => i.product.id == product.id).firstOrNull;

    if (existing != null) {
      // Increment quantity if the product is already in the cart.
      state = [
        for (final item in state)
          if (item.product.id == product.id)
            item.copyWith(quantity: item.quantity + 1)
          else
            item,
      ];
    } else {
      state = [...state, CartItem(product: product, quantity: 1)];
    }
    // TODO: POST /carts/add with { productId, quantity } when API ready.
  }

  // ── Remove entirely ────────────────────────────────────────────────────────
  void removeItem(int productId) {
    state = state.where((i) => i.product.id != productId).toList();
    // TODO: DELETE /carts/{id} when API ready.
  }

  // ── Increment / decrement quantity ─────────────────────────────────────────
  void updateQuantity(int productId, int newQty) {
    if (newQty <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: newQty)
        else
          item,
    ];
    // TODO: PATCH /carts/{id} with { quantity: newQty } when API ready.
  }

  void clearCart() {
    state = [];
    // TODO: call order placement API then clear locally.
  }
}

// WHY NotifierProvider (not StateNotifierProvider):
//  Riverpod 2.x — NotifierProvider is the type-safe, ref-aware replacement.
final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

// ── Derived / computed providers ───────────────────────────────────────────────
// WHY separate derived providers instead of getters in the notifier:
//  Widgets that only care about the total don't rebuild when the product list
//  changes in a way that doesn't affect the total — Riverpod's select() gives
//  even finer control but these providers are already minimal.

final cartItemCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.quantity);
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider).fold(0.0, (sum, item) => sum + item.subtotal);
});

final cartIsEmptyProvider = Provider<bool>((ref) {
  return ref.watch(cartProvider).isEmpty;
});
