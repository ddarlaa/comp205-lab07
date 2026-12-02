import 'dart:math';

/// The result of one prediction. Given.
class Prediction {
  const Prediction(this.label, this.probabilities);
  final String label;

  /// class name -> probability (they sum to 1)
  final Map<String, double> probabilities;
}

/// Part 2: a multinomial logistic regression exported from scikit-learn (model.json).
///
///   z_j     = (x_j - mean_j) / scale_j
///   logit_k = intercept_k + sum_j coef_kj * z_j
///   p_k     = softmax(logits)_k
class LogisticModel {
  LogisticModel({
    required this.features,
    required this.mean,
    required this.scale,
    required this.classes,
    required this.coef,
    required this.intercept,
  });

  final List<String> features;
  final List<double> mean;
  final List<double> scale;
  final List<String> classes;
  final List<List<double>> coef;
  final List<double> intercept;

  /// Reads the map written by the notebook. Numbers may be ints or doubles in JSON: (x as num).toDouble().
  /// Throws a FormatException if a key is missing or the sizes do not fit:
  /// mean, scale and every coef row have features.length entries; coef and intercept have classes.length entries.
  /// Tip: a missing key gives null -> a TypeError when you cast it; catch it and throw a FormatException.
  factory LogisticModel.fromJson(Map<String, dynamic> json) {
    // TODO(2)
    throw UnimplementedError('fromJson');
  }

  /// (x - mean) / scale, element by element.
  List<double> standardise(List<double> x) {
    // TODO(2)
    throw UnimplementedError('standardise');
  }

  /// Softmax that does not overflow: subtract the largest logit before exp().
  static List<double> softmax(List<double> logits) {
    // TODO(2)
    throw UnimplementedError('softmax');
  }

  /// Predicts the class of one feature vector: standardise -> logits -> softmax -> the most likely class.
  /// Throws an ArgumentError if x.length != features.length.
  Prediction predict(List<double> x) {
    // TODO(2)
    throw UnimplementedError('predict');
  }
}

// Remove this line when you are done:
// ignore_for_file: unused_import
