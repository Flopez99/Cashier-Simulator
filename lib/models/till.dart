import 'quick_round.dart';

enum Mode {
  quick('Quick Play'),
  practice('Practice'),
  shift('Shift');

  const Mode(this.title);
  final String title;
}

// Each physical piece may enter a payout only once.
List<int>? payout(int amount, Map<int, int> stock) {
  if (amount < 0) return null;
  final paths = List<List<int>?>.filled(amount + 1, null);
  paths[0] = [];
  for (final value in denominations.reversed) {
    for (int k = 0; k < (stock[value] ?? 0) && (k + 1) * value <= amount; k++) {
      for (int n = amount; n >= value; n--) {
        final previous = paths[n - value];
        if (previous != null &&
            (paths[n] == null || previous.length + 1 < paths[n]!.length)) {
          paths[n] = [...previous, value];
        }
      }
    }
  }
  return paths.last;
}

class Till {
  final QuickRound run;
  final Mode mode;
  final stock = <int, int>{
    100: 18,
    500: 9,
    1000: 7,
    2000: 4,
    5000: 2,
    10000: 1,
    1: 24,
    5: 10,
    10: 15,
    25: 18,
  };
  int price = 0, tender = 0, extra = 0, optimum = 0, retries = 0, assisted = 0;
  bool hinted = false, offer = false;
  Till(this.run, this.mode) {
    if (mode != Mode.quick) deal();
  }
  int get goal => mode == Mode.shift ? 10 : 5;
  bool get shift => mode == Mode.shift;
  int left(int n) => stock[n]! - run.tray.where((v) => v == n).length;
  int get balance => stock.entries.fold(0, (s, e) => s + e.key * e.value);
  void deal() {
    extra = 0;
    hinted = false;
    offer = false;
    tender = shift ? [2000, 1000, 2000, 5000, 1000][run.sales % 5] : 2000;
    final step =
        !shift && run.sales < 2
            ? 25
            : run.sales >= (shift ? 5 : 3)
            ? 1
            : 5;
    // Keep every deal solvable even late in a depleted shift.
    for (int i = 0; ; i++) {
      final due =
          i < 12
              ? (run.random.nextInt(tender ~/ step - 1) + 1) * step
              : denominations.firstWhere(
                (n) => stock[n]! > 0 && n < tender,
                orElse: () => 0,
              );
      final solution = shift ? payout(due, stock) : null;
      if (shift && solution == null) continue;
      run.target = due;
      price = tender - due;
      optimum = solution?.length ?? minimumPieces(due);
      offer =
          shift &&
          [2, 6].contains(run.sales) &&
          due > 0 &&
          payout(due + 25, stock) != null;
      break;
    }
  }

  void acceptQuarter() {
    if (!offer) return;
    offer = false;
    extra = 25;
    run.target += 25;
    optimum = payout(run.target, stock)!.length;
  }

  String hint() {
    if (!hinted) assisted++;
    hinted = true;
    final diff = run.target - run.counted;
    if (diff <= 0) {
      return diff == 0 ? 'Ready to hand over' : 'Remove ${cash(-diff)}';
    }
    final subtotal = price + run.counted;
    final next = [5, 10, 25, 100, 500, 1000, 2000]
        .map((n) => n - subtotal % n)
        .firstWhere((v) => v <= diff, orElse: () => diff);
    return 'Add ${cash(next)} to reach ${cash(subtotal + next)}';
  }

  bool submit() {
    if (offer) return false;
    if (run.counted != run.target) {
      retries++;
      run.clean = false;
      return false;
    }
    if (shift) {
      for (final n in run.tray) {
        stock[n] = stock[n]! - 1;
      }
      stock[tender] = stock[tender]! + 1;
      if (extra > 0) stock[25] = stock[25]! + 1;
    }
    if (run.clean && run.tray.length == optimum) run.perfects++;
    run.sales++;
    run.tray.clear();
    run.clean = true;
    if (run.sales < goal) deal();
    return true;
  }
}
