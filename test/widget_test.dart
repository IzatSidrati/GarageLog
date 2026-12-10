import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_log/l10n/app_strings.dart';
import 'package:garage_log/main.dart';
import 'package:garage_log/models/garage_item.dart';
import 'package:garage_log/models/health_status.dart';
import 'package:garage_log/models/master_profile.dart';
import 'package:garage_log/models/service_entry.dart';
import 'package:garage_log/models/vehicle.dart';
import 'package:garage_log/services/ad_config.dart';
import 'package:garage_log/services/iap_service.dart';
import 'package:garage_log/services/receipt_parser.dart';
import 'package:garage_log/state/garage_controller.dart';
import 'package:garage_log/ui/tabs/garage_tab.dart';
import 'package:garage_log/ui/widgets/branded_splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GarageController> _createPopulatedTestController(DateTime now) async {
  final ctrl = GarageController();
  await ctrl.init(now: now);
  await ctrl.completeInitialSetup(
    profile: const GarageMasterProfile(
      garageName: 'Garasi Izat',
      defaultWorkshop: 'AHASS Motor Mandiri',
      defaultFuelType: 'Pertamax',
    ),
    vehicleName: 'Honda Vario 160 ABS',
    plateNumber: 'B 4821 KGL',
    vehicleType: VehicleType.motorcycle,
    odometerKm: 14680,
    taxDueDate: now.add(const Duration(days: 22)),
    createServiceBaselines: false,
    now: now,
  );

  final vid = ctrl.activeVehicle!.id;
  await ctrl.addServiceEntry(
    vehicleId: vid,
    category: ServiceCategory.oil,
    title: 'Ganti Oli Mesin + Gardan',
    odometerKm: 12850,
    cost: 115000,
    workshop: 'AHASS Motor Mandiri',
    nextIntervalKm: 2000,
    nextIntervalMonths: 2,
    partBrand: 'AHM Oil',
    date: now.subtract(const Duration(days: 54)),
  );
  await ctrl.addServiceEntry(
    vehicleId: vid,
    category: ServiceCategory.oil,
    title: 'Ganti Oli Rutin',
    odometerKm: 10900,
    cost: 75000,
    workshop: 'AHASS Motor Mandiri',
    nextIntervalKm: 2000,
    nextIntervalMonths: 2,
    partBrand: 'AHM Oil',
    date: now.subtract(const Duration(days: 105)),
  );
  await ctrl.addServiceEntry(
    vehicleId: vid,
    category: ServiceCategory.routine,
    title: 'Servis CVT',
    odometerKm: 13600,
    cost: 165000,
    workshop: 'AHASS Motor Mandiri',
    nextIntervalKm: 4000,
    nextIntervalMonths: 4,
    partBrand: 'Daytona',
    date: now.subtract(const Duration(days: 35)),
  );

  await ctrl.addInventoryItem(
    name: 'Oli Mesin SPX2 0.8L',
    type: InventoryType.consumable,
    quantity: 2,
    minQuantity: 1,
    unit: 'botol',
    unitPrice: 68000,
    location: 'Rak Oli A1',
  );
  await ctrl.addInventoryItem(
    name: 'Chain Lube',
    type: InventoryType.consumable,
    quantity: 1,
    minQuantity: 1,
    unit: 'kaleng',
    unitPrice: 45000,
  );
  await ctrl.addInventoryItem(
    name: 'Kunci Sok Set 8–24mm',
    type: InventoryType.tool,
    quantity: 1,
    unit: 'set',
    location: 'Toolbox Utama',
  );

  return ctrl;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('GarageController logic & offline persistence', () {
    test('fresh install requires initial master data setup and persists after completion',
        () async {
      final ctrl = GarageController();
      await ctrl.init(now: DateTime(2026, 5, 10));

      expect(ctrl.needsInitialSetup, isTrue);
      expect(ctrl.vehicles, isEmpty);

      await ctrl.completeInitialSetup(
        profile: const GarageMasterProfile(
          garageName: 'Garasi Izat',
          defaultWorkshop: 'AHASS Utama',
          defaultFuelType: 'Pertamax Turbo',
          oilIntervalKm: 2500,
          oilIntervalMonths: 3,
          routineIntervalKm: 5000,
          routineIntervalMonths: 5,
          brakesIntervalKm: 9000,
          brakesIntervalMonths: 9,
        ),
        vehicleName: 'Yamaha Aerox 155',
        plateNumber: 'b 5555 glg',
        vehicleType: VehicleType.motorcycle,
        odometerKm: 8500,
        taxDueDate: DateTime(2027, 2, 15),
        createServiceBaselines: true,
        now: DateTime(2026, 5, 10),
      );

      expect(ctrl.needsInitialSetup, isFalse);
      expect(ctrl.isSetupCompleted, isTrue);
      expect(ctrl.vehicles.length, 1);
      expect(ctrl.activeVehicle?.name, 'Yamaha Aerox 155');
      expect(ctrl.activeVehicle?.plateNumber, 'B 5555 GLG');
      expect(ctrl.allServiceEntries.length, 3);
      expect(ctrl.masterProfile.garageName, 'Garasi Izat');
      expect(ctrl.masterProfile.defaultFuelType, 'Pertamax Turbo');

      // Reload from SharedPreferences to verify persistence
      final reloaded = GarageController();
      await reloaded.init(now: DateTime(2026, 5, 10));
      expect(reloaded.needsInitialSetup, isFalse);
      expect(reloaded.masterProfile.garageName, 'Garasi Izat');
      expect(reloaded.masterProfile.defaultWorkshop, 'AHASS Utama');
      expect(reloaded.activeVehicle?.plateNumber, 'B 5555 GLG');
    });

    test('allows up to 2 vehicles on free plan and blocks 3rd until Pro Pass unlocked',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));

      expect(ctrl.vehicles.length, 1);
      expect(ctrl.isProUnlocked, isFalse);
      expect(ctrl.canAddMoreVehicles, isTrue);

      // 2nd vehicle is allowed on Free plan
      final secondAdded = await ctrl.addVehicle(
        name: 'Toyota Avanza',
        plateNumber: 'B 9999 GLG',
        type: VehicleType.car,
        odometerKm: 32000,
        taxDueDate: DateTime(2027, 1, 10),
      );
      expect(secondAdded, isTrue);
      expect(ctrl.vehicles.length, 2);
      expect(ctrl.canAddMoreVehicles, isFalse);

      // Attempting to add 3rd vehicle while free returns false
      final blocked = await ctrl.addVehicle(
        name: 'Yamaha NMAX',
        plateNumber: 'B 8888 GLG',
        type: VehicleType.motorcycle,
        odometerKm: 5000,
        taxDueDate: DateTime(2027, 2, 10),
      );
      expect(blocked, isFalse);
      expect(ctrl.vehicles.length, 2);

      // Unlock Pro Pass and add 3rd vehicle
      await ctrl.setProUnlocked(true);
      expect(ctrl.canAddMoreVehicles, isTrue);

      final added = await ctrl.addVehicle(
        name: 'Yamaha NMAX',
        plateNumber: 'B 8888 GLG',
        type: VehicleType.motorcycle,
        odometerKm: 5000,
        taxDueDate: DateTime(2027, 2, 10),
      );
      expect(added, isTrue);
      expect(ctrl.vehicles.length, 3);
      expect(ctrl.activeVehicle?.name, 'Yamaha NMAX');

      // Re-instantiate controller to confirm SharedPreferences persistence
      final reloaded = GarageController();
      await reloaded.init(now: DateTime(2026, 5, 10));
      expect(reloaded.isProUnlocked, isTrue);
      expect(reloaded.vehicles.length, 3);
      expect(reloaded.activeVehicle?.plateNumber, 'B 8888 GLG');
    });

    test('computes fuel economy (km/L), cost/km, and bumps vehicle odometer',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));
      await ctrl.setProUnlocked(true);

      await ctrl.addVehicle(
        name: 'Yamaha NMAX',
        plateNumber: 'D 1111 ABC',
        type: VehicleType.motorcycle,
        odometerKm: 1000,
        taxDueDate: DateTime(2027, 1, 1),
      );
      final vid = ctrl.activeVehicle!.id;

      await ctrl.addFuelEntry(
        vehicleId: vid,
        odometerKm: 1000,
        liters: 5.0,
        totalCost: 65000,
        fuelType: 'Pertamax',
        date: DateTime(2026, 5, 1),
      );
      await ctrl.addFuelEntry(
        vehicleId: vid,
        odometerKm: 1200,
        liters: 5.0,
        totalCost: 65000,
        fuelType: 'Pertamax',
        date: DateTime(2026, 5, 8),
      );

      final analytics = ctrl.computeFuelAnalytics(vid);
      expect(analytics.avgKmPerLiter, closeTo(40.0, 0.01));
      expect(analytics.avgCostPerKm, closeTo(325.0, 0.01));
      expect(ctrl.activeVehicle?.odometerKm, 1200);
    });

    test('evaluates health status (safe / soon / overdue) and STNK countdown',
        () async {
      final now = DateTime(2026, 5, 10);
      final ctrl = await _createPopulatedTestController(now);
      await ctrl.setProUnlocked(true);

      await ctrl.addVehicle(
        name: 'Honda Brio',
        plateNumber: 'B 7777 CAR',
        type: VehicleType.car,
        odometerKm: 20500,
        taxDueDate: now.subtract(const Duration(days: 3)),
      );
      final vid = ctrl.activeVehicle!.id;

      await ctrl.addServiceEntry(
        vehicleId: vid,
        category: ServiceCategory.oil,
        title: 'Ganti Oli',
        odometerKm: 15000,
        cost: 450000,
        nextIntervalKm: 5000,
        nextIntervalMonths: 6,
        date: now.subtract(const Duration(days: 40)),
      );
      await ctrl.addServiceEntry(
        vehicleId: vid,
        category: ServiceCategory.routine,
        title: 'Servis Berkala',
        odometerKm: 11000,
        cost: 800000,
        nextIntervalKm: 10000,
        nextIntervalMonths: 6,
        date: now.subtract(const Duration(days: 30)),
      );
      await ctrl.addServiceEntry(
        vehicleId: vid,
        category: ServiceCategory.brakesTires,
        title: 'Cek Rem & Ban',
        odometerKm: 18000,
        cost: 250000,
        nextIntervalKm: 15000,
        nextIntervalMonths: 12,
        date: now.subtract(const Duration(days: 15)),
      );

      final items = ctrl.computeHealthItems(ctrl.activeVehicle!, now: now);
      final byKey = {for (final i in items) i.keyId: i};

      expect(byKey['oil']?.level, HealthLevel.overdue);
      expect(byKey['routine']?.level, HealthLevel.soon);
      expect(byKey['brakesTires']?.level, HealthLevel.safe);
      expect(byKey['stnk']?.level, HealthLevel.overdue);
      expect(byKey['stnk']?.daysRemaining, -3);
    });

    test('exports resale Service Book summary in Indonesian and English',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));
      final v = ctrl.activeVehicle!;

      final exportId = ctrl.buildServiceBookExport(v, now: DateTime(2026, 5, 10));
      expect(exportId, contains('BUKU SERVIS DIGITAL'));
      expect(exportId, contains(v.name));
      expect(exportId, contains(v.plateNumber));

      await ctrl.setLanguage(AppLanguage.en);
      await ctrl.setCurrency(AppCurrency.usd);
      final exportEn = ctrl.buildServiceBookExport(v, now: DateTime(2026, 5, 10));
      expect(exportEn, contains('DIGITAL SERVICE BOOK'));
      expect(exportEn, contains('\$'));
    });

    test('manages garage stock & tools, auto-deducts stock on service, and enforces free limit',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));

      expect(ctrl.inventoryItems.length, 3);
      final oilItem = ctrl.inventoryItems
          .firstWhere((i) => i.name == 'Oli Mesin SPX2 0.8L');
      final toolItem = ctrl.inventoryItems
          .firstWhere((i) => i.name == 'Kunci Sok Set 8–24mm');
      expect(oilItem.quantity, 2);

      // Log service using stock item -> auto-deducts quantity by 1
      await ctrl.addServiceEntry(
        vehicleId: ctrl.activeVehicle!.id,
        category: ServiceCategory.oil,
        title: 'Ganti Oli Mandiri',
        odometerKm: 14700,
        cost: 68000,
        consumedItemIds: [oilItem.id],
      );
      final afterOil =
          ctrl.inventoryItems.firstWhere((i) => i.id == oilItem.id);
      expect(afterOil.quantity, 1);
      expect(afterOil.isLowStock, isTrue);

      // Loan & return tool
      await ctrl.loanTool(toolItem.id, 'Budi', now: DateTime(2026, 5, 10));
      var tool = ctrl.inventoryItems.firstWhere((i) => i.id == toolItem.id);
      expect(tool.isBorrowed, isTrue);
      expect(tool.borrowedBy, 'Budi');

      await ctrl.returnTool(toolItem.id);
      tool = ctrl.inventoryItems.firstWhere((i) => i.id == toolItem.id);
      expect(tool.isBorrowed, isFalse);

      // Add up to 10 items on free plan, 11th blocked until Pro Pass
      for (int i = 4; i <= 10; i++) {
        expect(
          await ctrl.addInventoryItem(
            name: 'Item Garasi #$i',
            type: i.isEven ? InventoryType.consumable : InventoryType.tool,
            quantity: 1,
          ),
          isTrue,
        );
      }
      expect(ctrl.inventoryItems.length, 10);
      expect(ctrl.canAddMoreInventory, isFalse);
      expect(
        await ctrl.addInventoryItem(
          name: 'Dongkrak',
          type: InventoryType.tool,
          quantity: 1,
        ),
        isFalse,
      );

      await ctrl.setProUnlocked(true);
      expect(
        await ctrl.addInventoryItem(
          name: 'Dongkrak',
          type: InventoryType.tool,
          quantity: 1,
        ),
        isTrue,
      );
      expect(ctrl.inventoryItems.length, 11);
    });

    test('exports and restores offline JSON backup safely', () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));
      await ctrl.setProUnlocked(true);
      await ctrl.addVehicle(
        name: 'Honda Civic',
        plateNumber: 'B 2026 CVC',
        type: VehicleType.car,
        odometerKm: 55000,
        taxDueDate: DateTime(2027, 6, 1),
      );
      await ctrl.addInventoryItem(
        name: 'Filter Oli Civic',
        type: InventoryType.consumable,
        quantity: 3,
      );

      final backupJson = ctrl.exportBackupJson(now: DateTime(2026, 5, 10));
      expect(backupJson, contains('"app": "GarageLog"'));
      expect(backupJson, contains('Honda Civic'));
      expect(backupJson, contains('Filter Oli Civic'));

      expect(await ctrl.importBackupJson('not-json'), isFalse);
      expect(await ctrl.importBackupJson('{"app":"OtherApp"}'), isFalse);

      SharedPreferences.setMockInitialValues({});
      final fresh = GarageController();
      await fresh.init(now: DateTime(2026, 5, 10));
      expect(fresh.needsInitialSetup, isTrue);

      final restored = await fresh.importBackupJson(backupJson);
      expect(restored, isTrue);
      expect(fresh.needsInitialSetup, isFalse);
      expect(fresh.vehicles.length, 2);
      expect(fresh.activeVehicle?.name, 'Honda Civic');
      expect(
        fresh.inventoryItems.any((i) => i.name == 'Filter Oli Civic'),
        isTrue,
      );
    });

    test('parses Indonesian & English workshop receipts automatically offline', () {
      const idStrings = AppStrings(AppLanguage.id, AppCurrency.idr);
      const idReceipt = '''
AHASS MOTOR MANDIRI
Jl. Merdeka No. 10
KM : 15.240
1. Oli Mesin SPX2 0.8L     Rp 68.000
2. Servis CVT & Roller     Rp 95.000
GRAND TOTAL                Rp 163.000
''';
      final parsedId = ReceiptParser.parse(idReceipt, idStrings);
      expect(parsedId.workshop, 'AHASS MOTOR MANDIRI');
      expect(parsedId.odometerKm, 15240);
      expect(parsedId.totalCost, closeTo(163000, 0.01));
      expect(parsedId.category, ServiceCategory.oil);
      expect(parsedId.partBrand, 'AHM Oil');
      expect(parsedId.title, contains('Oli Mesin SPX2'));

      const enStrings = AppStrings(AppLanguage.en, AppCurrency.usd);
      const enReceipt = '''
PRECISION AUTO CARE
ODO: 25400 km
1. Brake Pad Replacement   \$120.50
2. Tire Balancing          \$35.00
GRAND TOTAL                \$155.50
''';
      final parsedEn = ReceiptParser.parse(enReceipt, enStrings);
      expect(parsedEn.workshop, 'PRECISION AUTO CARE');
      expect(parsedEn.odometerKm, 25400);
      expect(parsedEn.totalCost, closeTo(155.50, 0.01));
      expect(parsedEn.category, ServiceCategory.brakesTires);
    });

    test('ranks most frequently used sparepart brands per unit and across garage',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));
      final vid = ctrl.activeVehicle!.id;

      var top = ctrl.computeTopSparepartBrands(vehicleId: vid);
      expect(top.first.brand, 'AHM Oil');
      expect(top.first.usageCount, 2);

      for (int i = 0; i < 3; i++) {
        await ctrl.addServiceEntry(
          vehicleId: vid,
          category: ServiceCategory.oil,
          title: 'Ganti Oli Motul Scooter LE',
          odometerKm: 15000 + (i * 2000),
          cost: 120000,
        );
      }

      top = ctrl.computeTopSparepartBrands(vehicleId: vid);
      expect(top.first.brand, 'Motul');
      expect(top.first.usageCount, 3);
      expect(top.first.totalSpend, closeTo(360000, 0.01));
    });

    test('resets fuel & service history and recreates baselines when vehicle type changes',
        () async {
      final now = DateTime(2026, 5, 10);
      final ctrl = await _createPopulatedTestController(now);
      await ctrl.setProUnlocked(true);

      // Add fuel to primary motorcycle
      final moto = ctrl.activeVehicle!;
      await ctrl.addFuelEntry(
        vehicleId: moto.id,
        odometerKm: 14700,
        liters: 4.5,
        totalCost: 60000,
        fuelType: 'Pertamax',
        date: now,
      );

      // Add a second vehicle to ensure its logs remain untouched
      await ctrl.addVehicle(
        name: 'Honda Brio',
        plateNumber: 'B 9999 CAR',
        type: VehicleType.car,
        odometerKm: 20000,
        taxDueDate: now.add(const Duration(days: 120)),
      );
      final otherCar = ctrl.activeVehicle!;
      await ctrl.addFuelEntry(
        vehicleId: otherCar.id,
        odometerKm: 20100,
        liters: 25.0,
        totalCost: 325000,
        fuelType: 'Pertamax',
        date: now,
      );

      // Editing name/odometer without changing type preserves existing logs
      await ctrl.selectVehicle(moto.id);
      await ctrl.updateVehicle(
        moto.copyWith(name: 'Honda Vario 160 Custom', odometerKm: 14800),
        now: now,
      );
      expect(ctrl.fuelEntriesFor(moto.id).length, 1);
      expect(ctrl.serviceEntriesFor(moto.id).length, 3);

      // Changing type from motorcycle -> car resets fuel & old services and creates 3 car baselines
      await ctrl.updateVehicle(
        moto.copyWith(
          name: 'Toyota Avanza',
          type: VehicleType.car,
          odometerKm: 15000,
        ),
        now: now,
      );

      expect(ctrl.fuelEntriesFor(moto.id), isEmpty);
      final newServices = ctrl.serviceEntriesFor(moto.id);
      expect(newServices.length, 3);
      expect(newServices.every((s) => s.cost == 0), isTrue);
      expect(newServices.every((s) => s.odometerKm == 15000), isTrue);

      final oilBaseline =
          newServices.firstWhere((s) => s.category == ServiceCategory.oil);
      final routineBaseline =
          newServices.firstWhere((s) => s.category == ServiceCategory.routine);
      final brakesBaseline = newServices
          .firstWhere((s) => s.category == ServiceCategory.brakesTires);
      expect(oilBaseline.nextIntervalKm, 5000);
      expect(routineBaseline.nextIntervalKm, 10000);
      expect(brakesBaseline.nextIntervalKm, 15000);
      expect(ctrl.masterProfile.oilIntervalKm, 5000);

      // Other vehicle's fuel logs must stay intact
      expect(ctrl.fuelEntriesFor(otherCar.id).length, 1);
    });

    test('separates fuel spend and service spend for this month and all time',
        () async {
      final now = DateTime(2026, 5, 10);
      final ctrl = await _createPopulatedTestController(now);
      final vid = ctrl.activeVehicle!.id;

      // Add fuel entries in current month & previous month
      await ctrl.addFuelEntry(
        vehicleId: vid,
        odometerKm: 14700,
        liters: 4.0,
        totalCost: 52000,
        fuelType: 'Pertamax',
        date: DateTime(2026, 5, 2),
      );
      await ctrl.addFuelEntry(
        vehicleId: vid,
        odometerKm: 14850,
        liters: 3.5,
        totalCost: 48000,
        fuelType: 'Pertamax',
        date: DateTime(2026, 4, 15),
      );

      // Add service entry in current month (populated helper has 3 older services = 355000)
      await ctrl.addServiceEntry(
        vehicleId: vid,
        category: ServiceCategory.other,
        title: 'Ganti Kampas Rem',
        odometerKm: 14860,
        cost: 85000,
        date: DateTime(2026, 5, 5),
      );

      final summary = ctrl.computeSpendSummary(vid, now: now);
      expect(summary.monthFuel, closeTo(52000, 0.01));
      expect(summary.monthFuelCount, 1);
      expect(summary.allTimeFuel, closeTo(100000, 0.01));
      expect(summary.allTimeFuelCount, 2);

      expect(summary.monthService, closeTo(85000, 0.01));
      expect(summary.monthServiceCount, 1);
      expect(summary.allTimeService, closeTo(440000, 0.01));
      expect(summary.allTimeServiceCount, 4);

      expect(summary.monthTotal, closeTo(137000, 0.01));
      expect(summary.allTimeTotal, closeTo(540000, 0.01));
    });

    test('formats currency directly in selected IDR or USD without auto-conversion',
        () async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));

      expect(ctrl.strings.formatCurrency(160000), 'Rp 160.000');

      await ctrl.setCurrency(AppCurrency.usd);
      expect(ctrl.strings.formatCurrency(45.5), '\$45.50');
      expect(ctrl.strings.formatEditableAmount(45.5), '45.50');
    });

    test('schedules upcoming offline STNK & service push reminders', () async {
      final now = DateTime(2026, 5, 10, 8, 0);
      final ctrl = await _createPopulatedTestController(now);

      final reminders = ctrl.buildUpcomingReminders(now: now);
      expect(reminders, isNotEmpty);
      expect(
        reminders.any((r) => r.title.contains('Pajak STNK')),
        isTrue,
      );

      final testDispatch =
          await ctrl.triggerTestReminderNotification(now: now);
      expect(testDispatch.title, contains('Honda Vario 160 ABS'));
      expect(testDispatch.body, isNotEmpty);
    });

    test('resolves AdMob production IDs in release mode and Google test IDs in debug mode',
        () {
      expect(AdConfig.androidAppId, 'ca-app-pub-9171274707010006~2398578292');
      expect(AdConfig.iosAppId, 'ca-app-pub-9171274707010006~2557967188');

      expect(
        AdConfig.resolveBannerUnitId(isReleaseMode: true, isIos: false),
        'ca-app-pub-9171274707010006/3819471178',
      );
      expect(
        AdConfig.resolveNativeUnitId(isReleaseMode: true, isIos: false),
        'ca-app-pub-9171274707010006/5681161843',
      );
      expect(
        AdConfig.resolveInterstitialUnitId(isReleaseMode: true, isIos: false),
        'ca-app-pub-9171274707010006/4422173612',
      );
      expect(
        AdConfig.resolveInterstitialUnitId(isReleaseMode: true, isIos: true),
        isNull,
      );
      expect(
        AdConfig.resolveInterstitialUnitId(
          isReleaseMode: true,
          useTestAds: true,
          isIos: false,
        ),
        AdConfig.androidTestInterstitialUnitId,
      );
      expect(
        AdConfig.resolveInterstitialUnitId(
          isReleaseMode: false,
          isIos: true,
        ),
        AdConfig.iosTestInterstitialUnitId,
      );
      expect(
        AdConfig.resolveBannerUnitId(isReleaseMode: true, isIos: true),
        'ca-app-pub-9171274707010006/8931803843',
      );
      expect(
        AdConfig.resolveNativeUnitId(isReleaseMode: true, isIos: true),
        'ca-app-pub-9171274707010006/3639948711',
      );

      // Release builds with USE_TEST_ADS=true safely use Google test IDs
      expect(
        AdConfig.resolveBannerUnitId(
          isReleaseMode: true,
          useTestAds: true,
          isIos: false,
        ),
        AdConfig.androidTestBannerUnitId,
      );
      expect(
        AdConfig.resolveNativeUnitId(
          isReleaseMode: true,
          useTestAds: true,
          isIos: false,
        ),
        AdConfig.androidTestNativeUnitId,
      );
      expect(
        AdConfig.resolveBannerUnitId(
          isReleaseMode: true,
          useTestAds: true,
          isIos: true,
        ),
        AdConfig.iosTestBannerUnitId,
      );
      expect(
        AdConfig.resolveNativeUnitId(
          isReleaseMode: true,
          useTestAds: true,
          isIos: true,
        ),
        AdConfig.iosTestNativeUnitId,
      );

      // Debug builds always use official Google test IDs
      expect(
        AdConfig.resolveBannerUnitId(isReleaseMode: false, isIos: false),
        AdConfig.androidTestBannerUnitId,
      );
      expect(
        AdConfig.resolveNativeUnitId(isReleaseMode: false, isIos: false),
        AdConfig.androidTestNativeUnitId,
      );
      expect(
        AdConfig.resolveBannerUnitId(isReleaseMode: false, isIos: true),
        AdConfig.iosTestBannerUnitId,
      );
      expect(IapConfig.proPassProductId, 'garagelog_pro_pass');
    });
  });

  group('GarageLogApp UI smoke tests', () {
    testWidgets('shows branded splash screen while controller is loading',
        (WidgetTester tester) async {
      final ctrl = GarageController(); // Not initialized yet -> isLoaded == false
      await tester.pumpWidget(GarageLogApp(controller: ctrl));
      await tester.pump();

      expect(find.byType(BrandedSplashScreen), findsOneWidget);
    });

    testWidgets('shows first-install master data form, auto-uppercases plate, and enters dashboard',
        (WidgetTester tester) async {
      final ctrl = GarageController();
      await ctrl.init(now: DateTime(2026, 5, 10));

      await tester.pumpWidget(GarageLogApp(controller: ctrl));
      await tester.pumpAndSettle();

      // Fresh install shows FirstRunSetupScreen with direct currency selector
      expect(find.text('Selamat Datang di GarageLog'), findsOneWidget);
      expect(find.byKey(const Key('setup_currency_selector')), findsOneWidget);
      expect(find.text('100% Offline'), findsNothing);
      expect(find.text('Lewati & Coba Data Contoh'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('setup_garage_name_field')),
        'Garasi Izat',
      );
      await tester.enterText(
        find.byKey(const Key('setup_workshop_field')),
        'Bengkel Jaya',
      );

      final setupScrollable = find.byType(Scrollable).first;

      await tester.scrollUntilVisible(
        find.byKey(const Key('setup_vehicle_name_field')),
        200,
        scrollable: setupScrollable,
      );
      await tester.enterText(
        find.byKey(const Key('setup_vehicle_name_field')),
        'Yamaha Aerox 155',
      );
      // Enter lowercase plate -> UpperCaseTextFormatter converts immediately!
      await tester.enterText(
        find.byKey(const Key('setup_plate_field')),
        'b 5555 glg',
      );
      await tester.pump();
      expect(find.text('B 5555 GLG'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('setup_odo_field')),
        '8500',
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('setup_submit_btn')),
        250,
        scrollable: setupScrollable,
      );
      await tester.tap(find.byKey(const Key('setup_submit_btn')));
      await tester.pumpAndSettle();

      // Should transition to Dashboard with clean garage name header (no "100% Offline")
      expect(find.text('Catatan Pengeluaran'), findsOneWidget);
      expect(find.text('Garasi Izat'), findsOneWidget);
      expect(find.textContaining('100% Offline'), findsNothing);
      expect(find.text('Yamaha Aerox 155'), findsOneWidget);
      expect(find.text('B 5555 GLG'), findsOneWidget);
      expect(find.text('8.500 km'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Kesehatan Kendaraan'),
        200,
      );
      expect(find.text('Kesehatan Kendaraan'), findsOneWidget);
    });

    testWidgets('renders dashboard, switches ID/EN & Rp/\$, gates 2nd vehicle, and shows Stock & Backup without demo reset',
        (WidgetTester tester) async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));

      await tester.pumpWidget(GarageLogApp(controller: ctrl));
      await tester.pumpAndSettle();

      expect(find.text('GarageLog'), findsOneWidget);
      expect(find.text('Catatan Pengeluaran'), findsOneWidget);
      expect(find.byKey(const Key('dashboard_fuel_spend_card')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_service_spend_card')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_total_spend_card')), findsOneWidget);
      expect(find.text('Uang Bensin'), findsOneWidget);
      expect(find.text('Uang Servis'), findsOneWidget);
      expect(find.text('ID'), findsOneWidget);
      expect(find.textContaining('100% Offline'), findsNothing);

      // Switch expense summary period to All Time -> shows populated 355.000 service total
      await tester.tap(find.byKey(const Key('spend_period_all_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Rp 355.000'), findsWidgets);

      // Open language picker and switch to English
      await tester.tap(find.byKey(const Key('lang_toggle_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lang_option_en')));
      await tester.pumpAndSettle();
      expect(find.text('Expense Summary'), findsOneWidget);
      expect(find.text('Fuel Spend'), findsOneWidget);
      expect(find.text('Service Spend'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Vehicle Health'),
        200,
      );
      expect(find.text('Vehicle Health'), findsOneWidget);

      // Navigate to Garage tab, add 2nd free vehicle, then tap Add Vehicle (3rd) -> shows Pro Pass modal
      await tester.tap(find.text('Garage'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Sample Data'), findsNothing);
      expect(find.text('Muat Ulang Data Contoh'), findsNothing);

      await ctrl.addVehicle(
        name: 'Toyota Avanza',
        plateNumber: 'B 7777 AVZ',
        type: VehicleType.car,
        odometerKm: 22000,
        taxDueDate: DateTime(2027, 1, 10),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add_vehicle_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Upgrade to GarageLog Pro Pass'), findsOneWidget);
      expect(find.byKey(const Key('pro_buy_button')), findsOneWidget);
      expect(find.byKey(const Key('pro_restore_button')), findsOneWidget);
      expect(find.byKey(const Key('dev_pro_toggle_button')), findsNothing);

      await tester.tap(find.byKey(const Key('sheet_close_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('garage_subtab_stock')));
      await tester.pumpAndSettle();
      expect(find.text('Oli Mesin SPX2 0.8L'), findsOneWidget);

      final garageScrollable = find.descendant(
        of: find.byType(GarageTab),
        matching: find.byType(Scrollable),
      );

      await tester.scrollUntilVisible(
        find.text('Kunci Sok Set 8–24mm'),
        200,
        scrollable: garageScrollable,
      );
      expect(find.text('Kunci Sok Set 8–24mm'), findsOneWidget);

      // Backup & Restore button is removed from Garage tab
      expect(find.byKey(const Key('open_backup_restore_btn')), findsNothing);

      await tester.scrollUntilVisible(
        find.byKey(const Key('open_about_privacy_btn')),
        200,
        scrollable: garageScrollable,
      );
      await tester.tap(find.byKey(const Key('open_about_privacy_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Google AdMob Advertising'), findsOneWidget);
      expect(find.textContaining('1.0.1'), findsOneWidget);
      expect(find.textContaining('izatsidrati@gmail.com'), findsNothing);
    });

    testWidgets('auto-fills service form, closes popups, displays Top Brands, and hides test notification UI',
        (WidgetTester tester) async {
      final ctrl = await _createPopulatedTestController(DateTime(2026, 5, 10));

      await tester.pumpWidget(GarageLogApp(controller: ctrl));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('appbar_test_notif_btn')), findsNothing);

      await tester.tap(find.byKey(const Key('dashboard_quick_service_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('smart_paste_receipt_btn')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('load_sample_receipt_btn')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('paste_receipt_text_field')),
        'AHASS MOTOR MANDIRI\nKM : 14800\n1. Oli Mesin SPX2 0.8L Rp 68.000\n2. Servis CVT Rp 95.000\nGRAND TOTAL Rp 163.000',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('parse_receipt_submit_btn')));
      await tester.pumpAndSettle();

      expect(find.text('163000'), findsOneWidget);
      expect(
        find.textContaining('Oli Mesin SPX2'),
        findsWidgets,
      );

      // Close service sheet using the explicit Close (X) button
      await tester.tap(find.byKey(const Key('sheet_close_btn')));
      await tester.pumpAndSettle();

      // Open Quick Fuel sheet and verify Close (X) button dismisses it too
      await tester.tap(find.byKey(const Key('dashboard_quick_fuel_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sheet_close_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('sheet_close_btn')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('top_brands_dashboard_card')),
        250,
      );
      expect(find.text('Merek Sparepart Favorit'), findsOneWidget);
      expect(find.text('AHM Oil'), findsOneWidget);
      expect(find.text('Favorit #1'), findsOneWidget);

      await tester.tap(find.text('Garasi'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('test_notification_btn')), findsNothing);
    });
  });
}
