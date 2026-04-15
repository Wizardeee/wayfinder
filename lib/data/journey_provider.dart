import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wayfinder/data/models.dart';
import 'package:wayfinder/data/route_repository.dart';
import 'package:wayfinder/data/simulation_provider.dart';

@immutable
class RouteOption {
  final BusRoute route;
  final int durationMinutes;
  final int busesAvailable;
  final String crowdLevel;
  final int nextEtaMinutes;

  const RouteOption({required this.route, required this.durationMinutes, required this.busesAvailable, required this.crowdLevel, required this.nextEtaMinutes});
}

class JourneyProvider extends ChangeNotifier {
  final RouteRepository routeRepository;
  final SimulationProvider simulationProvider;

  JourneyProvider({required this.routeRepository, required this.simulationProvider}) {
    simulationProvider.addListener(_onSimulationChanged);
    unawaited(_init());
  }

  bool isLoading = true;
  List<Stop> stops = const [];
  List<BusRoute> routes = const [];

  Stop? source;
  Stop? destination;

  @override
  void dispose() {
    simulationProvider.removeListener(_onSimulationChanged);
    super.dispose();
  }

  Future<void> _init() async {
    try {
      stops = await routeRepository.fetchStops();
      routes = await routeRepository.fetchRoutes();
      if (stops.isNotEmpty) {
        source ??= stops.firstWhere((s) => s.id == 'A', orElse: () => stops.first);
        destination ??= stops.firstWhere((s) => s.id == 'C', orElse: () => stops.length > 1 ? stops[1] : stops.first);
        if (destination?.id == source?.id && stops.length > 1) destination = stops.firstWhere((s) => s.id != source!.id, orElse: () => stops[1]);
      }
    } catch (e) {
      debugPrint('JourneyProvider init failed: $e');
      stops = const [];
      routes = const [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSource(Stop value) {
    source = value;
    if (destination?.id == value.id) {
      destination = stops.firstWhere((s) => s.id != value.id, orElse: () => destination ?? value);
    }
    notifyListeners();
  }

  void setDestination(Stop value) {
    destination = value;
    if (source?.id == value.id) {
      source = stops.firstWhere((s) => s.id != value.id, orElse: () => source ?? value);
    }
    notifyListeners();
  }

  void swap() {
    final s = source;
    source = destination;
    destination = s;
    notifyListeners();
  }

  void _onSimulationChanged() {
    // Recompute derived metrics (bus availability, ETA, crowd) when simulation ticks.
    notifyListeners();
  }

  List<RouteOption> get options {
    if (source == null || destination == null) return const [];
    final s = source!;
    final d = destination!;

    final matching = routes.where((r) {
      final sIndex = r.stops.indexWhere((st) => st.id == s.id);
      final dIndex = r.stops.indexWhere((st) => st.id == d.id);
      return sIndex != -1 && dIndex != -1 && sIndex < dIndex;
    }).toList(growable: false);

    return matching.map((r) => _buildOption(r)).toList(growable: false)..sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
  }

  RouteOption? get recommended {
    final list = options;
    if (list.isEmpty) return null;

    int crowdScore(String c) => switch (c) { 'Low' => 0, 'Medium' => 1, 'High' => 2, _ => 1 };
    final sorted = [...list]
      ..sort((a, b) {
        final byDuration = a.durationMinutes.compareTo(b.durationMinutes);
        if (byDuration != 0) return byDuration;
        return crowdScore(a.crowdLevel).compareTo(crowdScore(b.crowdLevel));
      });
    return sorted.first;
  }

  RouteOption _buildOption(BusRoute route) {
    final busesOnRoute = simulationProvider.buses.where((b) => b.route.id == route.id).toList(growable: false);
    final busesAvailable = busesOnRoute.length;
    final nextEta = busesOnRoute.isEmpty
        ? (3 + (route.id.hashCode % 10))
        : busesOnRoute.map((b) => b.etaToNext).reduce((a, b) => a < b ? a : b);

    String crowd = 'Medium';
    if (busesOnRoute.isNotEmpty) {
      final score = busesOnRoute.map((b) => _crowdScore(b.crowdLevel)).fold<int>(0, (a, b) => a + b);
      final avg = score / busesOnRoute.length;
      crowd = avg < 0.7 ? 'Low' : avg < 1.4 ? 'Medium' : 'High';
    } else {
      crowd = switch ((route.id.hashCode % 3)) { 0 => 'Low', 1 => 'Medium', _ => 'High' };
    }

    // Simple model: duration adjusted slightly by crowd.
    final crowdPenalty = switch (crowd) { 'Low' => -1, 'Medium' => 0, 'High' => 3, _ => 0 };
    final duration = (route.baseDurationMinutes + crowdPenalty).clamp(5, 999);

    return RouteOption(route: route, durationMinutes: duration, busesAvailable: busesAvailable, crowdLevel: crowd, nextEtaMinutes: nextEta);
  }

  int _crowdScore(String c) => switch (c) { 'Low' => 0, 'Medium' => 1, 'High' => 2, _ => 1 };
}
