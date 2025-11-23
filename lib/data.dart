import 'package:geolocator/geolocator.dart';

final List<Map<String, dynamic>> events = [
  {'title': 'Seminar AI', 'lat': -7.4246, 'lng': 109.2332},
  {'title': 'Job Fair', 'lat': -7.4261, 'lng': 109.2315},
  {'title': 'Expo UKM', 'lat': -7.4229, 'lng': 109.2350},
];

double distanceM(Position me, Map e) => Geolocator.distanceBetween(
  me.latitude,
  me.longitude,
  e['lat'] as double,
  e['lng'] as double,
);
