import 'package:flutter_test/flutter_test.dart';
import 'package:garage_log/l10n/app_strings.dart';
import 'package:garage_log/services/receipt_parser.dart';
import 'package:garage_log/state/garage_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('All 7 languages provide localized core labels and dates', () {
    final sampleDate = DateTime(2026, 12, 9);
    for (final lang in AppLanguage.values) {
      final s = AppStrings(lang, AppCurrency.usd);
      expect(lang.shortCode, isNotEmpty);
      expect(lang.nativeName, isNotEmpty);
      expect(lang.flag, isNotEmpty);
      expect(s.navDashboard, isNotEmpty);
      expect(s.navFuel, isNotEmpty);
      expect(s.navService, isNotEmpty);
      expect(s.navGarage, isNotEmpty);
      expect(s.expenseSummaryTitle, isNotEmpty);
      expect(s.formatDate(sampleDate), isNotEmpty);
      expect(s.formatShortDate(sampleDate), isNotEmpty);
    }

    expect(
      const AppStrings(AppLanguage.ms, AppCurrency.myr).navFuel,
      'Minyak',
    );
    expect(
      const AppStrings(AppLanguage.es, AppCurrency.eur).navGarage,
      'Garaje',
    );
    expect(
      const AppStrings(AppLanguage.ja, AppCurrency.jpy).navService,
      '整備',
    );
    expect(
      const AppStrings(AppLanguage.th, AppCurrency.thb).navDashboard,
      'หน้าหลัก',
    );
    expect(
      const AppStrings(AppLanguage.vi, AppCurrency.vnd).navFuel,
      'Xăng xe',
    );
  });

  test('All 11 currencies format numbers cleanly', () {
    expect(
      const AppStrings(AppLanguage.id, AppCurrency.idr).formatCurrency(49000),
      'Rp 49.000',
    );
    expect(
      const AppStrings(AppLanguage.en, AppCurrency.usd).formatCurrency(12.5),
      '\$12.50',
    );
    expect(
      const AppStrings(AppLanguage.ms, AppCurrency.myr).formatCurrency(14.9),
      'RM 14.90',
    );
    expect(
      const AppStrings(AppLanguage.en, AppCurrency.sgd).formatCurrency(4.98),
      'S\$4.98',
    );
    expect(
      const AppStrings(AppLanguage.es, AppCurrency.eur).formatCurrency(3.99),
      '€3,99',
    );
    expect(
      const AppStrings(AppLanguage.en, AppCurrency.gbp).formatCurrency(3.49),
      '£3.49',
    );
    expect(
      const AppStrings(AppLanguage.ja, AppCurrency.jpy).formatCurrency(4500),
      '¥4,500',
    );
    expect(
      const AppStrings(AppLanguage.en, AppCurrency.aud).formatCurrency(5.99),
      'A\$5.99',
    );
    expect(
      const AppStrings(AppLanguage.th, AppCurrency.thb).formatCurrency(180),
      '฿180.00',
    );
    expect(
      const AppStrings(AppLanguage.en, AppCurrency.php).formatCurrency(320),
      '₱320.00',
    );
    expect(
      const AppStrings(AppLanguage.vi, AppCurrency.vnd).formatCurrency(99000),
      '99.000 ₫',
    );
  });

  test('GarageController persists newly added languages and currencies',
      () async {
    final ctrl1 = GarageController();
    await ctrl1.init(now: DateTime(2026, 12, 9));
    await ctrl1.setLanguage(AppLanguage.ja);
    await ctrl1.setCurrency(AppCurrency.jpy);

    final ctrl2 = GarageController();
    await ctrl2.init(now: DateTime(2026, 12, 9));
    expect(ctrl2.language, AppLanguage.ja);
    expect(ctrl2.currency, AppCurrency.jpy);
  });

  test('ReceiptParser handles international currency formats', () {
    final parsedMyr = ReceiptParser.parse(
      'Service Center KL\nOil Change\nTotal: RM 85.50\nODO: 12000 km',
      const AppStrings(AppLanguage.ms, AppCurrency.myr),
    );
    expect(parsedMyr.totalCost, closeTo(85.50, 0.01));

    final parsedJpy = ReceiptParser.parse(
      'Honda Dream\nOil Change\nTotal: ¥4,500\nODO: 18500 km',
      const AppStrings(AppLanguage.ja, AppCurrency.jpy),
    );
    expect(parsedJpy.totalCost, closeTo(4500, 0.01));
  });
}
