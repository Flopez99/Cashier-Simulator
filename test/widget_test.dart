import 'package:cashier_simulator/models/till.dart';
import 'package:cashier_simulator/main.dart';
import 'package:cashier_simulator/models/quick_round.dart';
import 'package:cashier_simulator/components/cashier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Exact change advances instantly and rewards efficient streaks', () {
    final r = QuickRound();
    for (int i = 1; i <= 10; i++) {
      r.target = 637;
      for (final n in [500, 100, 25, 10, 1, 1]) {
        r.add(n);
      }
      expect(r.sales, i);
      expect(r.tray, isEmpty);
      expect(r.target, isNot(637));
      expect(
        r.multiplier,
        i >= 10
            ? 3
            : i >= 5
            ? 2
            : 1,
      );
    }
    expect(r.score, 2550);
    expect(r.seconds, 80);
    r.target = 10;
    r.add(5);
    r.add(5);
    expect(r.streak, 0);
    expect(r.score, 2650);
    r.target = 5;
    r.add(10);
    r.tray.clear();
    r.add(5);
    expect(r.score, 2750);
  });
  for (final size in [const Size(360, 640), const Size(1440, 900)]) {
    testWidgets('Quick Play fits $size and restarts', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      await tester.tap(find.text('Quick Play'));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNWidgets(10));
      expect(find.text('Clear').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Mute'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey(1)));
      await tester.pump();
      expect(find.text(r'$0.01'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pump();
      expect(find.text(r'$0.00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 60));
      await tester.tap(find.text('Play again'));
      await tester.pump();
      expect(find.text('60s'), findsOneWidget);
    });
  }
  test('Limited drawer handles non-greedy payouts and reconciles', () {
    expect(payout(30, {25: 1, 10: 3, 1: 4}), [10, 10, 10]);
    final r = QuickRound(), t = Till(r, Mode.shift);
    final balance = t.balance;
    expect(t.submit(), isFalse);
    expect(t.balance, balance);
    for (int i = 0; i < 10; i++) {
      if (t.offer) {
        expect(t.submit(), isFalse);
        t.acceptQuarter();
      }
      final before = t.balance, price = t.price;
      r.tray.addAll(payout(r.target, t.stock)!);
      expect(t.submit(), isTrue);
      expect(t.balance, before + price);
    }
    expect(r.sales, 10);
  });
  for (final title in ['Practice', 'Shift']) {
    testWidgets('Open $title and try a sale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MyApp());
      await tester.ensureVisible(find.text(title));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      if (title == 'Practice') {
        await tester.tap(find.text('Hint'));
        await tester.pump();
      }
      await tester.tap(find.text('Hand over'));
      await tester.pump();
      expect(find.textContaining('Too little'), findsOneWidget);
    });
  }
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
