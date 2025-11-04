import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/navigation_bar.dart';

// 1. IMPORTAR O CLOUD FIRESTORE
import 'package:cloud_firestore/cloud_firestore.dart';

class Pagamento extends StatefulWidget {
  const Pagamento({super.key});

  @override
  State createState() => _PagamentoScreenState();
}

class _PagamentoScreenState extends State {
  String _paymentMethod = 'credit_card';
  bool _isProcessing = false;

  // 2. NOVA VARIÁVEL PARA GUARDAR O TIPO DE ENTREGA
  // (O valor 'entrega' corresponde ao da sua foto)
  String _orderType = 'entrega'; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pagamento',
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
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderSummary(cartProvider),
                const SizedBox(height: 24),
                
                // 3. ADICIONADO O NOVO SELETOR DE ENTREGA AQUI
                _buildOrderTypeOptions(),
                const SizedBox(height: 24),

                _buildPaymentMethods(),
                const SizedBox(height: 24),
                _buildPaymentButton(context, cartProvider),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const CustomNavigationBar(currentIndex: 3),
    );
  }

  Widget _buildOrderSummary(CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumo do Pedido',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          ...cartProvider.items.values.map((cartItem) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${cartItem.quantity}x ${cartItem.product.name}'),
                    Text('R\$ ${cartItem.totalPrice.toStringAsFixed(2)}'),
                  ],
                ),
              )),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal:',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280), // Cor 'muted'
                ),
              ),
              Text(
                'R\$ ${cartProvider.subtotalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (cartProvider.discountAmount > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Desconto Combo:',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.green.shade700, // Cor de destaque
                  ),
                ),
                Text(
                  '- R\$ ${cartProvider.discountAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          if (cartProvider.discountAmount > 0) const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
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
        ],
      ),
    );
  }

  // 4. NOVO WIDGET COMPLETO PARA ESCOLHER ENTREGA/RETIRADA
  Widget _buildOrderTypeOptions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tipo de Pedido',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          // Opção "Entrega"
          RadioListTile<String>(
            value: 'entrega', // O valor que será salvo no Firebase
            groupValue: _orderType,
            onChanged: (String? newValue) {
              setState(() {
                _orderType = newValue!;
              });
            },
            title: const Row(
              children: [
                Icon(Icons.delivery_dining, color: Color(0xFF6B7280)),
                SizedBox(width: 12),
                Text('Entrega (Delivery)'),
              ],
            ),
            activeColor: const Color(0xFFEF4444),
            contentPadding: EdgeInsets.zero,
          ),
          // Opção "Retirada"
          RadioListTile<String>(
            value: 'retirada', // O valor que será salvo no Firebase
            groupValue: _orderType,
            onChanged: (String? newValue) {
              setState(() {
                _orderType = newValue!;
              });
            },
            title: const Row(
              children: [
                Icon(Icons.storefront, color: Color(0xFF6B7280)),
                SizedBox(width: 12),
                Text('Retirada no Local'),
              ],
            ),
            activeColor: const Color(0xFFEF4444),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }


  Widget _buildPaymentMethods() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forma de Pagamento',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentOption(
            'credit_card',
            'Cartão de Crédito',
            Icons.credit_card,
          ),
          _buildPaymentOption(
            'debit_card',
            'Cartão de Débito',
            Icons.payment,
          ),
          _buildPaymentOption(
            'pix',
            'PIX',
            Icons.qr_code,
          ),
          _buildPaymentOption(
            'cash',
            'Dinheiro',
            Icons.attach_money,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String value, String title, IconData icon) {
    return RadioListTile(
      value: value,
      groupValue: _paymentMethod,
      onChanged: (String? newValue) {
        setState(() {
          _paymentMethod = newValue!;
        });
      },
      title: Row(
        children: [
          Icon(icon, color: const Color(0xFF6B7280)),
          const SizedBox(width: 12),
          Text(title),
        ],
      ),
      activeColor: const Color(0xFFEF4444),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildPaymentButton(BuildContext context, CartProvider cartProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
            _isProcessing ? null : () => _processPayment(context, cartProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isProcessing
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle),
                  SizedBox(width: 8),
                  Text(
                    'Confirmar Pagamento',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // 5. FUNÇÃO PARA SALVAR O PEDIDO (QUE ESTAVA FALTANDO NO SEU CÓDIGO)
  Future<void> _saveOrderToFirebase(
      CartProvider cart, String paymentMethod) async {
    final firestore = FirebaseFirestore.instance;

    // Converte os itens do carrinho para uma lista
    final itemsList = cart.items.values.map((item) {
      return {
        'id': item.product.id,
        'name': item.product.name,
        'quantity': item.quantity,
        'unitPrice': item.product.price,
        'totalPrice': item.totalPrice,
      };
    }).toList();

    // Cria o documento do pedido na coleção 'pedidos'
    await firestore.collection('pedidos').add({
      'timestamp': FieldValue.serverTimestamp(),
      'subtotal': cart.subtotalAmount,
      'discount': cart.discountAmount,
      'total': cart.totalAmount,
      'paymentMethod': paymentMethod,
      'tipo': _orderType, // <-- SALVANDO O NOVO CAMPO AQUI
      'items': itemsList,
      'status': 'Recebido', // <-- 'Recebido' é o status correto para um novo pedido
    });
  }

  // 6. FUNÇÃO DE PAGAMENTO ATUALIZADA PARA CHAMAR O FIREBASE
  Future _processPayment(BuildContext context, CartProvider cartProvider) async {
    setState(() {
      _isProcessing = true;
    });

    // Tenta salvar no Firebase PRIMEIRO
    try {
      await _saveOrderToFirebase(cartProvider, _paymentMethod);

      // Simular processamento (opcional)
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        cartProvider.clearCart();

        // Mostrar diálogo de sucesso
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              icon: const Icon(
                Icons.check_circle,
                color: Color(0xFF10B981),
                size: 64,
              ),
              title: const Text(
                'Pagamento Confirmado!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              content: const Text(
                'Seu pedido foi confirmado e está sendo preparado.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                ),
              ),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/',
                        (Route route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF4444),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Voltar ao Início'),
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      // Se der erro ao salvar no Firebase
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao registrar pedido: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() {
      _isProcessing = false;
    });
  }
}