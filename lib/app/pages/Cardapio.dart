import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cardapio_provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart'; // Importar o CartProvider
import '../widgets/navigation_bar.dart';

class Cardapio extends StatelessWidget {
  const Cardapio({super.key});

  @override
  Widget build(BuildContext context) {
    // Lendo o cardapioProvider (só para pegar a lista de produtos)
    final cardapioProvider = Provider.of<CardapioProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cardápio',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
      ),
      // MUDANÇA: O body agora é uma Coluna que "ouve" o CartProvider
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          return Column(
            children: [
              // 1. A LISTA DE PRODUTOS (que rola)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCategorySection(
                        context,
                        "Sanduíches",
                        cardapioProvider.products
                            .where((p) => p.category == "Sanduíches")
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      _buildCategorySection(
                        context,
                        "Acompanhamentos",
                        cardapioProvider.products
                            .where((p) => p.category == "Acompanhamentos")
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                      _buildCategorySection(
                        context,
                        "Bebidas",
                        cardapioProvider.products
                            .where((p) => p.category == "Bebidas")
                            .toList(),
                      ),
                      // Seção de Combos REMOVIDA (conforme solicitado)
                      const SizedBox(height: 100), // Espaço para o mini-carrinho
                    ],
                  ),
                ),
              ),
              // 2. O MINI-CARRINHO (só aparece se o carrinho não estiver vazio)
              if (!cartProvider.isEmpty)
                _buildMiniCart(context, cartProvider),
            ],
          );
        },
      ),
      bottomNavigationBar: const CustomNavigationBar(currentIndex: 1),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    String title,
    List<Product> products,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        ...products.map((product) => _buildProductCard(
              context,
              product,
            )),
      ],
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product product,
  ) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          cartProvider.addItem(product);
          // O snackbar verde ainda é um bom feedback imediato
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${product.name} adicionado ao carrinho!'),
              duration: const Duration(seconds: 1),
              backgroundColor: Colors.green.shade700,
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    product.image,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'R\$ ${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NOVO WIDGET: O "Mini-Carrinho" no rodapé
  Widget _buildMiniCart(BuildContext context, CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Informações de Total
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${cartProvider.itemCount} ${cartProvider.itemCount == 1 ? 'item' : 'itens'}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
              Text(
                'R\$ ${cartProvider.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF4444),
                ),
              ),
            ],
          ),
          // Botão para ver o carrinho
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, '/carrinho');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Text('Ver Carrinho'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, size: 14),
              ],
            ),
          )
        ],
      ),
    );
  }
}