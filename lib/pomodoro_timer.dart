import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class PomodoroTimer extends StatefulWidget {
  const PomodoroTimer({super.key});

  @override
  State<PomodoroTimer> createState() => _PomodoroTimerState();
}

class _PomodoroTimerState extends State<PomodoroTimer> {
  bool isRunning = false;
  int workDuration = 25 * 60; // 1500 seconds = 25 minutes
  int breakDuration = 5 * 60; // 300 seconds = 5 minutes
  int currentDuration = 25 * 60; // 1500 seconds = 25 minutes Initial duration

  final AudioPlayer audioPlayer = AudioPlayer();
  final String soundPath = 'bell.mp3';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pomodoro Timer')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            CircularPercentIndicator(
              radius: 200.0,
              lineWidth: 10.0,
              percent: 1 - (currentDuration / workDuration),
              center: Text(
                formatDuration(currentDuration),
                style: TextStyle(fontSize: 24.0),
              ),
              progressColor: Colors.blue,
            ),
            SizedBox(height: 20.0),
            ElevatedButton(
              onPressed: () {
                if (isRunning) {
                  resetTimer();
                } else {
                  startTimer();
                }
              },
              child: Text(isRunning ? 'Reset' : 'Start'),
            ),
          ],
        ),
      ),
    );
  }

  void startTimer() {
    setState(() {
      isRunning = true;
    });

    const oneSec = Duration(seconds: 1);
    Timer.periodic(oneSec, (Timer timer) {
      if (currentDuration < 1) {
        playSound();
        if (isWorkTime()) {
          currentDuration = breakDuration;
        } else {
          currentDuration = workDuration;
        }
        timer.cancel();
        startTimer();
      } else {
        setState(() {
          currentDuration -= 1;
        });
      }
    });
  }

  void resetTimer() {
    setState(() {
      isRunning = false;
      currentDuration = workDuration;
    });
  }

  bool isWorkTime() {
    return currentDuration == breakDuration;
  }

  String formatDuration(int durationInSeconds) {
    int minutes = durationInSeconds ~/ 60;
    int seconds = durationInSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Future<void> playSound() async {
    try {
      await audioPlayer.play(AssetSource(soundPath));
    } catch (e) {
      // failure or handle error
      if (kDebugMode) {
        print(e);
      }
    }
  }
}
