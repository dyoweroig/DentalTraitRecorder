import 'individual_count.dart';

/// 1 if [value] is one of [presentCodes], 0 if not, 'NA' if not observable, null if empty or undefined.
Cell presence(Cell value, List<int> presentCodes) {
  if (value == null) return null;
  if (value == 'NA') return 'NA';
  if (presentCodes.isEmpty) return null;
  return presentCodes.contains(value) ? 1 : 0;
}

String codesText(List<int> codes) => codes.join(',');

List<int> parseCodes(String text) =>
    [for (final p in text.split(',')) ?int.tryParse(p.trim())];
