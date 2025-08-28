import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class PaymentService {
  // This is a placeholder for your backend server URL.
  // This server will handle creating a PaymentIntent with your secret key.
  static const String _backendUrl = 'YOUR_BACKEND_URL'; 

  /// Fetches a PaymentIntent from the backend server.
  ///
  /// This function is crucial for securely handling payments. Your app must
  /// never contain your secret API key. The backend server uses the secret key
  /// to create a PaymentIntent and returns the clientSecret, which is safe
  /// for the app to use.
  Future<String?> _createPaymentIntent(double amount, String currency) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/create-payment-intent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          // Stripe requires the amount in the smallest currency unit (e.g., cents).
          'amount': (amount * 100).toInt(),
          'currency': currency,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // The backend returns the clientSecret.
        return data['clientSecret'];
      }
      
      // If the response is not successful, print the body for debugging.
      print('Failed to create payment intent: ${response.body}');
      return null;
    } catch (e) {
      print('Error creating payment intent: $e');
      return null;
    }
  }

  /// Initiates the payment flow by creating a PaymentIntent and showing the
  /// Stripe payment sheet.
  Future<bool> makePayment(BuildContext context, double amount) async {
    try {
      // 1. Fetch the PaymentIntent from your backend.
      final clientSecret = await _createPaymentIntent(amount, 'usd');
      if (clientSecret == null) {
        return false;
      }
      
      // 2. Initialize the payment sheet with the fetched clientSecret.
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          style: Theme.of(context).brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          merchantDisplayName: 'Mini E-Commerce',
        ),
      );

      // 3. Display the payment sheet to the user.
      await Stripe.instance.presentPaymentSheet();
      
      // If the sheet is presented successfully and the user completes the flow,
      // it means the payment was successful.
      return true;
    } on Exception catch (e) {
      if (e is StripeException) {
        // Handle Stripe-specific errors.
        if (e.error.code == 'Canceled') {
          print('Payment cancelled by user.');
        } else {
          print('Stripe Error: ${e.error.localizedMessage}');
        }
      } else {
        // Handle other general exceptions.
        print('An unexpected error occurred during payment: $e');
      }
      // Return false to indicate payment failure.
      return false;
    }
  }
}
