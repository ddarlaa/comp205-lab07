// Part 5: your own tests (at least 2, besides the example). They must test real code.
// Ideas: a constant window has std 0 (use closeTo); softmax of equal logits is uniform;
// predict with a model you build by hand; windows() with size 3.
import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_activity_predictor/ml/features.dart';

void main() {
  test('example: a still phone has a magnitude of about 9.81', () {
    expect(const Acc(0, 9.81, 0).magnitude, closeTo(9.81, 1e-12));
  });

  // TODO(5): your tests
}
