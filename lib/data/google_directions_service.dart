import 'package:flutter/foundation.dart';

import 'package:wayfinder/data/models.dart';

/// Thin abstraction for Google Directions API.
///
/// This project currently renders a *simulated* map using relative coordinates.
/// When you later add real Google Maps + Directions:
/// - implement a concrete service (likely using the `http` package)
/// - return a polyline / geometry per route
///
/// For now we keep this as a stub so the app structure is ready without adding
/// network dependencies or keys.
abstract class DirectionsService {
  /// Returns a list of points representing the route geometry.
  /// Returning `null` indicates “not available” and callers should fall back to
  /// demo geometry (straight lines between stops).
  Future<List<Stop>?> tryBuildGeometryForRoute(BusRoute route);
}

class UnavailableDirectionsService implements DirectionsService {
  @override
  Future<List<Stop>?> tryBuildGeometryForRoute(BusRoute route) async {
    debugPrint('DirectionsService unavailable -> using demo geometry for ${route.id}');
    return null;
  }
}
