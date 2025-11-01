import 'package:flutter/material.dart';
import 'screens/homepage.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '卡路里分析器',
      theme: ThemeData(useMaterial3: true),
      home: CalorieAnalyzerPage(),
    );
  }
}