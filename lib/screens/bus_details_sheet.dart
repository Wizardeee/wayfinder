import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wayfinder/theme.dart';
import 'package:wayfinder/data/models.dart';

class BusDetailsSheet extends StatelessWidget {
  final Bus bus;

  const BusDetailsSheet({super.key, required this.bus});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border(top: BorderSide(color: context.dividerColor, width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 40,
              height: 4,
              color: context.dividerColor,
              margin: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
            ),
          ),
          // Top Action bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Icon(Icons.arrow_back_rounded, color: context.primaryText, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'TransitFlow | Bus ${bus.id}',
                    style: context.textStyles.titleMedium?.bold.withColor(context.primaryText),
                  ),
                ),
                Icon(Icons.share_rounded, color: context.secondaryText, size: 20),
              ],
            ),
          ),
          Divider(color: context.dividerColor, height: 1),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('BUS ID: ${bus.id}', style: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: context.primaryColor)),
                        const SizedBox(height: AppSpacing.xs),
                        Text('${bus.route.name}', style: context.textStyles.headlineSmall?.bold.withColor(context.primaryText)),
                      ],
                    ),
                    StatusBadge(
                      bg: context.backgroundColor,
                      borderColor: context.primaryColor,
                      label: 'LIVE',
                      textColor: context.primaryColor,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: context.backgroundColor,
                          border: Border.all(color: context.dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ETA TO YOU', style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                            const SizedBox(height: AppSpacing.xs),
                            Text('${bus.etaToNext.toString().padLeft(2, '0')} MIN', style: context.textStyles.titleLarge?.bold.withColor(context.primaryText)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: context.backgroundColor,
                          border: Border.all(color: context.dividerColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CROWD LEVEL', style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Icon(Icons.groups_rounded, color: bus.crowdLevel == 'High' ? context.errorColor : context.successColor, size: 18),
                                const SizedBox(width: AppSpacing.xs),
                                Text(bus.crowdLevel.toUpperCase(), style: context.textStyles.titleLarge?.bold.withColor(bus.crowdLevel == 'High' ? context.errorColor : context.successColor)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('ROUTE PROGRESS', style: context.textStyles.labelSmall?.bold.withColor(context.secondaryText)),
                const SizedBox(height: AppSpacing.md),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    children: List.generate(bus.route.stops.length, (index) {
                      final stop = bus.route.stops[index];
                      final isPassed = index < bus.currentStopIndex;
                      final isActive = index == bus.currentStopIndex;
                      final isLast = index == bus.route.stops.length - 1;
                      
                      String timeText = isActive ? 'Arriving in ${bus.etaToNext}m' : (isPassed ? 'Passed' : 'ETA ${bus.etaToNext + (index - bus.currentStopIndex) * 5}m');

                      return StopItem(
                        stopName: stop.name,
                        time: timeText,
                        isActive: isActive,
                        isLast: isLast,
                      );
                    }),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 56,
                        color: context.primaryColor,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.confirmation_number_rounded, color: context.onPrimaryColor, size: 20),
                            const SizedBox(width: AppSpacing.sm),
                            Text('RESERVE SEAT', style: context.textStyles.labelLarge?.bold.withColor(context.onPrimaryColor)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: context.dividerColor),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.notifications_active_rounded, color: context.primaryText, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final Color bg;
  final Color borderColor;
  final String label;
  final Color textColor;

  const StatusBadge({
    super.key,
    required this.bg,
    required this.borderColor,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: context.textStyles.labelSmall?.bold.withColor(textColor),
      ),
    );
  }
}

class StopItem extends StatelessWidget {
  final String stopName;
  final String time;
  final bool isActive;
  final bool isLast;

  const StopItem({
    super.key,
    required this.stopName,
    required this.time,
    required this.isActive,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                color: isActive ? context.primaryColor : context.dividerColor,
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 40,
                  color: isActive ? context.primaryColor : context.dividerColor,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stopName,
                style: context.textStyles.bodyMedium?.withColor(isActive ? context.primaryText : context.secondaryText).copyWith(fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                time,
                style: context.textStyles.labelSmall?.withColor(context.secondaryText),
              ),
              if (!isLast) const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ],
    );
  }
}
