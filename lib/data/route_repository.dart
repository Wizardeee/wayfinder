import 'package:flutter/foundation.dart';

import 'package:wayfinder/data/models.dart';

/// Abstraction layer for route + stop data.
///
/// Today we serve demo data. Later you can swap implementations to:
/// - load from Firebase/Supabase
/// - enrich geometry using Google Directions API
abstract class RouteRepository {
  Future<List<Stop>> fetchStops();
  Future<List<BusRoute>> fetchRoutes();
}

class DemoRouteRepository implements RouteRepository {
  final List<Stop> _stops;
  final List<BusRoute> _routes;

  DemoRouteRepository()
      : _stops = const [
          Stop(id: 'A', name: 'Central Station (A)', x: 0.2, y: 0.2),
          Stop(id: 'B', name: 'Sector B (B)', x: 0.6, y: 0.35),
          Stop(id: 'C', name: 'Tech Park East (C)', x: 0.8, y: 0.8),
          Stop(id: 'D', name: 'Downtown (D)', x: 0.2, y: 0.7),
          Stop(id: 'E', name: 'Market (E)', x: 0.5, y: 0.5),
          Stop(id: 'F', name: 'Plaza (F)', x: 0.7, y: 0.6),
        ],
        _routes = [] {
    final stopById = {for (final s in _stops) s.id: s};
    _routes.addAll([
      BusRoute(id: '101', name: 'Route A1', stops: [stopById['A']!, stopById['B']!, stopById['C']!], baseDurationMinutes: 22),
      BusRoute(id: '204', name: 'Route D1', stops: [stopById['A']!, stopById['D']!, stopById['C']!], baseDurationMinutes: 30),
      BusRoute(id: '088', name: 'Route E1', stops: [stopById['A']!, stopById['E']!, stopById['F']!, stopById['C']!], baseDurationMinutes: 45),
    ]);
  }

  @override
  Future<List<Stop>> fetchStops() async => List.unmodifiable(_stops);

  @override
  Future<List<BusRoute>> fetchRoutes() async => List.unmodifiable(_routes);
}

/// Placeholder for a backend-connected repository.
///
/// When you connect Firebase/Supabase inside Dreamflow, replace the TODOs in
/// this class with real queries.
class BackendRouteRepository implements RouteRepository {
  @override
  Future<List<Stop>> fetchStops() async {
    throw UnimplementedError('BackendRouteRepository not wired (no backend connected).');
  }

  @override
  Future<List<BusRoute>> fetchRoutes() async {
    throw UnimplementedError('BackendRouteRepository not wired (no backend connected).');
  }
}

/// Tries a primary source first (backend/Google) and gracefully falls back to demo.
class FallbackRouteRepository implements RouteRepository {
  final RouteRepository primary;
  final RouteRepository fallback;

  FallbackRouteRepository({required this.primary, required this.fallback});

  @override
  Future<List<Stop>> fetchStops() async {
    try {
      return await primary.fetchStops();
    } catch (e) {
      debugPrint('RouteRepository primary stops failed; falling back: $e');
      return fallback.fetchStops();
    }
  }

  @override
  Future<List<BusRoute>> fetchRoutes() async {
    try {
      return await primary.fetchRoutes();
    } catch (e) {
      debugPrint('RouteRepository primary routes failed; falling back: $e');
      return fallback.fetchRoutes();
    }
  }
}
