import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/build_guide.dart' show sourceHash;

void main() {
  final guide = File('../docs/user-guide.md').readAsStringSync();

  test('every picture exists and every picture is used', () {
    final linked = RegExp(r'\]\(images/([^)]+)\)').allMatches(guide).map((m) => m[1]!).toSet();
    final there = Directory('../docs/images').listSync().map((f) => f.uri.pathSegments.last).toSet();
    expect(linked, there);
  });

  test('the chapters are all there, in order', () {
    final titles = RegExp(r'^## (.+)$', multiLine: true).allMatches(guide).map((m) => m[1]).toList();
    expect(titles, [
      '1. Install',
      '2. Your first project',
      '3. Recording teeth',
      '4. Labels and traits',
      '5. The Excel file',
      '6. Working as a team',
      '7. Backups',
      '8. When something goes wrong',
      '9. How to cite, licence and contact',
    ]);
  });

  test('buttons are called as they are in the app', () {
    final app = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join();
    for (final b in [
      'New project', 'New entry', 'Add label', 'Create', 'New individual', 'Existing individual', 'Isolated tooth',
      'No trait observable', 'Not observable', 'Save', 'Move into an individual…', 'Split out as isolated tooth',
      'Connect to a team', 'Copy setup SQL', 'Test connection', 'Connect', 'Copy connection code', 'Sign in',
      'Create account', 'Members', 'Share with a team', 'Merge into it', 'Rename mine', 'Back up now', 'Restore',
      'Open project…',
    ]) {
      expect(guide, contains('**$b**'), reason: 'guide: $b');
      expect(app, anyOf(contains("'$b'"), contains("'$b…'")), reason: 'app: $b');
    }
  });

  test('it tells how to bring back a project that does not open, and what a phone cannot do', () {
    expect(guide, isNot(contains('It opens as a separate project')));
    expect(guide, contains('newest `.sqlite` file'));
    expect(guide, contains('need a computer'));
    expect(guide, contains('**Sync problem**'));
  });

  test('no real server, secret key or long dash', () {
    for (final bad in ['—', 'sb_secret_', 'wiigk', '@gmail', '@ub.edu']) {
      expect(guide, isNot(contains(bad)));
    }
    expect(RegExp(r'https://(?!your-project)[a-z0-9]+\.supabase\.co').hasMatch(guide), isFalse);
  });

  test('the PDF in the app is the current guide', () {
    final pdf = File('assets/guide/user-guide.pdf').readAsBytesSync();
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(pdf.length, inExclusiveRange(100 * 1024, 8 * 1024 * 1024));
    expect(File('assets/guide/source.sha256').readAsStringSync().trim(), sourceHash(),
        reason: 'run: dart run tool/build_guide.dart');
  });
}
