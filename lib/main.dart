import 'package:flutter/material.dart';
import 'welcome_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Learning Assistant',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const WelcomePage(),
    );
  }
}