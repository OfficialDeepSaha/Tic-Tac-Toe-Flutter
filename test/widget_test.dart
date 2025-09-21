// This is a basic Flutter widget test for Tic Tac Toe game.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tic_tac_toe/main.dart';

void main() {
  testWidgets('Tic Tac Toe game loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TicTacToeApp());

    // Verify that the app title is displayed.
    expect(find.text('Tic Tac Toe'), findsOneWidget);

    // Verify that the current player display is shown.
    expect(find.text('Player X\'s Turn'), findsOneWidget);

    // Verify that the score board is displayed.
    expect(find.text('X Wins'), findsOneWidget);
    expect(find.text('O Wins'), findsOneWidget);
    expect(find.text('Draws'), findsOneWidget);

    // Verify that the New Game button is present.
    expect(find.text('New Game'), findsOneWidget);

    // Verify that the Reset Stats button is present.
    expect(find.text('Reset Stats'), findsOneWidget);
  });

  testWidgets('Game board interaction test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TicTacToeApp());

    // Find the first grid cell and tap it.
    final firstCell = find.byType(GestureDetector).first;
    await tester.tap(firstCell);
    await tester.pump();

    // Verify that the current player changes to O after X makes a move.
    expect(find.text('Player O\'s Turn'), findsOneWidget);
  });
}
