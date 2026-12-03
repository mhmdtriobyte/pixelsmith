import 'package:flutter/material.dart';
import 'editor_screen.dart';

void main() {
  runApp(const PixelsmithApp());
}

class PixelsmithApp extends StatelessWidget {
  const PixelsmithApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: EditorScreen(),
    );
  }
}
