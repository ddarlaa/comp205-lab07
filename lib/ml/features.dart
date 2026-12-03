import 'dart:ffi';
import 'dart:math';

/// Part 1: the same 6 features as window_features() in the Lab 7 notebook.
/// If the app computes them differently, the model gets numbers it has never seen.

/// Feature order - must match "features" in model.json.
const featureNames = [
  'mag_mean',
  'mag_std',
  'mag_range',
  'ax_mean',
  'ay_mean',
  'az_mean',
];

/// Samples per window: 2 s at 50 Hz.
const windowSize = 100;

/// One accelerometer reading (m/s²).
class Acc {
  const Acc(this.x, this.y, this.z);

  final double x, y, z;

  /// Length of the vector: sqrt(x² + y² + z²).
  double get magnitude {
    return sqrt(x * x + y * y + z * z);
  }
}

/// Sample standard deviation (divide by n - 1), like pandas .std(). 0 for fewer than 2 values.
double sampleStd(List<double> v) {
  final n = v.length;
  if (n < 2) return 0.0;

  // среднее
  var sum = 0.0;
  for (final x in v) {
    sum += x;
  }
  final mean = sum / n;

  // сумма квадратов отклонений
  var sq = 0.0;
  for (final x in v) {
    final d = x - mean;
    sq += d * d;
  }

  return sqrt(sq / (n - 1)); // именно n - 1, не n!
}

/// The 6 features of one window, in the order of [featureNames]:
/// mean, sample std and (max - min) of the magnitudes, then the means of x, y and z.
/// Throws an ArgumentError for an empty window.
List<double> windowFeatures(List<Acc> window) {
  if (window.isEmpty) {
    throw ArgumentError('windowFeatures: empty window');
  }

  final mags = window.map((a) => a.magnitude).toList();

  // mag_mean
  var magSum = 0.0;
  for (final m in mags) {
    magSum += m;
  }
  final magMean = magSum / mags.length;

  // mag_std
  final magStd = sampleStd(mags);

  // mag_range
  final magMax = mags.reduce(max);
  final magMin = mags.reduce(min);
  final magRange = magMax - magMin;

  // ax_mean, ay_mean, az_mean
  var sx = 0.0, sy = 0.0, sz = 0.0;
  for (final a in window) {
    sx += a.x;
    sy += a.y;
    sz += a.z;
  }
  final n = window.length;
  final axMean = sx / n;
  final ayMean = sy / n;
  final azMean = sz / n;

  return [magMean, magStd, magRange, axMean, ayMean, azMean];
}

/// Splits [samples] into consecutive, non-overlapping windows of [size]; an incomplete rest is dropped.
/// Hint: sublist(start, start + size).
List<List<T>> windows<T>(List<T> samples, {int size = windowSize}) {
  final result = <List<T>>[];
  for (var start = 0; start + size <= samples.length; start += size) {
    result.add(samples.sublist(start, start + size));
  }
  return result;
}
// Remove this line when you are done:
// ignore_for_file: unused_import
