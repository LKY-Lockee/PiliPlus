enum UgreenClarity {
  unknown(0),
  k8(1, '8K'),
  k4(2, '4K'),
  k2(3, '2K'),
  p1080(4, '1080P'),
  p720(5, '720P'),
  p480(6, '480P'),
  other(99999);

  const UgreenClarity(this.value, [this.label]);

  final int value;
  final String? label;

  static UgreenClarity fromValue(int value) => switch (value) {
    1 => k8,
    2 => k4,
    3 => k2,
    4 => p1080,
    5 => p720,
    6 => p480,
    99999 => other,
    _ => unknown,
  };
}
