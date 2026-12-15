import 'dart:io';

import 'package:dental_trait_recorder/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String read(String name) => File('../$name').readAsStringSync();

  test('CITATION.cff: this version, MIT, one author', () {
    final c = read('CITATION.cff');
    expect(c, startsWith('cff-version: 1.2.0'));
    expect(c, contains('version: "$appVersion"'));
    expect(c, contains('license: MIT'));
    expect(RegExp(r'^\s+(- )?family-names:', multiLine: true).allMatches(c), hasLength(1));
    expect(c, contains('family-names: "Dyowe Roig"'));
    expect(c, contains('orcid: "https://orcid.org/0000-0002-2710-0816"'));
  });

  test('the changelog starts with this version', () {
    expect(RegExp(r'^## (\S+)', multiLine: true).firstMatch(read('CHANGELOG.md'))![1], appVersion);
  });

  test('links in the README lead somewhere', () {
    final links = RegExp(r'(?:\]\(|src=")([^)"#]+)').allMatches(read('README.md')).map((m) => m[1]!);
    for (final l in links.where((l) => !l.startsWith('http') && !l.startsWith('../../'))) {
      expect(File('../$l').existsSync() || Directory('../$l').existsSync(), isTrue, reason: l);
    }
    expect(links, isNotEmpty);
  });

  test('plain texts: no long dashes, no working notes', () {
    for (final f in ['README.md', 'CHANGELOG.md', 'CITATION.cff']) {
      for (final bad in ['—', 'TODO']) {
        expect(read(f), isNot(contains(bad)), reason: f);
      }
    }
  });
}
