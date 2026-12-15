import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:markdown/markdown.dart';

/// Turns docs/user-guide.md into assets/guide/user-guide.pdf with Microsoft Edge.
/// Run from app/:  dart run tool/build_guide.dart
Future<void> main() async {
  final edge = [
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
    r'C:\Program Files\Microsoft\Edge\Application\msedge.exe',
  ].where((p) => File(p).existsSync()).firstOrNull;
  if (edge == null) {
    stderr.writeln('Microsoft Edge not found');
    exit(1);
  }
  final work = Directory.systemTemp.createTempSync('dtr_guide');
  try {
    final html = File('${work.path}/guide.html')..writeAsStringSync(guideHtml());
    final pdf = File('${work.path}/guide.pdf');
    final r = await Process.run(edge, [
      '--headless=new',
      '--disable-gpu',
      '--no-first-run',
      '--user-data-dir=${work.path}/profile',
      '--no-pdf-header-footer',
      '--print-to-pdf=${pdf.path}',
      html.uri.toString(),
    ]);
    if (!pdf.existsSync()) {
      stderr.writeln('Edge made no PDF: ${r.stderr}');
      exit(1);
    }
    pdf.copySync('assets/guide/user-guide.pdf');
    File('assets/guide/source.sha256').writeAsStringSync('${sourceHash()}\n');
    final pages = RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(pdf.readAsBytesSync())).length;
    stdout.writeln('assets/guide/user-guide.pdf: $pages pages, ${pdf.lengthSync() ~/ 1024} KB');
  } finally {
    try {
      work.deleteSync(recursive: true);
    } on FileSystemException {
      // Edge may hold its profile for a moment longer; the system clears temporary folders.
    }
  }
}

/// Changes whenever the text, a picture or the layout changes.
String sourceHash() {
  final images = Directory('../docs/images').listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  String text(String path) => File(path).readAsStringSync().replaceAll('\r\n', '\n');
  return sha256
      .convert([
        ...utf8.encode(text('../docs/user-guide.md')),
        ...utf8.encode(text('tool/build_guide.dart')),
        for (final f in images) ...sha256.convert(f.readAsBytesSync()).bytes,
      ])
      .toString();
}

String guideHtml() {
  var body = markdownToHtml(File('../docs/user-guide.md').readAsStringSync(), extensionSet: ExtensionSet.gitHubWeb);
  // Pictures travel inside the page, with their text as a caption.
  body = body.replaceAllMapped(RegExp(r'<p><img src="images/([^"]+)" alt="([^"]*)"\s*/?></p>'), (m) {
    final png = base64Encode(File('../docs/images/${m[1]}').readAsBytesSync());
    final phone = m[1]!.startsWith('phone') ? ' class="phone"' : '';
    return '<figure$phone><img src="data:image/png;base64,$png" alt="${m[2]}"><figcaption>${m[2]}</figcaption></figure>';
  });
  final contents = [
    for (final m in RegExp(r'<h2 id="([^"]+)">(.*?)</h2>').allMatches(body)) '<li><a href="#${m[1]}">${m[2]}</a></li>',
  ].join();
  final logo = File('assets/branding/dtr-icon.svg').readAsStringSync();
  body = body.replaceFirstMapped(RegExp(r'<h1[^>]*>(.*?): (.*?)</h1>\s*<p>(.*?)</p>'),
      (m) => '<header>$logo<h1>${m[1]}</h1><p class="sub">User guide</p><p class="version">${m[3]}<br>Albert Epitíe Dyowe Roig</p></header>');
  body = body.replaceFirst('<h2 ', '<nav><h2>Contents</h2><ol>$contents</ol></nav><h2 ');
  return '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Dental Trait Recorder: user guide</title>'
      '<meta name="author" content="Albert Epitíe Dyowe Roig"><style>$_css</style></head><body>$body</body></html>';
}

const _css = '''
@page { size: A4; margin: 22mm 22mm 20mm; @bottom-center { content: counter(page); font: 9pt "Segoe UI", sans-serif; color: #6A1D2B; } }
@page :first { @bottom-center { content: none; } }
body { font: 10.5pt/1.5 "Segoe UI", sans-serif; color: #2A1A1C; margin: 0; }
p, li { text-align: justify; hyphens: auto; }
p { margin: 0 0 3mm; orphans: 3; widows: 3; }
li { margin-bottom: 1.2mm; }
h1, h2, h3, h4 { color: #8E2A3B; line-height: 1.25; break-after: avoid; text-align: left; }
h2 { font-size: 18pt; margin: 12mm 0 5mm; padding-bottom: 2mm; border-bottom: 0.6mm solid #D9B98A; }
h3 { font-size: 13pt; margin: 7mm 0 2.5mm; }
h2[id^="1-"], h2[id^="3-"], h2[id^="5-"], h2[id^="6-"], h2[id^="7-"] { break-before: page; margin-top: 0; }
header { height: 235mm; break-after: page; display: flex; flex-direction: column; align-items: center; justify-content: center; }
header svg { width: 46mm; height: 46mm; }
header h1 { font-size: 30pt; margin: 10mm 0 2mm; }
header p { text-align: center; } .sub { font-size: 16pt; color: #6A1D2B; } .version { margin-top: 14mm; color: #6A1D2B; }
nav ol { list-style: none; padding: 0; font-size: 12pt; } nav li { margin: 3mm 0; }
a { color: #8E2A3B; text-decoration: none; }
figure { margin: 4mm auto 5mm; text-align: center; break-inside: avoid; }
figure img { max-width: 122mm; border: 0.3mm solid #d8ccc0; border-radius: 1.5mm; }
figure.phone img { max-height: 92mm; }
figcaption { font-size: 9pt; color: #6A1D2B; margin-top: 1.5mm; }
table { border-collapse: collapse; width: 100%; margin: 2mm 0 5mm; font-size: 9.5pt; break-inside: avoid; }
th { background: #8E2A3B; color: #fff; text-align: left; } th, td { padding: 1.6mm 2.5mm; border: 0.2mm solid #d8ccc0; vertical-align: top; }
td p, td { text-align: left; }
code { font: 9.5pt Consolas, monospace; background: #F4EEE6; padding: 0 1mm; border-radius: 0.8mm; overflow-wrap: anywhere; }
blockquote { margin: 3mm 0; padding: 2mm 5mm; border-left: 1mm solid #D9B98A; background: #F4EEE6; } blockquote p { margin: 0; text-align: left; }
#references ~ p { padding-left: 8mm; text-indent: -8mm; text-align: left; font-size: 9.5pt; }
''';
