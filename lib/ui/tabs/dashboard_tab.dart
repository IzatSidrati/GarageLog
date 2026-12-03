import 'package:flutter/material.dart';

import '../../l10n/app_strings.dart';
import '../../models/health_status.dart';
import '../../models/service_entry.dart';
import '../../models/vehicle.dart';
import '../../services/interstitial_ad_service.dart';
import '../../state/garage_controller.dart';
import '../../theme/app_theme.dart';
import '../widgets/ad_native_widget.dart';
import '../widgets/add_service_sheet.dart';
import '../widgets/quick_fuel_sheet.dart';
import '../widgets/top_brands_card.dart';
import '../widgets/vehicle_form_sheet.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({
    super.key,
    required this.controller,
    required this.onNavigateToGarage,
  });

  final GarageController controller;
  final VoidCallback onNavigateToGarage;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  bool _spendAllTime = false;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final s = ctrl.strings;
    final vehicle = ctrl.activeVehicle;

    if (vehicle == null) {
      return _EmptyGarageState(
        strings: s,
        onAddVehicle: () => showVehicleFormSheet(
          context: context,
          controller: ctrl,
        ),
      );
    }

    final healthItems = ctrl.computeHealthItems(vehicle);
    final fuelAnalytics = ctrl.computeFuelAnalytics(vehicle.id);
    final spend = ctrl.computeSpendSummary(vehicle.id);

    final shownFuel = _spendAllTime ? spend.allTimeFuel : spend.monthFuel;
    final shownFuelCount =
        _spendAllTime ? spend.allTimeFuelCount : spend.monthFuelCount;
    final shownService =
        _spendAllTime ? spend.allTimeService : spend.monthService;
    final shownServiceCount =
        _spendAllTime ? spend.allTimeServiceCount : spend.monthServiceCount;
    final shownTotal = _spendAllTime ? spend.allTimeTotal : spend.monthTotal;

    final altFuelText = _spendAllTime
        ? '${s.thisMonthPrefix}: ${s.formatCurrency(spend.monthFuel, allowDecimalsForUsd: false)}'
        : '${s.allTimePrefix}: ${s.formatCurrency(spend.allTimeFuel, allowDecimalsForUsd: false)}';
    final altServiceText = _spendAllTime
        ? '${s.thisMonthPrefix}: ${s.formatCurrency(spend.monthService, allowDecimalsForUsd: false)}'
        : '${s.allTimePrefix}: ${s.formatCurrency(spend.allTimeService, allowDecimalsForUsd: false)}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _VehicleHeroCard(
          vehicle: vehicle,
          strings: s,
          onUpdateOdometer: () => _showUpdateOdometerDialog(context, vehicle),
          onEditVehicle: () => showVehicleFormSheet(
            context: context,
            controller: ctrl,
            editingVehicle: vehicle,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                key: const Key('dashboard_quick_fuel_btn'),
                onPressed: () async {
                  final saved = await showQuickFuelSheet(
                    context: context,
                    controller: ctrl,
                    vehicle: vehicle,
                  );
                  if (saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.fuelSaved)),
                    );
                    await InterstitialAdService.onRecordSaved(
                      context: context,
                      isProUnlocked: ctrl.isProUnlocked,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.racingOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.local_gas_station_rounded, size: 18),
                label: Text(
                  s.quickFuelCta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                key: const Key('dashboard_quick_service_btn'),
                onPressed: () async {
                  final saved = await showAddServiceSheet(
                    context: context,
                    controller: ctrl,
                    vehicle: vehicle,
                  );
                  if (saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.serviceSaved)),
                    );
                    await InterstitialAdService.onRecordSaved(
                      context: context,
                      isProUnlocked: ctrl.isProUnlocked,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                icon: const Icon(Icons.build_rounded, size: 18),
                label: Text(
                  s.quickServiceCta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Separated Expense Summary Header + Period Toggle (This Month / All Time)
        Row(
          children: [
            const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.brandNavy,
              size: 18,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                s.expenseSummaryTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              key: const Key('spend_period_toggle'),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _periodChip(
                    key: const Key('spend_period_month_btn'),
                    label: s.periodThisMonth,
                    selected: !_spendAllTime,
                    onTap: () => setState(() => _spendAllTime = false),
                  ),
                  _periodChip(
                    key: const Key('spend_period_all_btn'),
                    label: s.periodAllTime,
                    selected: _spendAllTime,
                    onTap: () => setState(() => _spendAllTime = true),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Row 1: Separate Fuel Spend & Service Spend Cards
        Row(
          children: [
            Expanded(
              child: _SpendCard(
                key: const Key('dashboard_fuel_spend_card'),
                icon: Icons.local_gas_station_rounded,
                accentColor: AppColors.emerald,
                title: s.fuelSpendTitle,
                amount: s.formatCurrency(shownFuel, allowDecimalsForUsd: false),
                countBadge: '$shownFuelCount${s.fuelCountSuffix}',
                secondaryText: altFuelText,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SpendCard(
                key: const Key('dashboard_service_spend_card'),
                icon: Icons.build_rounded,
                accentColor: AppColors.sky,
                title: s.serviceSpendTitle,
                amount:
                    s.formatCurrency(shownService, allowDecimalsForUsd: false),
                countBadge: '$shownServiceCount${s.serviceCountSuffix}',
                secondaryText: altServiceText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Row 2: Combined Total Expense Split + Fuel Economy
        Row(
          children: [
            Expanded(
              child: _TotalSpendCard(
                key: const Key('dashboard_total_spend_card'),
                title: s.totalExpenseTitle,
                totalText:
                    s.formatCurrency(shownTotal, allowDecimalsForUsd: false),
                fuelAmount: shownFuel,
                serviceAmount: shownService,
                fuelLabel: s.fuelSpendLabel,
                serviceLabel: s.serviceSpendLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiCard(
                icon: Icons.speed_rounded,
                iconColor: AppColors.racingOrange,
                title: s.avgEfficiency,
                value: fuelAnalytics.avgKmPerLiter != null
                    ? '${s.formatNumber(fuelAnalytics.avgKmPerLiter!)} km/L'
                    : '-- km/L',
                subtitle: fuelAnalytics.avgCostPerKm != null
                    ? '${s.formatCurrency(fuelAnalytics.avgCostPerKm!)}/km'
                    : s.noFuelDataShort,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Icon(Icons.health_and_safety_rounded,
                color: AppColors.racingOrange, size: 20),
            const SizedBox(width: 8),
            Text(
              s.vehicleHealthTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...healthItems.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _HealthStatusCard(
              item: item,
              strings: s,
              onTap: () async {
                if (item.isTax) {
                  await showVehicleFormSheet(
                    context: context,
                    controller: ctrl,
                    editingVehicle: vehicle,
                  );
                } else {
                  final saved = await showAddServiceSheet(
                    context: context,
                    controller: ctrl,
                    vehicle: vehicle,
                    initialCategory: item.category ?? ServiceCategory.oil,
                  );
                  if (saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.serviceSaved)),
                    );
                    await InterstitialAdService.onRecordSaved(
                      context: context,
                      isProUnlocked: ctrl.isProUnlocked,
                    );
                  }
                }
              },
            ),
          ),
        ),
        AdNativeWidget(isProUnlocked: ctrl.isProUnlocked),
        const SizedBox(height: 12),
        TopBrandsCard(
          controller: ctrl,
          activeVehicle: vehicle,
          onQuickLogService: () async {
            final saved = await showAddServiceSheet(
              context: context,
              controller: ctrl,
              vehicle: vehicle,
            );
            if (saved && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.serviceSaved)),
              );
              await InterstitialAdService.onRecordSaved(
                context: context,
                isProUnlocked: ctrl.isProUnlocked,
              );
            }
          },
        ),
      ],
    );
  }

  Widget _periodChip({
    Key? key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Future<void> _showUpdateOdometerDialog(
    BuildContext context,
    Vehicle vehicle,
  ) async {
    final ctrl = widget.controller;
    final s = ctrl.strings;
    final textCtrl =
        TextEditingController(text: vehicle.odometerKm.toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Row(
          children: [
            Expanded(child: Text(s.updateOdo)),
            IconButton(
              key: const Key('dialog_close_btn'),
              visualDensity: VisualDensity.compact,
              onPressed: () => Navigator.of(ctx).pop(),
              tooltip: s.close,
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ],
        ),
        content: TextField(
          controller: textCtrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            labelText: s.odometerLabel,
            prefixIcon: const Icon(Icons.speed_rounded),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final parsed = int.tryParse(textCtrl.text.trim());
              if (parsed != null && parsed >= 0) {
                await ctrl.updateActiveOdometer(parsed);
                if (ctx.mounted) Navigator.of(ctx).pop();
              }
            },
            child: Text(s.updateOdo),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), textCtrl.dispose);
  }
}

class _VehicleHeroCard extends StatelessWidget {
  const _VehicleHeroCard({
    required this.vehicle,
    required this.strings,
    required this.onUpdateOdometer,
    required this.onEditVehicle,
  });

  final Vehicle vehicle;
  final AppStrings strings;
  final VoidCallback onUpdateOdometer;
  final VoidCallback onEditVehicle;

  @override
  Widget build(BuildContext context) {
    final isMoto = vehicle.type == VehicleType.motorcycle;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.carbonHeroGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.racingOrange.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.racingOrange.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dual-Tone Logo Brand Accent Stripe (Deep Navy -> Vivid Orange)
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: AppColors.brandStripeGradient,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.brandNavy,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandNavy.withOpacity(0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        isMoto
                            ? Icons.two_wheeler_rounded
                            : Icons.directions_car_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehicle.name,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: AppColors.racingOrange
                                        .withOpacity(0.45),
                                  ),
                                ),
                                child: Text(
                                  vehicle.plateNumber,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.9,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isMoto ? strings.motorcycle : strings.car,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onEditVehicle,
                      icon: const Icon(
                        Icons.tune_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      tooltip: strings.editVehicle,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.currentOdometer.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.formatKm(vehicle.odometerKm),
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                fontFeatures: [FontFeature.tabularFigures()],
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: onUpdateOdometer,
                        style: TextButton.styleFrom(
                          backgroundColor:
                              AppColors.racingOrange.withOpacity(0.16),
                          foregroundColor: AppColors.racingOrange,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: AppColors.racingOrange.withOpacity(0.4),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.edit_rounded, size: 15),
                        label: Text(
                          strings.updateOdo,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendCard extends StatelessWidget {
  const _SpendCard({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.amount,
    required this.countBadge,
    required this.secondaryText,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String amount;
  final String countBadge;
  final String secondaryText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: accentColor),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$secondaryText • $countBadge',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalSpendCard extends StatelessWidget {
  const _TotalSpendCard({
    super.key,
    required this.title,
    required this.totalText,
    required this.fuelAmount,
    required this.serviceAmount,
    required this.fuelLabel,
    required this.serviceLabel,
  });

  final String title;
  final String totalText;
  final double fuelAmount;
  final double serviceAmount;
  final String fuelLabel;
  final String serviceLabel;

  @override
  Widget build(BuildContext context) {
    final total = fuelAmount + serviceAmount;
    final fuelPct = total > 0 ? (fuelAmount / total * 100).round() : 0;
    final servicePct = total > 0 ? (100 - fuelPct) : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: AppColors.brandNavy,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            totalText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 5,
              child: total > 0
                  ? Row(
                      children: [
                        if (fuelPct > 0)
                          Expanded(
                            flex: fuelPct,
                            child: Container(color: AppColors.emerald),
                          ),
                        if (servicePct > 0)
                          Expanded(
                            flex: servicePct,
                            child: Container(color: AppColors.sky),
                          ),
                      ],
                    )
                  : Container(color: AppColors.surfaceElevated),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total > 0 ? '$fuelLabel $fuelPct% • $serviceLabel $servicePct%' : '-',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthStatusCard extends StatelessWidget {
  const _HealthStatusCard({
    required this.item,
    required this.strings,
    required this.onTap,
  });

  final HealthStatusItem item;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = _badgeStyle(item.level, strings);
    final meta = _itemMeta(item, strings);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.level == HealthLevel.overdue
                ? AppColors.rose.withOpacity(0.5)
                : item.level == HealthLevel.soon
                    ? AppColors.amber.withOpacity(0.45)
                    : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: badge.color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(meta.icon, color: badge.color, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta.title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta.detail,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: badge.color.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: badge.color.withOpacity(0.45)),
                  ),
                  child: Text(
                    badge.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badge.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: item.level == HealthLevel.unknown ? 0.08 : item.progress,
                minHeight: 6,
                backgroundColor: AppColors.surfaceElevated,
                valueColor: AlwaysStoppedAnimation<Color>(badge.color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ({String label, Color color}) _badgeStyle(HealthLevel level, AppStrings s) {
    switch (level) {
      case HealthLevel.safe:
        return (label: s.statusSafe, color: AppColors.emerald);
      case HealthLevel.soon:
        return (label: s.statusSoon, color: AppColors.amber);
      case HealthLevel.overdue:
        return (label: s.statusOverdue, color: AppColors.rose);
      case HealthLevel.unknown:
        return (label: s.statusNoData, color: AppColors.textMuted);
    }
  }

  ({String title, String detail, IconData icon}) _itemMeta(
    HealthStatusItem item,
    AppStrings s,
  ) {
    if (item.isTax) {
      final days = item.daysRemaining ?? 0;
      final countdown = days >= 0
          ? '$days ${s.dueInDays} • ${s.formatDate(item.nextDueDate!)}'
          : '${s.overdueByDays} ${days.abs()} ${s.daysUnit} • ${s.formatDate(item.nextDueDate!)}';
      return (
        title: s.catStnk,
        detail: countdown,
        icon: Icons.event_available_rounded,
      );
    }

    IconData icon;
    String title;
    switch (item.category) {
      case ServiceCategory.oil:
        icon = Icons.oil_barrel_rounded;
        title = s.catOil;
        break;
      case ServiceCategory.routine:
        icon = Icons.settings_suggest_rounded;
        title = s.catRoutine;
        break;
      case ServiceCategory.brakesTires:
        icon = Icons.tire_repair_rounded;
        title = s.catBrakesTires;
        break;
      default:
        icon = Icons.build_rounded;
        title = s.catOther;
    }

    if (item.level == HealthLevel.unknown) {
      return (title: title, detail: s.tapToLog, icon: icon);
    }

    final parts = <String>[];
    if (item.kmRemaining != null) {
      if (item.kmRemaining! >= 0) {
        parts.add('${s.formatKm(item.kmRemaining!)} ${s.t('lagi', 'left')}');
      } else {
        parts.add(
          '${s.formatKm(item.kmRemaining!.abs())} ${s.t('lewat', 'overdue')}',
        );
      }
    }
    if (item.daysRemaining != null) {
      if (item.daysRemaining! >= 0) {
        parts.add('${item.daysRemaining} ${s.dueInDays}');
      } else {
        parts.add('${s.overdueByDays} ${item.daysRemaining!.abs()} ${s.daysUnit}');
      }
    }

    return (
      title: title,
      detail: parts.isNotEmpty ? parts.join(' • ') : s.tapToLog,
      icon: icon,
    );
  }
}

class _EmptyGarageState extends StatelessWidget {
  const _EmptyGarageState({
    required this.strings,
    required this.onAddVehicle,
  });

  final AppStrings strings;
  final VoidCallback onAddVehicle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.garage_outlined, size: 56, color: AppColors.sky),
            const SizedBox(height: 12),
            Text(
              strings.t(
                'Garasi masih kosong',
                'Your garage is empty',
              ),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: onAddVehicle,
              icon: const Icon(Icons.add_rounded),
              label: Text(strings.addVehicle),
            ),
          ],
        ),
      ),
    );
  }
}
