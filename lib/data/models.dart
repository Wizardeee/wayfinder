import 'package:flutter/foundation.dart';

@immutable
class Stop {
  final String id;
  final String name;

  /// Relative coordinates (0..1) used by the current demo map renderer.
  ///
  /// When you integrate Google Maps / real geo data, you can keep these as a
  /// fallback for the simulation-only UI, and add lat/lng on the backend.
  final double x;
  final double y;

  const Stop({required this.id, required this.name, required this.x, required this.y});

  factory Stop.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final name = json['name']?.toString();
    final x = (json['x'] as num?)?.toDouble();
    final y = (json['y'] as num?)?.toDouble();
    if (id == null || name == null || x == null || y == null) {
      throw FormatException('Invalid Stop json: $json');
    }
    return Stop(id: id, name: name, x: x, y: y);
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'x': x, 'y': y};
}

@immutable
class BusRoute {
  final String id;
  final String name;
  final List<Stop> stops;
  final int baseDurationMinutes;

  const BusRoute({required this.id, required this.name, required this.stops, required this.baseDurationMinutes});

  factory BusRoute.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final name = json['name']?.toString();
    final base = json['baseDurationMinutes'] as num?;
    final stopsJson = json['stops'];
    if (id == null || name == null || base == null || stopsJson is! List) {
      throw FormatException('Invalid BusRoute json: $json');
    }
    return BusRoute(
      id: id,
      name: name,
      baseDurationMinutes: base.toInt(),
      stops: stopsJson.whereType<Map>().map((e) => Stop.fromJson(e.cast<String, dynamic>())).toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'baseDurationMinutes': baseDurationMinutes,
        'stops': stops.map((s) => s.toJson()).toList(growable: false),
      };
}

class Bus {
  final String id;
  final BusRoute route;
  double x;
  double y;
  int currentStopIndex;
  double progressToNextStop;
  String crowdLevel;
  int etaToNext;

  Bus({
    required this.id,
    required this.route,
    required this.x,
    required this.y,
    required this.currentStopIndex,
    this.progressToNextStop = 0.0,
    required this.crowdLevel,
    required this.etaToNext,
  });
}
