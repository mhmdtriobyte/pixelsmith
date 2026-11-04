# Pixelsmith

Offline pixel-art sprite editor with frame animation, built with Flutter.
No database, no backend, works fully offline.

**Author:** Mohammad Issa (ID: 42330160)

## Features
- Pen, eraser, fill bucket and color picker
- Fixed color palette, 16x16 or 32x32 canvas
- Undo and clear
- Simple animation: add, duplicate and delete frames, play at an adjustable FPS
- Export as PNG (current frame) or sprite sheet (all frames)
- Save and load projects as `.json` files

## Tech stack
- Flutter and Dart
- `CustomPainter` for the pixel canvas
- `dart:ui` for PNG export
- `dart:convert` for JSON save and load

## Project structure
```
lib/
  main.dart             app entry and screens
  canvas_painter.dart   pixel grid drawing
  tools.dart            pen, eraser, fill, picker, undo
  frames.dart           frame list and playback
  export.dart           PNG, sprite sheet, JSON save/load
  widgets/              UI components
```

## Run it
```
flutter pub get
flutter run
```

## Status
Course project, in progress.