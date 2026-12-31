import 'dart:math';

const denominations = [100, 500, 1000, 2000, 5000, 10000, 1, 5, 10, 25];
String cash(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

int minimumPieces(int cents) {
  // US denominations, with an unlimited drawer in Quick Play.
  var count = 0;
  for (final value in const [10000, 5000, 2000, 1000, 500, 100, 25, 10, 5, 1]) {
    count += cents ~/ value;
    cents %= value;
  }
  return count;
}

class QuickRound {
  final Random random;
  QuickRound({Random? random}) : random = random ?? Random() {
    next();
  }
  int score = 0,
      seconds = 60,
      sales = 0,
      streak = 0,
      best = 0,
      perfects = 0,
      target = 0;
  bool clean = true;
  final tray = <int>[];
  int get counted => tray.fold(0, (a, b) => a + b);
  int get multiplier =>
      streak >= 10
          ? 3
          : streak >= 5
          ? 2
          : 1;
  void next() {
    final step =
        sales < 3
            ? 25
            : sales < 6
            ? 5
            : 1;
    final limit =
        sales < 3
            ? 2000
            : sales < 6
            ? 5000
            : sales < 10
            ? 10000
            : 20000;
    final old = target;
    do {
      target = (1 + random.nextInt(limit ~/ step - 1)) * step;
    } while (target == old);
    tray.clear();
    clean = true;
  }

  String add(int cents) {
    tray.add(cents);
    if (counted > target) {
      clean = false;
      streak = 0;
      return 'Over by ${cash(counted - target)} · Undo';
    }
    if (counted != target) return '';
    final perfect = clean && tray.length == minimumPieces(target);
    streak = perfect ? streak + 1 : 0;
    best = max(best, streak);
    if (perfect) perfects++;
    final points = (perfect ? 150 : 100) * multiplier;
    score += points;
    sales++;
    seconds += 2;
    next();
    return '${perfect ? "Perfect" : "Correct"}  +$points   ·   +2s';
  }
}
