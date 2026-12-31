import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/quick_round.dart';
import '../models/till.dart';

const ink = Color(0xff182e2d),
    mint = Color(0xffa9f6c8),
    gold = Color(0xffffc858),
    paper = Color(0xfffaf6e9);
TextStyle type(
  double size,
  Color color, [
  FontWeight weight = FontWeight.w700,
]) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  fontFeatures: const [FontFeature.tabularFigures()],
);
BoxDecoration panel(Color color, double radius, {double depth = 0}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow:
          depth == 0
              ? null
              : [BoxShadow(color: Colors.black38, offset: Offset(0, depth))],
    );

class QuickPlay extends StatefulWidget {
  final Mode mode;
  final bool muted;
  final ValueChanged<bool>? onMute;
  final ValueChanged<int>? onScore;
  const QuickPlay({
    super.key,
    this.mode = Mode.quick,
    this.muted = false,
    this.onMute,
    this.onScore,
  });
  @override
  State<QuickPlay> createState() => _QuickPlayState();
}

class _QuickPlayState extends State<QuickPlay> with WidgetsBindingObserver {
  var round = QuickRound();
  Timer? clock, notice;
  bool paused = false, muted = false, started = false;
  String message = '';
  final sounds = <String, AudioPlayer>{};
  late Till till;
  bool get quick => widget.mode == Mode.quick;
  bool get finished => quick ? round.seconds == 0 : round.sales == till.goal;
  bool celebrating = false;
  void reward(bool perfect) {
    notice?.cancel();
    celebrating = perfect;
    sound(
      perfect
          ? 'ping${round.streak == 5 || round.streak == 10 ? 3 : min(2, round.streak ~/ 2)}'
          : 'cashier',
    );
    notice = Timer(const Duration(milliseconds: 950), () {
      if (mounted) {
        setState(() {
          celebrating = false;
          message = '';
        });
      }
    });
  }

  void handOver() {
    if (finished || till.offer) return;
    final before = round.perfects;
    setState(() {
      if (!till.submit()) {
        notice?.cancel();
        celebrating = false;
        message =
            round.counted > round.target
                ? 'Too much · Try again'
                : 'Too little · Try again';
        return;
      }
      final perfect = round.perfects > before;
      message = perfect ? 'Perfect!' : 'Correct!';
      reward(perfect);
    });
  }

