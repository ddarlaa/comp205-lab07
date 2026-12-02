import 'dart:math';

/// Part 1: the same 6 features as window_features() in the Lab 7 notebook.
/// If the app computes them differently, the model gets numbers it has never seen.

/// Feature order - must match "features" in model.json.
const featureNames = ['mag_mean', 'mag_std', 'mag_range', 'ax_mean', 'ay_mean', 'az_mean'];

/// Samples per window: 2 s at 50 Hz.
const windowSize = 100;

/// One accelerometer reading (m/s²).
class Acc {
  const Acc(this.x, this.y, this.z);
  final double x, y, z;

  /// Length of the vector: sqrt(x² + y² + z²).
  double get magnitude {
    // TODO(1)
    throw UnimplementedError('magnitude');
  }
}

/// Sample standard deviation (divide by n - 1), like pandas .std(). 0 for fewer than 2 values.
double sampleStd(List<double> v) {
  // TODO(1)
  throw UnimplementedError('sampleStd');
}

/// The 6 features of one window, in the order of [featureNames]:
/// mean, sample std and (max - min) of the magnitudes, then the means of x, y and z.
/// Throws an ArgumentError for an empty window.
List<double> windowFeatures(List<Acc> window) {
  // TODO(1)
  throw UnimplementedError('windowFeatures');
}

/// Splits [samples] into consecutive, non-overlapping windows of [size]; an incomplete rest is dropped.
/// Hint: sublist(start, start + size).
List<List<T>> windows<T>(List<T> samples, {int size = windowSize}) {
  // TODO(1)
  throw UnimplementedError('windows');
}

// Remove this line when you are done:
// ignore_for_file: unused_import
