// Part 5: your own tests (at least 2, besides the example). They must test real code.
// Ideas: a constant window has std 0 (use closeTo); softmax of equal logits is uniform;
// predict with a model you build by hand; windows() with size 3.
import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_activity_predictor/ml/features.dart';
import 'package:lab07_activity_predictor/ml/logistic_model.dart';

void main() {
  test('example: a still phone has a magnitude of about 9.81', () {
    expect(const Acc(0, 9.81, 0).magnitude, closeTo(9.81, 1e-12));
  });

  // it catches the mistake of averaging the acceleration vectors before calculating their magnitude.
  test('opposite vectors preserve mean magnitude', () {
    final features = windowFeatures(const [
      Acc(3, 0, 0),
      Acc(-3, 0, 0),
    ]);

    expect(features[0], closeTo(3.0, 1e-12));
    expect(features[1], closeTo(0.0, 1e-12));
    expect(features[2], closeTo(0.0, 1e-12));
    expect(features.sublist(3), [0.0, 0.0, 0.0]);
  });


  //it checks a mathematical property of softmax while exercising large, unequal scores.
  test('softmax is unchanged by a common large offset', () {
    final original = LogisticModel.softmax([1, 2, 3]);
    final shifted = LogisticModel.softmax([1001, 1002, 1003]);

    for (var k = 0; k < original.length; k++) {
      expect(shifted[k], closeTo(original[k], 1e-12));
    }
  });
}

