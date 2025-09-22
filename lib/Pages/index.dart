import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:peeep/Components/c_number_picker.dart';

class Index extends StatefulWidget {
  const Index({super.key});

  @override
  State<Index> createState() => _IndexState();
}

class _IndexState extends State<Index> {
  final AudioPlayer player = AudioPlayer(handleAudioSessionActivation: false);
  double _volume = 1.0;
  double _workoutTime = 5;
  double _pauseTime = 5;

  double _timeRun = 0;
  String _showText = "Workout";
  Timer? _timer;
  bool _isRunning = false;
  bool _repeate = false;

  double _repeateNumber = 0;

  Future<void> playsound(String url) async {
    try {
      await player.stop();
      await player.setAsset('assets/sounds/$url');
      await player.play();
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  void startTimer() async {
    setState(() {
      _isRunning = true;
      _showText = "Start in:";
      _timeRun = 4;
    });
    await Future.delayed(const Duration(seconds: 1));
    playsound("start_piep.mp3");
    setState(() {
      _timeRun = 3;
    });
    await Future.delayed(const Duration(seconds: 1));
    playsound("start_piep.mp3");
    setState(() {
      _timeRun = 2;
    });
    await Future.delayed(const Duration(seconds: 1));
    playsound("start_piep.mp3");
    setState(() {
      _timeRun = 1;
    });
    await Future.delayed(const Duration(seconds: 1));
    playsound("end.mp3");
    setState(() {
      _timeRun = 0;
    });
    workoutTimer();
  }

  void workoutTimer() {
    _timer?.cancel();
    _timeRun = _workoutTime;
    _showText = "Workout";

    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() {
        _timeRun--;
      });
      if (_timeRun == 0) {
        playsound("start.mp3");
      }
      if (_timeRun < 0) {
        timer.cancel();
        pauseTimer();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _timeRun = _pauseTime;
    _showText = "Pause";

    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() {
        _timeRun--;
      });
      if (_timeRun == 0) {
        playsound("end.mp3");
      }
      if (_timeRun < 0) {
        timer.cancel();

        if (_repeate || _repeateNumber > 1) {
          setState(() {
            if (_repeateNumber > 1) {
              _repeateNumber--;
            }
          });
          workoutTimer();
        } else {
          setState(() {
            _isRunning = false;
          });
        }
      }
      if (_timeRun <= 3 && _timeRun > 0) {
        playsound("start_piep.mp3");
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _isRunning
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showText,
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        _timeRun.toStringAsFixed(0),
                        style: const TextStyle(fontSize: 48),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          const Text("Workout:"),
                          CNumberPicker(
                            value: _workoutTime,
                            step: 1,
                            onChanged: (value) {
                              setState(() {
                                _workoutTime = value;
                              });
                            },
                            vertical: true,
                            width: 200,
                            height: 100,
                            additonalItemsOnEachSide: 2,
                            showDezimal: 0,
                          ),
                        ],
                      ),
                      const SizedBox(
                        width: 20,
                      ),
                      Column(
                        children: [
                          const Text("Pause:"),
                          CNumberPicker(
                            value: _pauseTime,
                            step: 1,
                            onChanged: (value) {
                              setState(() {
                                _pauseTime = value;
                              });
                            },
                            vertical: true,
                            width: 200,
                            height: 100,
                            additonalItemsOnEachSide: 2,
                            showDezimal: 0,
                          ),
                        ],
                      ),
                    ],
                  ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: TextButton(
                        onPressed: () {
                          startTimer();
                        },
                        child: const Text("Start"),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _timer?.cancel();
                            _repeate = false;
                            _isRunning = false;
                          });
                        },
                        child: const Text("Ende"),
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text("Endless"),
                    Switch(
                        value: _repeate,
                        onChanged: (value) {
                          setState(() {
                            _repeate = value;
                          });
                        })
                  ],
                ),
                _isRunning
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          _repeateNumber.toStringAsFixed(0),
                          style: const TextStyle(fontSize: 30),
                        ),
                      )
                    : CNumberPicker(
                        value: _repeateNumber,
                        step: 1,
                        onChanged: (value) {
                          setState(() {
                            _repeateNumber = value;
                          });
                        },
                        vertical: true,
                        showDezimal: 0,
                        width: 100,
                      ),
              ],
            ),
            Slider(
              value: _volume,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              label: "${(_volume * 100).toStringAsFixed(0)}%",
              onChanged: (value) {
                setState(() {
                  _volume = value;
                  player.setVolume(value);
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
