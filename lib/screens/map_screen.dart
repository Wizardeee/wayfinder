import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:wayfinder/data/journey_provider.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/theme.dart';
import 'package:wayfinder/data/simulation_provider.dart';
import 'bus_details_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Bus? _selectedBus;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SimulationProvider>();
    final journey = context.watch<JourneyProvider>();
    final rec = journey.recommended;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Map Background Simulation
            Container(
              width: double.infinity,
              height: double.infinity,
              color: context.backgroundColor,
              child: Stack(
                children: [
                  // Grid pattern
                  Opacity(
                    opacity: 0.1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        10,
                        (index) => Divider(
                          color: context.secondaryColor,
                          thickness: 1,
                        ),
                      ),
                    ),
                  ),
                  // Routes
                  CustomPaint(
                    size: Size.infinite,
                    painter: RoutesPainter(
                      routes: provider.routes,
                      primaryColor: context.primaryColor,
                    ),
                  ),
                  // Bus Markers
                  ...provider.buses.map((bus) => Positioned(
                        left: bus.x * MediaQuery.of(context).size.width - 20,
                        top: bus.y * MediaQuery.of(context).size.height * 0.8 - 20, // 0.8 to leave bottom space
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedBus = bus;
                            });
                          },
                          child: BusMarker(color: context.primaryColor),
                        ),
                      )),
                  // Selected Bus Overlay
                  if (_selectedBus != null)
                    Positioned(
                      left: _selectedBus!.x * MediaQuery.of(context).size.width - 120,
                      top: _selectedBus!.y * MediaQuery.of(context).size.height * 0.8 - 140,
                      child: BusOverlay(
                        bus: _selectedBus!,
                        onClose: () {
                          setState(() {
                            _selectedBus = null;
                          });
                        },
                        onDetails: () {
                           showBusDetailsBottomSheet(context, _selectedBus!);
                        }
                      ),
                    ),
                ],
              ),
            ),
            
            // Top Bar
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MapAction(icon: Icons.menu_rounded),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/search'),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          height: 48,
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            border: Border.all(color: context.secondaryColor, width: 2),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded, color: context.hintColor, size: 20),
                              const SizedBox(width: AppSpacing.md),
                              Text('Where to?', style: context.textStyles.bodyMedium?.withColor(context.hintColor)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    MapAction(icon: Icons.account_circle_rounded),
                  ],
                ),
              ),
            ),

            // Right Actions
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MapAction(icon: Icons.my_location_rounded),
                    const SizedBox(height: AppSpacing.md),
                    MapAction(icon: Icons.layers_rounded),
                    const SizedBox(height: AppSpacing.md),
                    MapAction(icon: Icons.add_rounded),
                    const SizedBox(height: AppSpacing.md),
                    MapAction(icon: Icons.remove_rounded),
                  ],
                ),
              ),
            ),

            // Bottom Recommendation Panel
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  border: Border(top: BorderSide(color: context.primaryColor, width: 4)),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, offset: Offset(0, -4), blurRadius: 10),
                  ],
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recommended Route', style: context.textStyles.labelSmall?.withColor(context.primaryColor)),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              rec == null ? 'Pick a trip to get routes' : rec.route.stops.map((s) => s.id).join(' → '),
                              style: context.textStyles.titleLarge?.withColor(context.primaryText),
                            ),
                          ],
                        ),
                        Container(
                          color: context.primaryColor,
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          child: Text(
                            rec == null ? '—' : '${rec.durationMinutes} MINS',
                            style: context.textStyles.labelSmall?.withColor(context.onPrimaryColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Divider(color: context.dividerColor),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => context.push('/routes'),
                            child: Container(
                              height: 56,
                              color: context.secondaryColor,
                              alignment: Alignment.center,
                              child: Text('SELECT ROUTE', style: context.textStyles.labelLarge?.withColor(context.onSecondaryColor)),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            border: Border.all(color: context.secondaryColor, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Icon(Icons.directions_bus_rounded, color: context.primaryText),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 14, color: context.secondaryText),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          rec == null ? 'No route selected' : '${rec.busesAvailable} buses available • next in ${rec.nextEtaMinutes} mins',
                          style: context.textStyles.bodySmall?.withColor(context.secondaryText),
                        ),
                      ],
                    )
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

class BusMarker extends StatelessWidget {
  final Color color;

  const BusMarker({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              shape: BoxShape.rectangle,
            ),
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: context.secondaryColor, width: 2),
              shape: BoxShape.rectangle,
            ),
          ),
        ],
      ),
    );
  }
}

class BusOverlay extends StatelessWidget {
  final Bus bus;
  final VoidCallback onClose;
  final VoidCallback onDetails;

  const BusOverlay({super.key, required this.bus, required this.onClose, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    Color crowdColor = bus.crowdLevel == 'High' ? context.errorColor : context.successColor;
    Color crowdTextColor = bus.crowdLevel == 'High' ? context.onErrorColor : context.secondaryColor;

    return GestureDetector(
      onTap: onDetails,
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          border: Border.all(color: context.secondaryColor, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.black26, offset: Offset(4, 4), blurRadius: 0),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('BUS ${bus.id}', style: context.textStyles.labelLarge?.withColor(context.primaryText)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  color: crowdColor,
                  child: Text(bus.crowdLevel, style: context.textStyles.labelSmall?.withColor(crowdTextColor)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Divider(color: context.dividerColor, thickness: 1),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: context.primaryColor),
                const SizedBox(width: AppSpacing.sm),
                Text('ETA: ${bus.etaToNext} mins', style: context.textStyles.bodySmall?.withColor(context.secondaryText)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Icons.route_rounded, size: 16, color: context.primaryColor),
                const SizedBox(width: AppSpacing.sm),
                Text('Route: ${bus.route.stops.map((s) => s.id).join(' → ')}', style: context.textStyles.bodySmall?.withColor(context.secondaryText)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MapAction extends StatelessWidget {
  final IconData icon;

  const MapAction({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: context.surfaceColor,
        border: Border.all(color: context.secondaryColor, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(2, 2), blurRadius: 0),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: context.primaryText, size: 24),
    );
  }
}

class RoutesPainter extends CustomPainter {
  final List<BusRoute> routes;
  final Color primaryColor;

  RoutesPainter({required this.routes, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = primaryColor.withValues(alpha: 0.5)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    for (var route in routes) {
      if (route.stops.isEmpty) continue;
      final path = Path();
      path.moveTo(route.stops[0].x * size.width, route.stops[0].y * size.height * 0.8);
      for (int i = 1; i < route.stops.length; i++) {
        path.lineTo(route.stops[i].x * size.width, route.stops[i].y * size.height * 0.8);
      }
      canvas.drawPath(path, paint);
      
      // Draw stops
      final stopPaint = Paint()
        ..color = primaryColor
        ..style = PaintingStyle.fill;
      for (var stop in route.stops) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(stop.x * size.width, stop.y * size.height * 0.8),
            width: 12,
            height: 12,
          ),
          stopPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant RoutesPainter oldDelegate) => true;
}

void showBusDetailsBottomSheet(BuildContext context, Bus bus) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      return BusDetailsSheet(bus: bus);
    },
  );
}

// Extract Bus Details Sheet to its own file or keep it here for now.
// Will put it in lib/screens/bus_details_sheet.dart