  @override
  void initState() {
    super.initState();
    muted = widget.muted;
    till = Till(round, widget.mode);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && started && !finished) {
      setState(() => paused = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    clock?.cancel();
    notice?.cancel();
    for (final p in sounds.values) {
      p.dispose();
    }
    super.dispose();
  }

  final busy = <String>{};
  Future<void> sound(String name) async {
    if (muted) return;
    final key = busy.contains(name) ? '$name-alt' : name;
    if (!busy.add(key)) return;
    try {
      final cached = sounds[key];
      final p = cached ?? AudioPlayer();
      if (cached == null) {
        sounds[key] = p;
        await p.setReleaseMode(ReleaseMode.stop);
        await p.setVolume(.6);
        await p.setSource(
          AssetSource(
            name.startsWith('ping') ? 'rewards/$name.wav' : 'sounds/$name.mp3',
          ),
        );
      } else {
        await p.stop();
      }
      if (mounted && !muted) await p.resume();
    } catch (e) {
      if (mounted) {
        await sounds.remove(key)?.dispose();
        debugPrint('Sound unavailable: $e');
      }
    } finally {
      busy.remove(key);
    }
  }

  void tick(Timer timer) {
    if (paused) return;
    setState(() => round.seconds--);
    if (finished) timer.cancel();
  }

  void tap(int cents) {
    if (paused || finished) return;
    if (!quick) {
      if (till.shift && till.left(cents) <= 0) return;
      setState(() {
        started = true;
        round.tray.add(cents);
        if (!celebrating) message = '';
      });
      sound(cents >= 100 ? 'cash_selected' : 'coin_selected');
      return;
    }
    clock ??= Timer.periodic(const Duration(seconds: 1), tick);
    setState(() {
      started = true;
      final response = round.add(cents);
      if (round.tray.isEmpty) {
        message = response;
        reward(round.streak > 0);
        widget.onScore?.call(round.score);
      } else {
        if (response.isNotEmpty) {
          notice?.cancel();
          celebrating = false;
          message = response;
        } else if (!celebrating) {
          message = '';
        }
        sound(cents >= 100 ? 'cash_selected' : 'coin_selected');
      }
    });
  }

  void undo(bool all) {
    notice?.cancel();
    celebrating = false;
    setState(() {
      if (all) {
        round.tray.clear();
      } else {
        round.tray.removeLast();
      }
      message =
          quick && round.counted > round.target
              ? 'Over by ${cash(round.counted - round.target)}'
              : '';
    });
    sound('reset');
  }

  void reset() {
    clock?.cancel();
    clock = null;
    notice?.cancel();
    setState(() {
      round = QuickRound();
      till = Till(round, widget.mode);
      celebrating = false;
      paused = false;
      started = false;
      message = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff285d55), Color(0xff102f30)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final height = box.maxHeight.clamp(580.0, 850.0);
              final width = min(box.maxWidth, min(508.0, height * .63));
              return Center(
                child: SingleChildScrollView(
                  child: Container(
                    width: width,
                    height: height,
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    decoration: panel(
                      const Color(0xffe7e5d9),
                      box.maxWidth > width ? 26 : 0,
                      depth: 5,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Main menu',
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            Expanded(
                              child: Text(
                                widget.mode.title,
                                style: type(20, ink, FontWeight.w900),
                              ),
                            ),
                            IconButton(
                              tooltip: muted ? 'Enable sound' : 'Mute',
                              onPressed: () {
                                setState(() => muted = !muted);
                                widget.onMute?.call(muted);
                                for (final p in sounds.values) {
                                  p.stop();
                                }
                              },
                              icon: Icon(
                                muted
                                    ? Icons.volume_off_rounded
                                    : Icons.volume_up_rounded,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Pause and options',
                              onPressed:
                                  finished
                                      ? null
                                      : () => setState(() => paused = !paused),
                              icon: Icon(
                                paused
                                    ? Icons.play_arrow_rounded
                                    : Icons.pause_rounded,
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child:
                              paused || finished ? summary() : register(height),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget summary() => Container(
    decoration: panel(ink, 18),
    padding: const EdgeInsets.all(20),
    child: Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              finished
                  ? Icons.emoji_events_rounded
                  : Icons.pause_circle_outline,
              color: gold,
              size: 56,
            ),
            Text(
              finished ? (quick ? 'Time’s up' : 'Complete!') : 'Paused',
              style: type(26, paper),
            ),
            if (quick) Text('${round.score} pts', style: type(38, mint)),
            const SizedBox(height: 14),
            Text(
              '${round.sales} sales   ·   ${round.perfects} perfect',
              style: type(16, paper),
            ),
            Text(
              quick
                  ? 'Best streak  ${round.best}'
                  : '${till.retries} retries  ·  ${till.shift ? "Drawer ${cash(till.balance)}" : "Hints on ${till.assisted} sales"}',
              style: type(16, paper),
            ),
            const SizedBox(height: 20),
            Text(
              quick
                  ? 'Five perfect sales earn 2× points. Ten earn 3×.'
                  : till.shift
                  ? 'Return exact change using the available cash.'
                  : 'Count up from the price to the payment.',
              style: type(14, mint),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: ink,
              ),
              onPressed:
                  finished ? reset : () => setState(() => paused = false),
              child: Text(finished ? 'Play again' : 'Resume'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Main menu', style: type(15, paper)),
            ),
          ],
        ),
      ),
    ),
  );
  Widget register(double height) {
    final over = quick && round.counted > round.target;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: panel(ink, 16, depth: 3),
          child: Column(
            children: [
              if (!quick)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${round.sales + 1}/${till.goal}',
                      style: type(14, gold),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            Text(
                              'Total ${cash(till.price)}',
                              style: type(15, paper),
                            ),
                            const SizedBox(width: 20),
                            Text(
                              'Paid ${cash(till.tender + till.extra)}',
                              style: type(15, mint),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: round.seconds <= 10 ? gold : paper,
                    ),
                    Text(
                      '${round.seconds}s',
                      style: type(16, round.seconds <= 10 ? gold : paper),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${round.score} pts',
                          style: type(17, paper),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: gold,
                      size: 19,
                    ),
                    Text(
                      '${round.streak} · ${round.multiplier}×',
                      style: type(15, gold),
                    ),
                  ],
                ),
              if (quick)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: List.generate(
                      5,
                      (i) => Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 4,
                          decoration: panel(
                            i <
                                    (round.streak >= 10
                                        ? 5
                                        : round.streak % 5 == 0 &&
                                            round.streak > 0
                                        ? 5
                                        : round.streak % 5)
                                ? gold
                                : Colors.white24,
                            3,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                const Divider(color: Colors.white24, height: 18),
              Row(
                children: [
                  if (till.shift)
                    Expanded(
                      flex: 55,
                      child: Text('Make change', style: type(18, mint)),
                    )
                  else
                    readout('CHANGE DUE', round.target, mint, true, height),
                  const SizedBox(width: 10),
                  readout(
                    'COUNTED',
                    round.counted,
                    over ? const Color(0xffff987e) : paper,
                    false,
                    height,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: quick ? 40 : 48, child: feedbackBar(over)),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: panel(const Color(0xff293d3e), 16, depth: 4),
            child: Column(
              children: [
                for (int i = 0; i < 6; i += 2) ...[
                  Expanded(
                    child: Row(
                      children: [
                        slot(i),
                        const SizedBox(width: 8),
                        slot(i + 1),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: Row(
                    children: [
                      for (int i = 6; i < 10; i++) ...[
                        if (i != 6) const SizedBox(width: 6),
                        slot(i),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (!quick) ...[
              IconButton(
                tooltip: 'Undo',
                onPressed: round.tray.isEmpty ? null : () => undo(false),
                icon: const Icon(Icons.undo_rounded),
              ),
              IconButton(
                tooltip: 'Clear',
                onPressed: round.tray.isEmpty ? null : () => undo(true),
                icon: const Icon(Icons.backspace_outlined),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: till.offer ? null : handOver,
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    minimumSize: const Size(0, 48),
                  ),
                  child: const Text('Hand over'),
                ),
              ),
            ] else ...[
              action('Undo', Icons.undo_rounded, false),
              const SizedBox(width: 10),
              action('Clear', Icons.backspace_outlined, true),
            ],
          ],
        ),
      ],
    );
  }

  Widget feedbackBar(bool over) {
    if (till.offer) {
      return TextButton.icon(
        onPressed:
            () => setState(() {
              till.acceptQuarter();
              message = 'Payment updated';
            }),
        icon: const Icon(Icons.add_circle),
        label: const Text('“I have a quarter!”  Accept 25¢'),
      );
    }
    if (celebrating) {
      return TweenAnimationBuilder<double>(
        key: ValueKey(round.sales),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        builder: (context, t, child) {
          final wave =
              MediaQuery.disableAnimationsOf(context) ? 0.0 : sin(t * pi);
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final side in [-1, 1])
                for (int i = 0; i < 3; i++)
                  Transform.translate(
                    offset: Offset(
                      side * (96 + wave * 18 + i * 9),
                      (i - 1) * wave * 13,
                    ),
                    child: Transform.rotate(
                      angle: side * t * 3,
                      child: Icon(
                        Icons.star_rounded,
                        color: const Color(0xffb66900),
                        size: wave * 14,
                      ),
                    ),
                  ),
              Transform.scale(scale: 1 + .08 * wave, child: child),
            ],
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: panel(gold, 16),
          child: Text(
            quick && [5, 10].contains(round.streak)
                ? '${round.multiplier}× streak!  $message'
                : message,
            style: type(14, ink),
          ),
        ),
      );
    }
    final text =
        message.isNotEmpty
            ? message
            : quick
            ? (!started
                ? 'Tap money to start  •  60 seconds'
                : 'Fewest pieces wins a perfect')
            : till.shift
            ? 'Numbers show stock left'
            : 'Count up to ${cash(till.tender)}';
    return Row(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: type(14, over ? Colors.red.shade900 : ink),
              ),
            ),
          ),
        ),
        if (widget.mode == Mode.practice)
          TextButton(
            onPressed: () {
              notice?.cancel();
              setState(() => message = till.hint());
            },
            child: const Text('Hint'),
          ),
      ],
    );
  }

  Widget readout(
    String label,
    int cents,
    Color color,
    bool left,
    double height,
  ) => Expanded(
    flex: left ? 55 : 45,
    child: Column(
      crossAxisAlignment:
          left ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: type(11, const Color(0xffb4c9c3)).copyWith(letterSpacing: 1.4),
        ),
        SizedBox(
          height: height * .072,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              cash(cents),
              style: type(height * (left ? .058 : .044), color),
            ),
          ),
        ),
      ],
    ),
  );
  Widget action(String label, IconData icon, bool clear) => Expanded(
    child: SizedBox(
      height: 48,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: clear ? paper : gold,
          disabledBackgroundColor: paper,
          foregroundColor: ink,
          disabledForegroundColor: Colors.black45,
        ),
        onPressed: round.tray.isEmpty ? null : () => undo(clear),
        icon: Icon(icon, size: 20),
        label: Text(label),
      ),
    ),
  );
  Widget slot(int i) {
    final n = denominations[i];
    final bill = i < 6;
    final path = bill ? 'bills/dollar${n ~/ 100}' : 'coins/coin$n';
    final count = round.tray.where((v) => v == n).length;
    return Expanded(
      child: MoneyKey(
        key: ValueKey(n),
        label:
            till.shift
                ? '${bill ? cash(n).split(".").first : "$n¢"} · ${till.left(n)}'
                : bill
                ? '\$${n ~/ 100}'
                : '$n¢',
        path: path,
        count: till.shift ? (till.left(n) == 0 ? -1 : 0) : count,
        scale: bill ? 1 : const [.76, .86, .71, 1.0][i - 6],
        coin: !bill,
        onTap: () => tap(n),
      ),
    );
  }
}

