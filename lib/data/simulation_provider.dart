import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/data/route_repository.dart';

class SimulationProvider extends ChangeNotifier {
  final RouteRepository routeRepository;

  List<BusRoute> routes = const [];
  List<Bus> buses = const [];
  bool isLoading = true;

  Timer? _timer;

  SimulationProvider({required this.routeRepository}) {
    unawaited(_init());
  }

  Future<void> _init() async {
    try {
      final loadedRoutes = await routeRepository.fetchRoutes();
      routes = loadedRoutes;
      buses = _buildInitialBuses(routes);
      _startSimulation();
    } catch (e) {
      debugPrint('SimulationProvider init failed: $e');
      routes = const [];
      buses = const [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  List<Bus> _buildInitialBuses(List<BusRoute> routes) {
    if (routes.isEmpty) return const [];
    final byId = {for (final r in routes) r.id: r};
    final r101 = byId['101'] ?? routes.first;
    final r204 = byId['204'] ?? routes.first;
    final r088 = byId['088'] ?? routes.first;

    Stop safeStop(BusRoute r, int index) => r.stops.isEmpty ? const Stop(id: 'X', name: 'Unknown', x: 0.5, y: 0.5) : r.stops[index.clamp(0, r.stops.length - 1)];

    final a = safeStop(r101, 0);
    final e = safeStop(r088, r088.stops.length > 1 ? 1 : 0);

    return [
      Bus(id: 'B-502', route: r101, x: a.x, y: a.y, currentStopIndex: 0, crowdLevel: 'Low', etaToNext: 4),
      Bus(id: 'B-104', route: r204, x: safeStop(r204, 0).x, y: safeStop(r204, 0).y, currentStopIndex: 0, crowdLevel: 'High', etaToNext: 6),
      Bus(id: 'B-882', route: r088, x: e.x, y: e.y, currentStopIndex: r088.stops.length > 1 ? 1 : 0, crowdLevel: 'Medium', etaToNext: 2),
    ];
  }

  void _startSimulation() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      for (var bus in buses) {
        if (bus.currentStopIndex >= bus.route.stops.length - 1) {
          // Restart route for simulation
          bus.currentStopIndex = 0;
          bus.progressToNextStop = 0;
        }

        bus.progressToNextStop += 0.05; // Move 5% per tick
        
        if (bus.progressToNextStop >= 1.0) {
          bus.progressToNextStop = 0.0;
          bus.currentStopIndex++;
          bus.etaToNext = (3 + (bus.id.hashCode % 5)); // Randomize ETA
          
          if (bus.currentStopIndex >= bus.route.stops.length - 1) {
            bus.currentStopIndex = 0; // Loop back
          }
        } else {
          // Update ETA randomly sometimes to simulate traffic
          if (timer.tick % 5 == 0) {
             bus.etaToNext = bus.etaToNext > 1 ? bus.etaToNext - 1 : 1;
          }
        }

        // Interpolate position
        final startStop = bus.route.stops[bus.currentStopIndex];
        final endStop = bus.route.stops[bus.currentStopIndex + 1];
        
        bus.x = startStop.x + (endStop.x - startStop.x) * bus.progressToNextStop;
        bus.y = startStop.y + (endStop.y - startStop.y) * bus.progressToNextStop;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
