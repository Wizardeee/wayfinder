import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:wayfinder/data/journey_provider.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/theme.dart';
import 'package:wayfinder/screens/stop_picker_sheet.dart';

class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  Future<void> _pickStop({required BuildContext context, required String title, required List<Stop> stops, required Stop? selected, required ValueChanged<Stop> onSelected}) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StopPickerSheet(title: title, stops: stops, selected: selected, onSelected: onSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final journey = context.watch<JourneyProvider>();
    final options = journey.options;
    final recommended = journey.recommended;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.dividerColor)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: context.primaryText, size: 24),
                    onPressed: () => context.pop(),
                  ),
                  Text('ROUTE OPTIONS', style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: context.primaryText)),
                  IconButton(
                    icon: Icon(Icons.tune_rounded, color: context.primaryText, size: 24),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      margin: const EdgeInsets.all(AppSpacing.lg),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        border: Border.all(color: context.dividerColor),
                      ),
                      child: Column(
                        children: [
                          InputNode(
                            label: 'SOURCE',
                            value: journey.source?.name ?? 'Select source',
                            color: context.primaryColor,
                            isStart: true,
                            onTap: journey.isLoading || journey.stops.isEmpty
                                ? null
                                : () => _pickStop(
                                      context: context,
                                      title: 'Pick source stop',
                                      stops: journey.stops,
                                      selected: journey.source,
                                      onSelected: journey.setSource,
                                    ),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(left: 5),
                              height: 20,
                              decoration: BoxDecoration(
                                border: Border(left: BorderSide(color: context.dividerColor)),
                              ),
                            ),
                          ),
                          InputNode(
                            label: 'DESTINATION',
                            value: journey.destination?.name ?? 'Select destination',
                            color: context.accentColor,
                            isStart: false,
                            onTap: journey.isLoading || journey.stops.isEmpty
                                ? null
                                : () => _pickStop(
                                      context: context,
                                      title: 'Pick destination stop',
                                      stops: journey.stops,
                                      selected: journey.destination,
                                      onSelected: journey.setDestination,
                                    ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: journey.source == null || journey.destination == null ? null : journey.swap,
                                  child: Container(
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: context.backgroundColor,
                                      border: Border.all(color: context.dividerColor),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.swap_vert_rounded, color: context.primaryText, size: 18),
                                        const SizedBox(width: AppSpacing.sm),
                                        Text('SWAP', style: context.textStyles.labelLarge?.withColor(context.primaryText)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.lg, bottom: AppSpacing.lg),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      color: context.primaryColor,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_awesome_rounded, color: context.onPrimaryColor, size: 24),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('TransitFlow AI Suggestion', style: context.textStyles.labelSmall?.withColor(context.onPrimaryColor).copyWith(color: context.onPrimaryColor.withValues(alpha: 0.8))),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  recommended == null
                                      ? 'Pick a source & destination to see recommendations.'
                                      : 'Take Route ${recommended.route.id} via ${recommended.route.stops.map((s) => s.id).join(' → ')}. Crowd: ${recommended.crowdLevel}.',
                                  style: context.textStyles.bodySmall?.bold.withColor(context.onPrimaryColor),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('AVAILABLE PATHS', style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                          const SizedBox(height: AppSpacing.sm),
                          if (journey.isLoading)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                              child: Center(child: CircularProgressIndicator(color: context.primaryColor)),
                            )
                          else if (options.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(color: context.surfaceColor, border: Border.all(color: context.dividerColor)),
                              child: Text('No routes found for this pair. Try another destination.', style: context.textStyles.bodyMedium?.withColor(context.secondaryText)),
                            )
                          else
                            ...options.map((o) {
                              final isRec = recommended?.route.id == o.route.id;
                              final bestDuration = options.map((e) => e.durationMinutes).reduce((a, b) => a < b ? a : b);
                              return RouteCard(
                                id: o.route.id,
                                stops: o.route.stops.map((s) => s.id).join(' → '),
                                duration: o.durationMinutes.toString(),
                                crowdLevel: o.crowdLevel,
                                busCount: o.busesAvailable.toString(),
                                etaText: 'Next in ${o.nextEtaMinutes} mins',
                                isRecommended: isRec,
                                savingMetric: isRec && o.durationMinutes == bestDuration ? 'FASTEST' : null,
                              );
                            }),
                        ],
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(AppSpacing.lg),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        border: Border.all(color: context.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TRAVEL TIME COMPARISON (MIN)', style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height: 120,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                ..._buildBars(context, options),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        margin: const EdgeInsets.all(AppSpacing.lg),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        color: context.primaryText,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('CONFIRM SELECTED ROUTE', style: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.w900, color: context.backgroundColor)),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(Icons.arrow_forward_rounded, color: context.backgroundColor, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InputNode extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isStart;
  final VoidCallback? onTap;

  const InputNode({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.isStart,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 2),
            ),
            alignment: Alignment.center,
            child: isStart ? Container(width: 4, height: 4, color: color) : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(child: Text(value, style: context.textStyles.bodyMedium?.bold.withColor(context.primaryText), overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.expand_more_rounded, color: context.secondaryText, size: 18),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RouteCard extends StatelessWidget {
  final String id;
  final String stops;
  final String duration;
  final String crowdLevel;
  final String busCount;
  final String etaText;
  final bool isRecommended;
  final String? savingMetric;

  const RouteCard({
    super.key,
    required this.id,
    required this.stops,
    required this.duration,
    required this.crowdLevel,
    required this.busCount,
    required this.etaText,
    required this.isRecommended,
    this.savingMetric,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border.all(color: isRecommended ? context.primaryColor : context.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    color: isRecommended ? context.primaryColor : context.secondaryColor,
                    child: Text(id, style: context.textStyles.labelSmall?.bold.withColor(isRecommended ? context.onPrimaryColor : context.onSecondaryColor)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(stops, style: context.textStyles.bodyMedium?.bold.withColor(context.primaryText)),
                ],
              ),
              if (isRecommended)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: context.primaryColor,
                  child: Text('RECOMMENDED', style: context.textStyles.labelSmall?.bold.withColor(context.onPrimaryColor)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 16, color: context.secondaryText),
                      const SizedBox(width: AppSpacing.xs),
                      Text('$duration mins total', style: context.textStyles.bodySmall?.withColor(context.secondaryText)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(Icons.groups_rounded, size: 16, color: crowdLevel == 'High' ? context.errorColor : context.successColor),
                      const SizedBox(width: AppSpacing.xs),
                      Text('Crowd: $crowdLevel', style: context.textStyles.bodySmall?.withColor(crowdLevel == 'High' ? context.errorColor : context.successColor)),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$busCount buses available', style: context.textStyles.bodySmall?.withColor(context.primaryText)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(etaText, style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
                ],
              ),
            ],
          ),
          if (isRecommended && savingMetric != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.accentColor.withValues(alpha: 0.12),
                border: Border.all(color: context.accentColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 14, color: context.accentColor),
                  const SizedBox(width: AppSpacing.xs),
                  Text(savingMetric!, style: context.textStyles.labelSmall?.bold.withColor(context.accentColor)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

List<Widget> _buildBars(BuildContext context, List<RouteOption> options) {
  if (options.isEmpty) {
    return [
      _Bar(value: 0, max: 1, label: '-', color: context.dividerColor),
      _Bar(value: 0, max: 1, label: '-', color: context.dividerColor),
      _Bar(value: 0, max: 1, label: '-', color: context.dividerColor),
    ];
  }
  final max = options.map((e) => e.durationMinutes.toDouble()).reduce((a, b) => a > b ? a : b);
  final palette = [context.primaryColor, context.secondaryColor, context.errorColor];
  return List.generate(
    options.length.clamp(1, 3),
    (i) {
      final o = options[i];
      return _Bar(value: o.durationMinutes.toDouble(), max: max, label: o.route.id, color: palette[i % palette.length]);
    },
  );
}

class _Bar extends StatelessWidget {
  final double value;
  final double max;
  final String label;
  final Color color;

  const _Bar({
    required this.value,
    required this.max,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(value.toInt().toString(), style: context.textStyles.labelSmall?.withColor(context.primaryText)),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: (value / max) * 80,
          color: color,
        ),
        const SizedBox(height: 4),
        Text(label, style: context.textStyles.labelSmall?.withColor(context.secondaryText)),
      ],
    );
  }
}
