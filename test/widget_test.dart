import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pixelsmith/flood_fill.dart';
import 'package:pixelsmith/main.dart';

void main() {
  testWidgets('App opens on the editor', (WidgetTester tester) async {
    await tester.pumpWidget(const PixelsmithApp());

    expect(find.text('Pixelsmith'), findsOneWidget);
    expect(find.text('Pen'), findsOneWidget);
  });

  testWidgets('Add, duplicate and delete frames', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PixelsmithApp());
    expect(find.text('Frame 1 / 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Frame 2 / 2'), findsOneWidget);

    await tester.tap(find.text('Dup'));
    await tester.pump();
    expect(find.text('Frame 3 / 3'), findsOneWidget);

    await tester.tap(find.text('Del'));
    await tester.pump();
    expect(find.text('Frame 1 / 2'), findsOneWidget);
  });

  test('Flood fill stops at a wall of another color', () {
    const w = Colors.white;
    const b = Colors.black;
    const r = Colors.red;
    final pixels = <Color>[w, b, w, w, b, w, w, b, w];

    floodFill(pixels, 3, 0, r);

    expect(pixels, [r, b, w, r, b, w, r, b, w]);
  });
}
