import 'dart:async';

import 'package:flutter/material.dart';

import 'canvas_painter.dart';
import 'flood_fill.dart';

enum Tool { pen, eraser, fill, picker }

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final int n = 16;

  late List<List<Color>> frames;
  int currentFrame = 0;

  List<Color> get pixels => frames[currentFrame];

  Timer? playTimer;
  final int fps = 8;

  Color selectedColor = Colors.orange;
  Tool tool = Tool.pen;

  List<List<Color>> undoStack = [];

  final List<Color> palette = [
    Colors.orange,
    Colors.cyan,
    Colors.blue,
    Colors.purple,
    Colors.green,
    Colors.black,
    Colors.indigo,
    Colors.white,
  ];

  @override
  void initState() {
    super.initState();
    frames = [blankFrame()];
  }

  @override
  void dispose() {
    playTimer?.cancel();
    super.dispose();
  }

  List<Color> blankFrame() => List.filled(n * n, Colors.white);

  void saveUndo() {
    undoStack.add(List.of(pixels));

    if (undoStack.length > 20) {
      undoStack.removeAt(0);
    }
  }

  int cellAt(Offset position, double canvasSize) {
    double cellSize = canvasSize / n;

    int col = (position.dx / cellSize).floor();
    int row = (position.dy / cellSize).floor();

    if (row < 0 || row >= n || col < 0 || col >= n) return -1;

    return row * n + col;
  }

  void onTouchStart(Offset position, double canvasSize) {
    if (playTimer != null) return;

    int index = cellAt(position, canvasSize);
    if (index == -1) return;

    if (tool == Tool.picker) {
      setState(() {
        selectedColor = pixels[index];
        tool = Tool.pen;
      });
      return;
    }

    saveUndo();

    if (tool == Tool.fill) {
      setState(() {
        floodFill(pixels, n, index, selectedColor);
      });
    } else {
      paintPixel(index);
    }
  }

  void onTouchMove(Offset position, double canvasSize) {
    if (playTimer != null) return;
    if (tool != Tool.pen && tool != Tool.eraser) return;

    int index = cellAt(position, canvasSize);
    if (index == -1) return;

    paintPixel(index);
  }

  void paintPixel(int index) {
    setState(() {
      pixels[index] = tool == Tool.eraser ? Colors.white : selectedColor;
    });
  }

  void undo() {
    if (undoStack.isEmpty) return;

    setState(() {
      frames[currentFrame] = undoStack.removeLast();
    });
  }

  void clearCanvas() {
    if (pixels.every((color) => color == Colors.white)) return;

    saveUndo();

    setState(() {
      frames[currentFrame] = blankFrame();
    });
  }

  void selectFrame(int index) {
    setState(() {
      currentFrame = index;
      undoStack.clear();
    });
  }

  void addFrame() {
    frames.add(blankFrame());
    selectFrame(frames.length - 1);
  }

  void duplicateFrame() {
    frames.add(List.of(pixels));
    selectFrame(frames.length - 1);
  }

  void deleteFrame() {
    if (frames.length == 1) return;

    frames.removeAt(currentFrame);
    selectFrame(0);
  }

  void togglePlay() {
    if (playTimer != null) {
      playTimer!.cancel();
      setState(() => playTimer = null);
      return;
    }

    selectFrame(0);

    setState(() {
      playTimer = Timer.periodic(
        Duration(milliseconds: 1000 ~/ fps),
        (_) => setState(() {
          currentFrame = (currentFrame + 1) % frames.length;
        }),
      );
    });
  }

  Widget frameThumbnail(int i) {
    return GestureDetector(
      onTap: () => selectFrame(i),
      child: Container(
        width: 48,
        height: 48,
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          border: Border.all(
            color: i == currentFrame ? const Color(0xFFFFAE1B) : Colors.grey,
            width: i == currentFrame ? 3 : 1,
          ),
        ),
        child: CustomPaint(painter: CanvasPainter(frames[i], n)),
      ),
    );
  }

  Widget toolSelectButton(String name, Tool buttonTool) {
    return toolButton(
      name,
      () => setState(() => tool = buttonTool),
      selected: tool == buttonTool,
    );
  }

  Widget toolButton(String name, VoidCallback? action,
      {bool selected = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          onPressed: action,
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? const Color(0xFFFFAE1B) : null,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            minimumSize: const Size(0, 42),
          ),
          child: Text(
            name,
            style: const TextStyle(fontSize: 10),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F2FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF292545),
        foregroundColor: Colors.white,
        title: const Text('Pixelsmith'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            double canvasSize = constraints.maxWidth - 24;

            if (canvasSize > 360) {
              canvasSize = 360;
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  GestureDetector(
                    onPanDown: (d) => onTouchStart(d.localPosition, canvasSize),
                    onPanUpdate: (d) =>
                        onTouchMove(d.localPosition, canvasSize),
                    child: SizedBox(
                      width: canvasSize,
                      height: canvasSize,
                      child: CustomPaint(
                        painter: CanvasPainter(pixels, n),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      toolSelectButton('Pen', Tool.pen),
                      toolSelectButton('Erase', Tool.eraser),
                      toolSelectButton('Fill', Tool.fill),
                      toolSelectButton('Pick', Tool.picker),
                      toolButton(
                        'Undo',
                        undoStack.isEmpty ? null : undo,
                      ),
                      toolButton('Clear', clearCanvas),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      for (final color in palette)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedColor = color;
                              if (tool == Tool.eraser || tool == Tool.picker) {
                                tool = Tool.pen;
                              }
                            });
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(
                                color: selectedColor == color
                                    ? Colors.deepPurple
                                    : Colors.grey,
                                width: selectedColor == color ? 3 : 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: [
                        for (int i = 0; i < frames.length; i++)
                          frameThumbnail(i),
                        IconButton(
                          onPressed: addFrame,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  Text('Frame ${currentFrame + 1} / ${frames.length}'),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: duplicateFrame,
                        child: const Text('Dup'),
                      ),
                      const SizedBox(width: 5),
                      OutlinedButton(
                        onPressed: deleteFrame,
                        child: const Text('Del'),
                      ),
                      const SizedBox(width: 5),
                      ElevatedButton(
                        onPressed: togglePlay,
                        child: Text(playTimer == null ? 'Play' : 'Pause'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
