import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/carrito_item.dart';
import '../../models/plato.dart';
import 'storage_provider.dart';

/// StateNotifier for managing cart state
class CartNotifier extends StateNotifier<List<CarritoItem>> {
  final Ref ref;
  static const String _cartStorageKey = 'cart_items';

  CartNotifier(this.ref) : super([]) {
    _loadCart();
  }

  /// Load cart from local storage
  Future<void> _loadCart() async {
    try {
      final storage = ref.read(storageServiceProvider);
      final cartJson = await storage.getString(_cartStorageKey);

      if (cartJson != null && cartJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(cartJson);
        state = decoded
            .map((item) => CarritoItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // If loading fails, start with empty cart
      state = [];
    }
  }

  /// Persist cart to local storage
  Future<void> _saveCart() async {
    try {
      final storage = ref.read(storageServiceProvider);
      final cartJson = jsonEncode(state.map((item) => item.toJson()).toList());
      await storage.setString(_cartStorageKey, cartJson);
    } catch (e) {
      // Silently fail - cart will be lost but app continues
      print('Error saving cart: $e');
    }
  }

  /// Add item to cart or increase quantity if already exists
  void addItem(Plato plato, int cantidad) {
    final existingIndex = state.indexWhere((item) => item.plato.id == plato.id);

    if (existingIndex >= 0) {
      // Item exists, update quantity
      final updatedItem = state[existingIndex].copyWith(
        cantidad: state[existingIndex].cantidad + cantidad,
      );
      state = [
        ...state.sublist(0, existingIndex),
        updatedItem,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // New item, add to cart
      state = [...state, CarritoItem(plato: plato, cantidad: cantidad)];
    }

    _saveCart();
  }

  /// Remove item from cart
  void removeItem(int platoId) {
    state = state.where((item) => item.plato.id != platoId).toList();
    _saveCart();
  }

  /// Update quantity of an item
  void updateQuantity(int platoId, int cantidad) {
    if (cantidad <= 0) {
      removeItem(platoId);
      return;
    }

    final index = state.indexWhere((item) => item.plato.id == platoId);
    if (index >= 0) {
      final updatedItem = state[index].copyWith(cantidad: cantidad);
      state = [
        ...state.sublist(0, index),
        updatedItem,
        ...state.sublist(index + 1),
      ];
      _saveCart();
    }
  }

  /// Clear all items from cart
  void clear() {
    state = [];
    _saveCart();
  }

  /// Calculate total before discounts
  double get totalBruto {
    return state.fold(
      0.0,
      (sum, item) => sum + (item.plato.precioBase * item.cantidad),
    );
  }

  /// Calculate total discount amount
  double get descuentoTotal {
    return state.fold(0.0, (sum, item) {
      final descuento =
          (item.plato.precioBase - item.plato.precioFinal) * item.cantidad;
      return sum + descuento;
    });
  }

  /// Calculate final total after discounts
  double get totalNeto {
    return state.fold(0.0, (sum, item) => sum + item.subtotal);
  }
}

/// Provider for cart state
final cartProvider = StateNotifierProvider<CartNotifier, List<CarritoItem>>((
  ref,
) {
  return CartNotifier(ref);
});

/// IGV rate in Peru (18%)
const double igvRate = 0.18;

/// Provider for cart totals - recalculates when cart changes
final cartTotalsProvider = Provider<Map<String, double>>((ref) {
  final cartItems = ref.watch(cartProvider);

  final totalBruto = cartItems.fold(
    0.0,
    (sum, item) => sum + (item.plato.precioBase * item.cantidad),
  );

  final descuentoTotal = cartItems.fold(0.0, (sum, item) {
    final descuento =
        (item.plato.precioBase - item.plato.precioFinal) * item.cantidad;
    return sum + descuento;
  });

  final subtotal = cartItems.fold(0.0, (sum, item) => sum + item.subtotal);

  // Calculate IGV (18%)
  final igv = subtotal * igvRate;
  final totalConIgv = subtotal + igv;

  return {
    'totalBruto': totalBruto,
    'descuentoTotal': descuentoTotal,
    'subtotal': subtotal,
    'igv': igv,
    'totalConIgv': totalConIgv,
  };
});

/// Provider for cart item count
final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.cantidad);
});
