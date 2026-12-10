import 'package:flutter/material.dart'; // базовые виджеты

void main() => runApp(const StartApp()); // точка входа

class StartApp extends StatelessWidget { // заготовка приложения
  const StartApp({super.key});           // без параметров

  @override                                                      // рисуем экран
  Widget build(BuildContext context) => const MaterialApp(       // основа приложения
    home: Scaffold(body: Center(child: Text('Campus Events'))), // пока только название
  );                                                             // конец MaterialApp
}                                                                // конец класса StartApp
