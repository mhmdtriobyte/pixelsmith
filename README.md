# Pixelsmith

An offline pixel-art sprite editor with frame animation, built in Flutter.
No database, no backend, works offline.

**Author:** Mohammad Issa (ID: 42330160)

## Features
- Pen, eraser, fill bucket, color picker, undo and clear
- Fixed palette of 8 colors, 16x16 canvas
- Frames: add, duplicate, delete, play at 8 frames per second

## Files
| File | What it does |
|---|---|
| `lib/main.dart` | Starts the app |
| `lib/editor_screen.dart` | Screen layout, tools, frames and playback |
| `lib/canvas_painter.dart` | Draws the pixel grid |
| `lib/flood_fill.dart` | Fill bucket |

## Run it
```
flutter pub get
flutter run
flutter test
```

Repository: https://github.com/mhmdtriobyte/pixelsmith

APK download: https://github.com/mhmdtriobyte/pixelsmith/releases/tag/apk
