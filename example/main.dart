// example/main.dart
import 'package:flutter/material.dart';
import 'package:duo_animations/duo_animations.dart'; // if installed as package

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.grey[200],
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DuoBounce(
                onTap: () {
                  // do something
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)),
                  child: const Text('Check', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // show correct overlay, for example
                  showDialog(context: context, builder: (_) => const Dialog(child: SizedBox(width: 200, height: 200, child: DuoCorrect())));
                },
                child: const Text('Show Correct'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}