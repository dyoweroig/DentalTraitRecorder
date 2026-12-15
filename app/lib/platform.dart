import 'dart:io';

/// Tests set this to pretend to be a phone (true) or a desktop (false).
bool? debugOverrideMobile;

/// Phones and tablets: team projects only, saving online, no backups or project settings.
bool get isMobile => debugOverrideMobile ?? (Platform.isAndroid || Platform.isIOS);
