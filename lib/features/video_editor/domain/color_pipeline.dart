const List<double> kIdentityColorMatrix = <double>[
  1,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

double clampBrightness(double brightness) => brightness.clamp(-1.0, 1.0);

double clampContrast(double contrast) {
  final safeContrast = contrast == 0 ? 1.0 : contrast;
  return safeContrast.clamp(0.5, 2.0);
}

List<double>? filterMatrixFromId(String? filterId) {
  if (filterId == null || filterId == 'none') return null;
  switch (filterId) {
    case 'vintage':
      return const <double>[
        0.9,
        0.05,
        0.05,
        0,
        20,
        0.05,
        0.9,
        0.05,
        0,
        20,
        0.05,
        0.05,
        0.9,
        0,
        20,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'bw':
      return const <double>[
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'vivid':
      return const <double>[
        1.2,
        0,
        0,
        0,
        0,
        0,
        1.2,
        0,
        0,
        0,
        0,
        0,
        1.2,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'warm':
      return const <double>[
        1.1,
        0.05,
        0,
        0,
        0,
        0.05,
        1.0,
        0,
        0,
        0,
        0,
        0,
        0.9,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'cool':
      return const <double>[
        0.9,
        0,
        0.05,
        0,
        0,
        0,
        1.0,
        0.05,
        0,
        0,
        0.05,
        0.05,
        1.1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    default:
      return null;
  }
}

List<double> brightnessContrastMatrix(double brightness, double contrast) {
  final c = clampContrast(contrast);
  final b = clampBrightness(brightness);
  final offset = 128 * (1 - c) + b * 128;
  return <double>[
    c,
    0,
    0,
    0,
    offset,
    0,
    c,
    0,
    0,
    offset,
    0,
    0,
    c,
    0,
    offset,
    0,
    0,
    0,
    1,
    0,
  ];
}

/// Multiplies two 4x5 color matrices (row-major affine form).
/// Result corresponds to applying [right] first, then [left].
List<double> multiplyColorMatrices(List<double> left, List<double> right) {
  final out = List<double>.filled(20, 0.0);
  for (var row = 0; row < 4; row++) {
    final rowBase = row * 5;
    for (var col = 0; col < 4; col++) {
      var sum = 0.0;
      for (var k = 0; k < 4; k++) {
        sum += left[rowBase + k] * right[k * 5 + col];
      }
      out[rowBase + col] = sum;
    }
    var bias = left[rowBase + 4];
    for (var k = 0; k < 4; k++) {
      bias += left[rowBase + k] * right[k * 5 + 4];
    }
    out[rowBase + 4] = bias;
  }
  return out;
}

/// Canonical contract that matches preview order exactly: filter -> adjustments.
/// Because matrix composition is right-to-left on application, this becomes:
/// final = adj * filter.
List<double> buildCanonicalColorMatrix({
  required String? filterId,
  required double brightness,
  required double contrast,
}) {
  final filter = filterMatrixFromId(filterId) ?? kIdentityColorMatrix;
  final adj = brightnessContrastMatrix(brightness, contrast);
  return multiplyColorMatrices(adj, filter);
}
