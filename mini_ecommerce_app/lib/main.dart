// Main entry point and provider setup for the app.
//-----------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mini_ecommerce_app/services/messaging_service.dart';
import 'package:provider/provider.dart';

import 'notifiers/auth_notifier.dart';
import 'notifiers/cart_notifier.dart';
import 'notifiers/product_notifier.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

// Import this file after creating it
// import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform, // Uncomment after generating
  );

   // Initialize the messaging service
  await MessagingService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
        ChangeNotifierProvider(create: (_) => CartNotifier()),
        ChangeNotifierProvider(create: (_) => ProductNotifier()),
      ],
      child: MaterialApp(
        title: 'Mini E-Commerce App',
        debugShowCheckedModeBanner: false, 
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: Consumer<AuthNotifier>(
          builder: (context, authNotifier, child) {
            return authNotifier.isLoggedIn ? const HomeScreen() : const AuthScreen();
          },
        ),
      ),
    );
  }
}