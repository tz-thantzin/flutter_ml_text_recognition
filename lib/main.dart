import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/pages/home_page.dart';

void main() {
  // Ensure that all necessary Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    // Wrap the app in ProviderScope for Riverpod
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ML Kit Text Recognition',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: false, // Set to false to use default colors easily
      ),
      home: const HomePage(),
    );
  }
}
