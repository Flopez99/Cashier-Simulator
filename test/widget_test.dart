import 'package:cashier_simulator/main.dart';
import 'package:cashier_simulator/components/cashier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Play opens game modes', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(find.text('Easy'), findsOneWidget);
  });
  testWidgets('Fresh drawer restores spent bills', (tester) async {
    double total = 0;
    Widget drawer(int id) => MaterialApp(
      home: Scaffold(
        body: Cashier(
          key: ValueKey(id),
          handleMoneyPress: (amount) => total += amount,
        ),
      ),
    );
    await tester.pumpWidget(drawer(0));
    await tester.tap(find.byType(Image).first);
    await tester.pump();
    expect(total, 1);
    expect(find.text('9'), findsOneWidget);
    await tester.pumpWidget(drawer(1));
    expect(find.text('10'), findsNWidgets(10));
  });
}
