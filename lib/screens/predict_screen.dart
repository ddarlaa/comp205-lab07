import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../ml/features.dart';
import '../ml/logistic_model.dart';

/// The prediction screen. Given - it uses your code from Parts 1 and 2.
/// Demo: 8 recorded windows from assets/demo_windows.json. Live: the phone's accelerometer.
class PredictScreen extends StatefulWidget {
  const PredictScreen({super.key});

  @override
  State<PredictScreen> createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  LogisticModel? _model;
  List<Map<String, dynamic>> _demo = [];
  int _demoIndex = 0;
  Prediction? _prediction;
  String? _truth;
  String? _error;
  StreamSubscription<AccelerometerEvent>? _live;
  final List<Acc> _buffer = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final model = LogisticModel.fromJson(
          jsonDecode(await rootBundle.loadString('assets/model.json')) as Map<String, dynamic>);
      final demo = (jsonDecode(await rootBundle.loadString('assets/demo_windows.json')) as List)
          .cast<Map<String, dynamic>>();
      setState(() {
        _model = model;
        _demo = demo;
      });
      _showDemo(0);
    } catch (e) {
      setState(() => _error = 'Could not load the model: $e');
    }
  }

  void _showDemo(int i) {
    final w = _demo[i];
    final ax = (w['ax'] as List).cast<num>(), ay = (w['ay'] as List).cast<num>(), az = (w['az'] as List).cast<num>();
    final window = [for (var k = 0; k < ax.length; k++) Acc(ax[k].toDouble(), ay[k].toDouble(), az[k].toDouble())];
    setState(() {
      _demoIndex = i;
      _truth = w['activity'] as String;
      _prediction = _model!.predict(windowFeatures(window));
    });
  }

  void _toggleLive() {
    if (_live != null) {
      _live!.cancel();
      setState(() => _live = null);
      return;
    }
    _buffer.clear();
    setState(() {
      _truth = null;
      _live = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval).listen((e) {
        _buffer.add(Acc(e.x, e.y, e.z));
        if (_buffer.length == windowSize) {
          final p = _model!.predict(windowFeatures(_buffer));
          _buffer.removeRange(0, windowSize ~/ 2); // a new prediction every second
          if (mounted) setState(() => _prediction = p);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = _prediction;
    return Scaffold(
      appBar: AppBar(title: const Text('Activity Predictor')),
      body: _error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
          : _model == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(p?.label ?? '…', style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
                    if (_truth != null) Text('true label: $_truth', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    if (p != null)
                      for (final entry in p.probabilities.entries)
                        ListTile(
                          title: Text(entry.key),
                          subtitle: LinearProgressIndicator(value: entry.value),
                          trailing: Text('${(entry.value * 100).toStringAsFixed(0)} %'),
                        ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          onPressed: _live != null ? null : () => _showDemo((_demoIndex + 1) % _demo.length),
                          child: const Text('Next demo window'),
                        ),
                        FilledButton(onPressed: _toggleLive, child: Text(_live != null ? 'Stop live' : 'Live')),
                      ],
                    ),
                  ],
                ),
    );
  }
}
