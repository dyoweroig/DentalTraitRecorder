import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../platform.dart';

/// Opens the guide that ships with the app. Returns what went wrong, or null.
final openGuideProvider = Provider<Future<String?> Function()>((ref) => openGuide);

Future<String?> openGuide({
  Future<List<int>> Function() pdf = _asset,
  Future<Directory> Function() folder = getTemporaryDirectory,
  Future<bool> Function(File) open = _open,
}) async {
  final File file;
  try {
    file = File('${(await folder()).path}${Platform.pathSeparator}Dental Trait Recorder user guide.pdf');
    await file.writeAsBytes(await pdf());
  } on FileSystemException {
    // Most likely the guide is already open in a viewer that locks it.
    return 'The guide could not be opened. Close it if it is already open, and try again.';
  }
  var opened = false;
  try {
    opened = await open(file);
  } on PlatformException {
    opened = false;
  }
  return opened ? null : 'No PDF viewer found. The guide is at ${file.path}';
}

Future<List<int>> _asset() async =>
    (await rootBundle.load('assets/guide/user-guide.pdf')).buffer.asUint8List();

/// A computer opens the PDF; a phone offers the apps that can.
Future<bool> _open(File file) async {
  if (!isMobile) return launchUrl(Uri.file(file.path));
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]));
  return true;
}
