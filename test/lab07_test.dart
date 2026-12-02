// Lab 7 (Part B) - provided tests. Do not change this file: the TAs grade with the original.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_activity_predictor/ml/features.dart';
import 'package:lab07_activity_predictor/ml/logistic_model.dart';

List<Map<String, dynamic>> fixtureWindows() =>
    (jsonDecode(File('test/fixtures/windows.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();

List<Acc> toAcc(Map<String, dynamic> w) {
  final ax = (w['ax'] as List).cast<num>(), ay = (w['ay'] as List).cast<num>(), az = (w['az'] as List).cast<num>();
  return [for (var i = 0; i < ax.length; i++) Acc(ax[i].toDouble(), ay[i].toDouble(), az[i].toDouble())];
}

LogisticModel loadModel(String path) =>
    LogisticModel.fromJson(jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>);

Map<String, dynamic> tinyModelJson() => {
      'features': ['a', 'b'],
      'mean': [1, 0],
      'scale': [2.0, 1.0],
      'classes': ['still', 'moving'],
      'coef': [
        [0.0, -1.0],
        [0.0, 1.0],
      ],
      'intercept': [0.0, 0.0],
    };

void main() {
  group('Part 1 - features', () {
    test('magnitude and the 6 features of a small window', () {
      expect(const Acc(3, 4, 0).magnitude, 5.0);
      final f = windowFeatures(const [Acc(3, 4, 0), Acc(0, 0, 10), Acc(0, 6, 8)]);
      expect(f, hasLength(6));
      expect(f[0], closeTo(25 / 3, 1e-12)); // mag_mean of 5, 10, 10
      expect(f[1], closeTo(2.886751345948129, 1e-12)); // sample std (n - 1)
      expect(f[2], closeTo(5.0, 1e-12)); // mag_range
      expect(f[3], closeTo(1.0, 1e-12)); // ax_mean
      expect(f[4], closeTo(10 / 3, 1e-12)); // ay_mean
      expect(f[5], closeTo(6.0, 1e-12)); // az_mean
    });

    test('sampleStd divides by n - 1; 0 for fewer than 2 values', () {
      expect(sampleStd([2, 4, 4, 4, 5, 5, 7, 9]), closeTo(2.138089935299395, 1e-12));
      expect(sampleStd([5]), 0);
      expect(() => windowFeatures(const []), throwsArgumentError);
    });

    test('windows: complete, non-overlapping windows; the rest is dropped', () {
      final w = windows(List.generate(250, (i) => i));
      expect(w, hasLength(2));
      expect(w[0].first, 0);
      expect(w[1].first, 100);
      expect(w[1].last, 199);
      expect(windows(List.generate(99, (i) => i)), isEmpty);
    });

    test('the Dart features equal the Python features on 8 demo windows', () {
      for (final w in fixtureWindows()) {
        final expected = (w['features'] as List).cast<num>();
        final got = windowFeatures(toAcc(w));
        for (var j = 0; j < 6; j++) {
          expect(got[j], closeTo(expected[j].toDouble(), 1e-9), reason: '${featureNames[j]} of a ${w['activity']} window');
        }
      }
    });
  });

  group('Part 2 - LogisticModel', () {
    test('fromJson reads ints and doubles', () {
      final m = LogisticModel.fromJson(tinyModelJson());
      expect(m.features, ['a', 'b']);
      expect(m.mean, [1.0, 0.0]);
      expect(m.coef[1], [0.0, 1.0]);
      expect(m.classes, ['still', 'moving']);
    });

    test('fromJson rejects missing keys and wrong sizes', () {
      expect(() => LogisticModel.fromJson({...tinyModelJson()}..remove('scale')), throwsFormatException);
      expect(() => LogisticModel.fromJson({...tinyModelJson(), 'intercept': [0.0]}), throwsFormatException);
      expect(
          () => LogisticModel.fromJson({
                ...tinyModelJson(),
                'coef': [
                  [0.0],
                  [1.0],
                ],
              }),
          throwsFormatException);
    });

    test('standardise', () {
      expect(LogisticModel.fromJson(tinyModelJson()).standardise([5, -2]), [2.0, -2.0]);
    });

    test('softmax sums to 1 and does not overflow', () {
      final p = LogisticModel.softmax([1, 2, 3]);
      expect(p.reduce((a, b) => a + b), closeTo(1, 1e-12));
      expect(p[2], closeTo(0.6652409557748219, 1e-12));
      final big = LogisticModel.softmax([1000, 1000]);
      expect(big, [0.5, 0.5]);
    });

    test('predict: label, probabilities, wrong length', () {
      final m = LogisticModel.fromJson(tinyModelJson());
      final p = m.predict([1, 2]); // z = [0, 2] -> logits [-2, 2]
      expect(p.label, 'moving');
      expect(p.probabilities['moving'], closeTo(0.9820137900379085, 1e-12));
      expect(p.probabilities.values.reduce((a, b) => a + b), closeTo(1, 1e-12));
      expect(() => m.predict([1]), throwsArgumentError);
    });
  });

  group('Part 3 - the reference model reproduces scikit-learn', () {
    test('same probabilities as predict_proba (to 1e-9)', () {
      final m = loadModel('test/fixtures/reference_model.json');
      for (final w in fixtureWindows()) {
        final p = m.predict(windowFeatures(toAcc(w)));
        final expected = (w['proba'] as List).cast<num>();
        for (var k = 0; k < m.classes.length; k++) {
          expect(p.probabilities[m.classes[k]], closeTo(expected[k].toDouble(), 1e-9));
        }
      }
    });

    test('same labels as scikit-learn', () {
      final m = loadModel('test/fixtures/reference_model.json');
      expect([for (final w in fixtureWindows()) m.predict(windowFeatures(toAcc(w))).label],
          [for (final w in fixtureWindows()) w['predicted']]);
    });
  });

  group('Part 4 - YOUR exported model (assets/model.json)', () {
    test('has the 6 features in the right order and the 4 activities', () {
      final m = loadModel('assets/model.json');
      expect(m.features, featureNames);
      expect(m.classes.toSet(), {'sitting', 'standing', 'walking', 'stairs'});
    });

    test('classifies at least 6 of the 8 demo windows correctly', () {
      final m = loadModel('assets/model.json');
      final correct = fixtureWindows().where((w) => m.predict(windowFeatures(toAcc(w))).label == w['activity']).length;
      expect(correct, greaterThanOrEqualTo(6));
    });
  });
}
