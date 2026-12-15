enum Dentition { permanent, deciduous }

enum Jaw { upper, lower, unknown }

enum Side { right, left, unknown }

enum ToothType {
  i1('I1', 1),
  i2('I2', 2),
  c('C', 3),
  p3('P3', 4),
  p4('P4', 5),
  m1('M1', 6),
  m2('M2', 7),
  m3('M3', 8),
  di1('di1', 1),
  di2('di2', 2),
  dc('dc', 3),
  dm1('dm1', 4),
  dm2('dm2', 5);

  const ToothType(this.label, this.digit);

  final String label;

  /// Second digit of the FDI number.
  final int digit;

  bool get deciduous => label.startsWith('d');

  static List<ToothType> of(Dentition d) =>
      values.where((t) => t.deciduous == (d == Dentition.deciduous)).toList();
}

String jawLetter(Jaw j) => switch (j) { Jaw.upper => 'U', Jaw.lower => 'L', Jaw.unknown => '?' };

/// `UI1`, `LP3`; `?M2` when the jaw is unknown.
String toothLabel(Jaw jaw, ToothType type) => '${jawLetter(jaw)}${type.label}';

/// FDI two-digit number, or null when jaw or side is unknown.
int? fdi(Dentition d, Jaw j, Side s, ToothType t) {
  if (j == Jaw.unknown || s == Side.unknown) return null;
  final q = switch ((j, s)) {
    (Jaw.upper, Side.right) => 1,
    (Jaw.upper, Side.left) => 2,
    (Jaw.lower, Side.left) => 3,
    _ => 4,
  };
  return (d == Dentition.deciduous ? q + 4 : q) * 10 + t.digit;
}
