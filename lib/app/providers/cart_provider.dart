import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get totalPrice => product.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    if (_items.containsKey(productId)) {
      if (_items[productId]!.quantity > 1) {
        _items[productId]!.quantity--;
      } else {
        _items.remove(productId);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // --- INÍCIO DAS MUDANÇAS ---

  // 1. 'totalAmount' foi renomeado para 'subtotalAmount'
  double get subtotalAmount {
    return _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // 2. Novo getter para calcular descontos
  double get discountAmount {
    // Lógica de exemplo: Desconto de R$ 0.50 para cada combo de
    // X Burger (id: 1) + Fries (id: 4)
    final bool hasBurger = _items.containsKey(1);
    final bool hasFries = _items.containsKey(4);

    if (hasBurger && hasFries) {
      final int burgerQty = _items[1]!.quantity;
      final int friesQty = _items[4]!.quantity;

      // Calcula o número de combos completos (o menor número entre as duas quantidades)
      final int comboCount = burgerQty < friesQty ? burgerQty : friesQty;

      return comboCount * 0.50; // R$ 0.50 de desconto por combo
    }

    return 0.0; // Sem desconto
  }

  // 3. 'totalAmount' agora calcula o valor final
  double get totalAmount {
    return subtotalAmount - discountAmount;
  }

  // --- FIM DAS MUDANÇAS ---

  int get itemCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  bool get isEmpty => _items.isEmpty;
}