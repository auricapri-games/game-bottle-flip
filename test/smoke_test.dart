import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_bottle_flip/main.dart';

void main() {
  testWidgets('app boots without crashing', (tester) async {
    await tester.pumpWidget(const GameBottleFlipApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
