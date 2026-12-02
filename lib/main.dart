import 'package:flutter/material.dart';

import 'screens/predict_screen.dart';

void main() => runApp(const ActivityPredictorApp());

class ActivityPredictorApp extends StatelessWidget {
  const ActivityPredictorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Activity Predictor',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const PredictScreen(),
    );
  }
}
