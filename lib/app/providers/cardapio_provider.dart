import 'package:flutter/material.dart';
import '../models/product.dart';

class CardapioProvider extends ChangeNotifier {
  final List<Product> _products = [
    Product(
      id: 1,
      name: 'X Burger',
      price: 5.00,
      category: 'Sanduíches',
      image: '🍔',
    ),
    Product(
      id: 2,
      name: 'X Egg',
      price: 4.50,
      category: 'Sanduíches',
      image: '🥪',
    ),
    Product(
      id: 3,
      name: 'X Bacon',
      price: 7.00,
      category: 'Sanduíches',
      image: '🥓',
    ),
    Product(
      id: 4,
      name: 'Fries',
      price: 2.00,
      category: 'Acompanhamentos',
      image: '🍟',
    ),
    Product(
      id: 5,
      name: 'Soft Drink',
      price: 2.50,
      category: 'Bebidas',
      image: '🥤',
    ),
    // NOVO ITEM (COMBO) ADICIONADO:
    Product(
      id: 6,
      name: 'Combo X-Burger + Fritas',
      price: 6.50, // Preço promocional
      category: 'Combos',
      image: '🍔🍟',
    ),
  ];

  List<Product> get products => _products;

  // TODA A LÓGICA DE 'selectedItems' FOI REMOVIDA.
}