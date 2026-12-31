import 'dart:async';
import 'dart:math';
import 'package:cashier_simulator/screens/game_over_screen.dart';
import 'package:cashier_simulator/components/cashier.dart';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final player = AudioPlayer();

  int _counter = 0;
  int _change = Random().nextInt(1999) + 1;
  int _drawer = 0;
  String dollars(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
  Timer? _timer;
  int _seconds = 40;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _seconds--);
      if (_seconds == 0) {
        timer.cancel();
        if (ModalRoute.of(context)?.isCurrent != true) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => GameOverScreen(score: _score)),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Always cancel timers when the widget is disposed
    player.dispose();
    super.dispose();
  }

  void _restartCount() {
    setState(() {
      _drawer++;
      _counter = 0;
      player.play(AssetSource('sounds/reset.mp3'), volume: .3);
    });
  }

  void _incrementCounter(double amount) {
    final cents = (amount * 100).round();
    setState(() {
      _counter += cents;
      if (_counter == _change) {
        player.play(AssetSource('sounds/cashier.mp3'));
        _score++;
        _change = Random().nextInt(1999) + 1;
        _counter = 0;
        _drawer++;
        _seconds += 10;
      } else {
        player.play(
          AssetSource(
            cents >= 100
                ? 'sounds/cash_selected.mp3'
                : 'sounds/coin_selected.mp3',
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Theme.of(context).colorScheme.inversePrimary, //Change color here!
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Top row: Time and Score
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Time: ${_seconds}s',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      'Score: $_score',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text('Total: ${dollars(2000 - _change)}    Paid: \$20.00'),
                Text(
                  'Change due: ${dollars(_change)}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text('Counted: ${dollars(_counter)}'),
                Text(
                  _counter > _change
                      ? 'Over by ${dollars(_counter - _change)}. Clear and try again.'
                      : 'Still to give: ${dollars(_change - _counter)}',
                ),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _restartCount,
                  child: const Text('Clear'),
                ),

                const SizedBox(height: 20),

                // Cashier widget
                Cashier(
                  key: ValueKey(_drawer),
                  handleMoneyPress: _incrementCounter,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