class MoneyKey extends StatefulWidget {
  final String label, path;
  final int count;
  final double scale;
  final bool coin;
  final VoidCallback onTap;
  const MoneyKey({
    super.key,
    required this.label,
    required this.path,
    required this.count,
    required this.scale,
    required this.coin,
    required this.onTap,
  });
  @override
  State<MoneyKey> createState() => _MoneyKeyState();
}

class _MoneyKeyState extends State<MoneyKey> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final selected = widget.count > 0;
    final image = Image.asset(
      'assets/money/${widget.path}.JPG',
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    return Semantics(
      button: true,
      child: AnimatedScale(
        scale: down ? .95 : 1,
        duration: const Duration(milliseconds: 65),
        child: Material(
          color:
              widget.count < 0
                  ? Colors.grey
                  : selected
                  ? const Color(0xffd2edcf)
                  : paper,
          borderRadius: BorderRadius.circular(9),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onHighlightChanged: (v) => setState(() => down = v),
            onTap: widget.count < 0 ? null : widget.onTap,
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Center(
                      child:
                          widget.coin
                              ? FractionallySizedBox(
                                widthFactor: widget.scale,
                                heightFactor: widget.scale,
                                child: Center(
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipOval(child: image),
                                  ),
                                ),
                              )
                              : image,
                    ),
                  ),
                ),
                Container(
                  height: 21,
                  color:
                      selected
                          ? const Color(0xffafdfb9)
                          : const Color(0xffe4e1d3),
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(widget.label, style: type(14, ink)),
                        if (selected)
                          Text(
                            ' ×${widget.count}',
                            style: type(13, const Color(0xff16634e)),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
