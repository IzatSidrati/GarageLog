import 'package:shared_preferences/shared_preferences.dart';

/// Persistent frequency-capping policy for full-screen interstitial ads.
///
/// Balances user retention and ad revenue for utility workflows:
/// - First [freeFirstSaves] lifetime record saves show zero interstitial ads.
/// - Afterward, eligible every [savesBetweenAds] saves.
/// - Enforces at least [minCooldown] between impressions (persisted across restarts).
/// - Enforces at most [maxAdsPerDay] impressions per local calendar day.
class InterstitialAdPolicy {
  const InterstitialAdPolicy._();

  static const int freeFirstSaves = 3;
  static const int savesBetweenAds = 3;
  static const Duration minCooldown = Duration(minutes: 10);
  static const int maxAdsPerDay = 2;

  static const String _kTotalSaves = 'garagelog_ad_total_saves';
  static const String _kSavesSinceLast = 'garagelog_ad_saves_since_last';
  static const String _kLastShownMs = 'garagelog_ad_last_shown_ms';
  static const String _kDailyDate = 'garagelog_ad_daily_date';
  static const String _kDailyCount = 'garagelog_ad_daily_count';

  static String _dayKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Records a fuel/service save and returns whether an interstitial may show.
  static Future<bool> onRecordSaved({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = now ?? DateTime.now();

    final totalSaves = (prefs.getInt(_kTotalSaves) ?? 0) + 1;
    final savesSinceLast = (prefs.getInt(_kSavesSinceLast) ?? 0) + 1;
    await prefs.setInt(_kTotalSaves, totalSaves);
    await prefs.setInt(_kSavesSinceLast, savesSinceLast);

    if (totalSaves <= freeFirstSaves) {
      return false;
    }
    if (savesSinceLast < savesBetweenAds) {
      return false;
    }
    return _canShowWithPrefs(prefs, current);
  }

  /// Returns whether an interstitial may show for a high-value export action.
  /// Still enforces [minCooldown] and [maxAdsPerDay].
  static Future<bool> canShowForExport({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    return _canShowWithPrefs(prefs, now ?? DateTime.now());
  }

  /// Persists that an interstitial impression was actually displayed.
  static Future<void> markShown({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = now ?? DateTime.now();
    final today = _dayKey(current);
    final storedDay = prefs.getString(_kDailyDate);
    final count = storedDay == today ? (prefs.getInt(_kDailyCount) ?? 0) : 0;

    await prefs.setInt(_kSavesSinceLast, 0);
    await prefs.setInt(_kLastShownMs, current.millisecondsSinceEpoch);
    await prefs.setString(_kDailyDate, today);
    await prefs.setInt(_kDailyCount, count + 1);
  }

  static bool _canShowWithPrefs(SharedPreferences prefs, DateTime current) {
    final today = _dayKey(current);
    final storedDay = prefs.getString(_kDailyDate);
    final dailyCount =
        storedDay == today ? (prefs.getInt(_kDailyCount) ?? 0) : 0;
    if (dailyCount >= maxAdsPerDay) {
      return false;
    }

    final lastShownMs = prefs.getInt(_kLastShownMs);
    if (lastShownMs != null) {
      final elapsed = current.millisecondsSinceEpoch - lastShownMs;
      if (elapsed >= 0 && elapsed < minCooldown.inMilliseconds) {
        return false;
      }
    }

    return true;
  }
}
