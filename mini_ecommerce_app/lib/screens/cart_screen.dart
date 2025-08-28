// screens/cart_screen.dart
// Displays the cart items with update/remove functionality.
//-----------------------------------------------------------------------------
import 'package:flutter/material.dart';
import 'package:mini_ecommerce_app/model/cart_item.dart';
import 'package:provider/provider.dart';

import '../notifiers/cart_notifier.dart';

import '../services/payment_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cartNotifier = Provider.of<CartNotifier>(context);
    final paymentService = PaymentService();
    
    Future<void> _handleCheckout() async {
      final totalAmount = cartNotifier.cartTotal;
      if (totalAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Your cart is empty!')),
        );
        return;
      }

      // Show a loading indicator while the payment is processed.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Processing payment...'),
            ],
          ),
          duration: Duration(days: 365), // A very long duration to keep it visible
        ),
      );

      final success = await paymentService.makePayment(context, totalAmount);
      
      // Hide the loading indicator.
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (success) {
        cartNotifier.clearCart();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checkout successful!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment failed. Please try again.')),
        );
      }
    }
    
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cartNotifier.cartItems.length,
              itemBuilder: (context, index) {
                final cartItem = cartNotifier.cartItems[index];
                return CartItemWidget(cartItem: cartItem);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '\$${cartNotifier.cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _handleCheckout,
                  child: const Text('Checkout'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CartItemWidget extends StatelessWidget {
  final CartItem cartItem;
  const CartItemWidget({Key? key, required this.cartItem}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cartNotifier = Provider.of<CartNotifier>(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(cartItem.product.name),
        subtitle: Text('Quantity: ${cartItem.quantity}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () {
                cartNotifier.updateProductQuantity(cartItem.product.id, cartItem.quantity - 1);
              },
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                cartNotifier.updateProductQuantity(cartItem.product.id, cartItem.quantity + 1);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                cartNotifier.removeProductFromCart(cartItem.product.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}