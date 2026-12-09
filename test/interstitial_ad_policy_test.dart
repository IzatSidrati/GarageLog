import 'package:flutter_test/flutter_test.dart';
import 'package:garage_log/services/interstitial_ad_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Smart Pacing: 3 free first saves, then every 3 saves, 10m cooldown, max 2/day',
      () async {
    final t0 = DateTime(2026, 12, 9, 10, 0);

    // First 3 lifetime saves are always ad-free (honeymoon period).
    expect(await InterstitialAdPolicy.onRecordSaved(now: t0), isFalse);
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: t0.add(const Duration(minutes: 1)),
      ),
      isFalse,
    );
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: t0.add(const Duration(minutes: 2)),
      ),
      isFalse,
    );

    // 4th save becomes eligible for the 1st interstitial impression.
    final tShow1 = t0.add(const Duration(minutes: 3));
    expect(await InterstitialAdPolicy.onRecordSaved(now: tShow1), isTrue);
    await InterstitialAdPolicy.markShown(now: tShow1);

    // Next 2 saves (5th and 6th) are skipped even after 10+ minutes.
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: tShow1.add(const Duration(minutes: 15)),
      ),
      isFalse,
    );
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: tShow1.add(const Duration(minutes: 16)),
      ),
      isFalse,
    );

    // 7th save (3rd after last ad) is eligible once 10-minute cooldown passes.
    final tShow2 = tShow1.add(const Duration(minutes: 17));
    expect(await InterstitialAdPolicy.onRecordSaved(now: tShow2), isTrue);
    await InterstitialAdPolicy.markShown(now: tShow2);

    // Daily cap (2/day) blocks further saves and exports on the same calendar day.
    expect(
      await InterstitialAdPolicy.canShowForExport(
        now: tShow2.add(const Duration(hours: 2)),
      ),
      isFalse,
    );
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: tShow2.add(const Duration(hours: 3)),
      ),
      isFalse,
    );
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: tShow2.add(const Duration(hours: 4)),
      ),
      isFalse,
    );
    expect(
      await InterstitialAdPolicy.onRecordSaved(
        now: tShow2.add(const Duration(hours: 5)),
      ),
      isFalse,
    );

    // Next calendar day resets the daily cap and allows export / save impressions again.
    final nextDay = DateTime(2026, 12, 10, 9, 0);
    expect(await InterstitialAdPolicy.canShowForExport(now: nextDay), isTrue);
    expect(await InterstitialAdPolicy.onRecordSaved(now: nextDay), isTrue);
  });

  test('Cooldown blocks export and saves within 10 minutes of previous ad',
      () async {
    final t0 = DateTime(2026, 12, 9, 14, 0);

    expect(await InterstitialAdPolicy.canShowForExport(now: t0), isTrue);
    await InterstitialAdPolicy.markShown(now: t0);

    // Within 10 minutes -> blocked.
    expect(
      await InterstitialAdPolicy.canShowForExport(
        now: t0.add(const Duration(minutes: 9, seconds: 59)),
      ),
      isFalse,
    );

    // At 10 minutes -> allowed (2nd of the day).
    expect(
      await InterstitialAdPolicy.canShowForExport(
        now: t0.add(const Duration(minutes: 10)),
      ),
      isTrue,
    );
  });
}
