import 'package:flutter/material.dart';
import '../models/till.dart';
import 'quick_play.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});
  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  int best = 0;
  bool muted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.65),
          radius: 1.15,
          colors: [Color(0xff276657), Color(0xff102e2c)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 410),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: gold,
                        size: 20,
                      ),
                      Text('  Best   $best', style: type(14, paper)),
                      const Spacer(),
                      IconButton(
                        tooltip: muted ? 'Enable sound' : 'Mute',
                        onPressed: () => setState(() => muted = !muted),
                        icon: Icon(
                          muted
                              ? Icons.volume_off_rounded
                              : Icons.volume_up_rounded,
                          color: paper,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'CASHIER',
                    style: type(
                      54,
                      paper,
                      FontWeight.w900,
                    ).copyWith(height: 1, letterSpacing: -2),
                  ),
                  Text(
                    'SIMULATOR',
                    style: type(
                      16,
                      gold,
                      FontWeight.w900,
                    ).copyWith(letterSpacing: 6),
                  ),
                  SizedBox(
                    height:
                        MediaQuery.sizeOf(context).height.clamp(560, 900) * .24,
                    child: FittedBox(
                      child: SizedBox(
                        width: 300,
                        height: 188,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            for (final side in [-1, 1])
                              Positioned(
                                top: 40,
                                left: side < 0 ? 10 : null,
                                right: side > 0 ? 10 : null,
                                child: Transform.rotate(
                                  angle: side * .45,
                                  child: Image.asset(
                                    'assets/money/bills/dollar${side < 0 ? 5 : 10}.JPG',
                                    width: 136,
                                  ),
                                ),
                              ),
                            Positioned(
                              top: 8,
                              child: Container(
                                width: 154,
                                height: 65,
                                decoration: panel(paper, 15, depth: 6),
                                padding: const EdgeInsets.all(7),
                                child: Container(
                                  decoration: panel(ink, 10),
                                  alignment: Alignment.center,
                                  child: Text(
                                    r'$12.75',
                                    style: type(32, mint, FontWeight.w900),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 68,
                              child: Container(
                                width: 200,
                                height: 70,
                                decoration: panel(
                                  const Color(0xffcfcebb),
                                  16,
                                  depth: 6,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                child: Column(
                                  children: [
                                    for (int r = 0; r < 2; r++)
                                      Expanded(
                                        child: Row(
                                          children: [
                                            for (int i = 0; i < 5; i++)
                                              Expanded(
                                                child: Container(
                                                  margin: const EdgeInsets.all(
                                                    3,
                                                  ),
                                                  decoration: panel(
                                                    i == 4 ? gold : paper,
                                                    4,
                                                    depth: 3,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 126,
                              child: Container(
                                width: 222,
                                height: 42,
                                decoration: panel(paper, 10, depth: 6),
                                child: Center(
                                  child: Container(
                                    width: 78,
                                    height: 9,
                                    decoration: panel(ink, 6),
                                  ),
                                ),
                              ),
                            ),
                            const Positioned(
                              right: 17,
                              top: 5,
                              child: Icon(
                                Icons.auto_awesome,
                                color: gold,
                                size: 34,
                              ),
                            ),
                            const Positioned(
                              left: 16,
                              bottom: 26,
                              child: Icon(
                                Icons.star_rounded,
                                color: gold,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  entry(
                    Mode.quick,
                    Icons.bolt_rounded,
                    '60 seconds  •  Build a streak',
                    gold,
                  ),
                  entry(
                    Mode.practice,
                    Icons.school_rounded,
                    '5 sales  •  Hints and no timer',
                    paper,
                  ),
                  entry(
                    Mode.shift,
                    Icons.storefront_rounded,
                    '10 sales  •  Limited cash',
                    mint,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Widget entry(Mode mode, IconData icon, String detail, Color color) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Material(
      color: color,
      elevation: 4,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => QuickPlay(
                      mode: mode,
                      muted: muted,
                      onMute: (value) => setState(() => muted = value),
                      onScore: (score) {
                        if (score > best) setState(() => best = score);
                      },
                    ),
              ),
            ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Container(
                decoration: panel(ink, 13),
                padding: const EdgeInsets.all(9),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mode.title, style: type(20, ink, FontWeight.w900)),
                    Text(detail, style: type(13, ink, FontWeight.w500)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: ink),
            ],
          ),
        ),
      ),
    ),
  );
}
