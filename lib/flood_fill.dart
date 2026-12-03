import 'package:flutter/material.dart';

void floodFill(List<Color> pixels, int n, int index, Color color) {
  Color oldColor = pixels[index];
  List<int> stack = [index];

  if (oldColor == color) return;

  while (stack.isNotEmpty) {
    int i = stack.removeLast();

    if (pixels[i] != oldColor) continue;

    pixels[i] = color;

    int row = i ~/ n;
    int col = i % n;

    if (row > 0) stack.add(i - n);
    if (row < n - 1) stack.add(i + n);
    if (col > 0) stack.add(i - 1);
    if (col < n - 1) stack.add(i + 1);
  }
}
