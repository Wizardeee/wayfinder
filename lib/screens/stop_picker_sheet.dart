import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/theme.dart';

class StopPickerSheet extends StatefulWidget {
  final String title;
  final List<Stop> stops;
  final Stop? selected;
  final ValueChanged<Stop> onSelected;

  const StopPickerSheet({super.key, required this.title, required this.stops, required this.selected, required this.onSelected});

  @override
  State<StopPickerSheet> createState() => _StopPickerSheetState();
}

class _StopPickerSheetState extends State<StopPickerSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _controller.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.stops
        : widget.stops.where((s) => s.name.toLowerCase().contains(q) || s.id.toLowerCase().contains(q)).toList(growable: false);

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          border: Border(top: BorderSide(color: context.primaryColor, width: 4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(child: Text(widget.title, style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: context.primaryText))),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.close_rounded, color: context.primaryText),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.backgroundColor,
                  border: Border.all(color: context.dividerColor),
                ),
                child: TextField(
                  controller: _controller,
                  style: context.textStyles.bodyMedium?.withColor(context.primaryText),
                  decoration: InputDecoration(
                    hintText: 'Search stop…',
                    hintStyle: context.textStyles.bodyMedium?.withColor(context.hintColor),
                    border: InputBorder.none,
                    icon: Icon(Icons.search_rounded, color: context.hintColor),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: filtered.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: context.dividerColor),
                itemBuilder: (context, index) {
                  final stop = filtered[index];
                  final isSelected = widget.selected?.id == stop.id;
                  return GestureDetector(
                    onTap: () {
                      widget.onSelected(stop);
                      context.pop();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      color: context.surfaceColor,
                      child: Row(
                        children: [
                          Expanded(child: Text(stop.name, style: context.textStyles.bodyMedium?.withColor(context.primaryText))),
                          if (isSelected) Icon(Icons.check_rounded, color: context.primaryColor),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
