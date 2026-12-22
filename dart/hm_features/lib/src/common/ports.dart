import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'feedback.dart';

/// Opens a web page outside the app (official notifications, textbook links).
abstract interface class LinkOpener {
  Future<bool> open(String url);
}

class UrlLauncherLinkOpener implements LinkOpener {
  const UrlLauncherLinkOpener();

  /// Official sites that moved. Old links already saved in content still open the live page.
  static const _moved = {
    'textbooksonline.tn.nic.in': 'https://tnschools.gov.in/textbooks',
  };

  @override
  Future<bool> open(String url) async {
    var uri = Uri.tryParse(url.trim());
    if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) {
      return false;
    }
    final moved = _moved[uri.host];
    if (moved != null) uri = Uri.parse(moved);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } on Object {
      // No browser app answered; try the in-app browser below.
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on Object {
      return false;
    }
  }
}

/// Shares plain text through the phone's share sheet.
abstract interface class ShareService {
  Future<void> shareText(String text);

  /// Shares files (save to Files, Drive, email, WhatsApp...) through the share sheet.
  Future<void> shareFiles(List<ShareFile> files, {String? subject});
}

/// A small in-memory file for [ShareService.shareFiles].
class ShareFile {
  const ShareFile({
    required this.name,
    required this.mimeType,
    required this.bytes,
  });

  final String name;
  final String mimeType;
  final Uint8List bytes;
}

class SharePlusService implements ShareService {
  const SharePlusService();

  @override
  Future<void> shareFiles(List<ShareFile> files, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        subject: subject,
        files: [
          for (final f in files)
            XFile.fromData(f.bytes, mimeType: f.mimeType, name: f.name),
        ],
        fileNameOverrides: [for (final f in files) f.name],
      ),
    );
  }

  @override
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

final linkOpenerProvider = Provider<LinkOpener>(
  (ref) => const UrlLauncherLinkOpener(),
);

final shareServiceProvider = Provider<ShareService>(
  (ref) => const SharePlusService(),
);

/// The simple-English message to show for any failure: offline, slow network, signed out, not allowed and server
/// problems each get their own reason (see [failureOf]); other server messages are kept as written.
String messageOf(Object error) => failureOf(error).message;

/// Grievance contact and legal pages (DPDP, blueprint §23, §30).
const grievanceEmail = 'grievance@heymey.app';
const privacyUrl = 'https://heymey.app/privacy';
const termsUrl = 'https://heymey.app/terms';
