import 'package:flutter/material.dart';

void main() {
  runApp(const BildungsprogrammApp());
}

class BildungsprogrammApp extends StatelessWidget {
  const BildungsprogrammApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bildungsprogramm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildungsprogramm'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'Willkommen beim Bildungsprogramm!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}
