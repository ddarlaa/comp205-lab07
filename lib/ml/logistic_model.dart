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
    List<double> numbers(dynamic value) {
      return (value as List).map((item) => (item as num).toDouble()).toList();
    }

    try {
      final features = (json['features'] as List).cast<String>().toList();
      final classes = (json['classes'] as List).cast<String>().toList();

      final mean = numbers(json['mean']);
      final scale = numbers(json['scale']);
      final intercept = numbers(json['intercept']);

      final coef = (json['coef'] as List).map((row) => numbers(row)).toList();

      final d = features.length;
      final k = classes.length;

      if (d == 0 ||
          k == 0 ||
          mean.length != d ||
          scale.length != d ||
          coef.length != k ||
          intercept.length != k ||
          coef.any((row) => row.length != d)) {
        throw FormatException('Invalid model dimensions');
      }

      return LogisticModel(
        features: features,
        mean: mean,
        scale: scale,
        classes: classes,
        coef: coef,
        intercept: intercept,
      );
    } on TypeError catch (error) {
      throw FormatException('Invalid model data: $error');
    }
  }

  /// (x - mean) / scale, element by element.
  List<double> standardise(List<double> x) {
    final n = features.length;

    if (x.length != n) {
      throw ArgumentError(
        'Expected $n features, got ${x.length}',
      );
    }

    return List<double>.generate(
      n,
          (j) => (x[j] - mean[j]) / scale[j],
      growable: false,
    );
  }

  /// Softmax that does not overflow: subtract the largest logit before exp().
  static List<double> softmax(List<double> logits) {
    if (logits.isEmpty) {
      throw ArgumentError('Logits must not be empty');
    }

    final largest = logits.reduce((a, b) => a > b ? a : b);

    final exponentials = [for (final logit in logits) exp(logit - largest)];

    final total = exponentials.fold<double>(0.0, (sum, value) => sum + value);

    return [for (final value in exponentials) value / total];
  }

  /// Predicts the class of one feature vector: standardise -> logits -> softmax -> the most likely class.
  /// Throws an ArgumentError if x.length != features.length.
  Prediction predict(List<double> x) {
    if (x.length != features.length) {
      throw ArgumentError('Wrong number of features');
    }

    final z = standardise(x);
    final logits = <double>[];

    for (var k = 0; k < classes.length; k++) {
      var score = intercept[k];

      for (var j = 0; j < features.length; j++) {
        score += coef[k][j] * z[j];
      }

      logits.add(score);
    }

    final probabilities = softmax(logits);

    var bestIndex = 0;
    for (var k = 1; k < probabilities.length; k++) {
      if (probabilities[k] > probabilities[bestIndex]) {
        bestIndex = k;
      }
    }

    return Prediction(classes[bestIndex], {
      for (var k = 0; k < classes.length; k++) classes[k]: probabilities[k],
    });
  }
}

// Remove this line when you are done:
// ignore_for_file: unused_import
