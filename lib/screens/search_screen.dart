import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:wayfinder/data/journey_provider.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/theme.dart';
import 'package:wayfinder/screens/stop_picker_sheet.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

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

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: context.primaryText, size: 24),
                    onPressed: () => context.pop(),
                  ),
                  Text('PLAN YOUR TRIP', style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: context.primaryText)),
                  const SizedBox(width: 48), // balance space
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  border: Border.all(color: context.dividerColor),
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        InputField(
                          label: 'FROM',
                          icon: Icons.my_location_rounded,
                          hint: journey.source?.name ?? 'Pick source stop',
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
                        const SizedBox(height: AppSpacing.lg),
                        InputField(
                          label: 'TO',
                          icon: Icons.location_on_rounded,
                          hint: journey.destination?.name ?? 'Pick destination stop',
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
                      ],
                    ),
                    Positioned(
                      left: 26,
                      top: 54,
                      child: Container(
                        width: 2,
                        height: 40,
                        color: context.primaryColor,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 40, // center between inputs
                      child: GestureDetector(
                        onTap: journey.swap,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: context.backgroundColor,
                            border: Border.all(color: context.primaryColor),
                          ),
                          alignment: Alignment.center,
                          child: Icon(Icons.swap_vert_rounded, color: context.primaryColor, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              GestureDetector(
                onTap: () => context.push('/routes'),
                child: Container(
                  height: 56,
                  color: context.primaryColor,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_rounded, color: context.onPrimaryColor, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Text('FIND BEST ROUTE', style: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: context.onPrimaryColor)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('RECENT DESTINATIONS', style: context.textStyles.labelSmall?.bold.withColor(context.secondaryText)),
              const SizedBox(height: AppSpacing.md),
              Column(
                children: const [
                  RecentLocation(title: 'Central Station', subtitle: 'Platform 4, Sector 12'),
                  RecentLocation(title: 'Tech Park South', subtitle: 'Main Gate, Innovation Way'),
                  RecentLocation(title: 'Public Library', subtitle: 'Street 5, Downtown'),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        border: Border.all(color: context.dividerColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.home_rounded, color: context.primaryColor, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Text('HOME', style: context.textStyles.labelMedium?.bold.withColor(context.primaryText)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        border: Border.all(color: context.dividerColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.work_rounded, color: context.primaryColor, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Text('WORK', style: context.textStyles.labelMedium?.bold.withColor(context.primaryText)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  border: Border(left: BorderSide(color: context.primaryColor, width: 4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: context.primaryColor, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'AI Insight: Traffic is 12% lower than usual on Route A → B. High bus availability.',
                        style: context.textStyles.bodySmall?.withColor(context.secondaryText).copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InputField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String hint;
  final VoidCallback? onTap;

  const InputField({
    super.key,
    required this.label,
    required this.icon,
    required this.hint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textStyles.labelSmall?.bold.withColor(context.primaryColor)),
        const SizedBox(height: AppSpacing.xs),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              border: Border.all(color: context.primaryColor),
            ),
            child: Row(
              children: [
                Icon(icon, color: context.primaryColor, size: 20),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    hint,
                    style: context.textStyles.bodyMedium?.withColor(onTap == null ? context.hintColor : context.primaryText),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.expand_more_rounded, color: context.hintColor, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RecentLocation extends StatelessWidget {
  final String title;
  final String subtitle;

  const RecentLocation({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.dividerColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, color: context.secondaryText, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: context.primaryText)),
                const SizedBox(height: 2),
                Text(subtitle, style: context.textStyles.bodySmall?.withColor(context.secondaryText)),
              ],
            ),
          ),
          Icon(Icons.north_west_rounded, color: context.hintColor, size: 18),
        ],
      ),
    );
  }
}
