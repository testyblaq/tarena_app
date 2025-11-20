import 'package:flutter/material.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const TarenaApp());
}

class TarenaApp extends StatelessWidget {
  const TarenaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tarena',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const MainNavigation(),
    );
  }
}
