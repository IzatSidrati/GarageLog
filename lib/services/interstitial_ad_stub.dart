import 'package:flutter/widgets.dart';

class InterstitialAdService {
  const InterstitialAdService._();

  static void preload() {}

  static Future<void> onRecordSaved({
    required BuildContext context,
    required bool isProUnlocked,
  }) async {}

  static Future<void> onExportOrBackup({
    required BuildContext context,
    required bool isProUnlocked,
  }) async {}
}
