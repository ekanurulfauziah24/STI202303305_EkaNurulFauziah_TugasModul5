import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'data.dart';

// helper buat menerima koordinat dari home
class LatLngWrapper {
  final double lat, lng;
  LatLngWrapper(this.lat, this.lng);
}

class OsmMapPage extends StatefulWidget {
  final LatLngWrapper? highlightPoint;
  const OsmMapPage({super.key, this.highlightPoint});

  @override
  State<OsmMapPage> createState() => _OsmMapPageState();
}

class _OsmMapPageState extends State<OsmMapPage> {
  Position? _pos;
  final mapController = MapController();

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return;

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) return;

    final p = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );

    setState(() => _pos = p);
    _moveCamera();
  }

  void _moveCamera() {
    if (widget.highlightPoint != null) {
      mapController.move(
        LatLng(widget.highlightPoint!.lat, widget.highlightPoint!.lng),
        16,
      );
      return;
    }

    if (_pos != null) {
      mapController.move(
        LatLng(_pos!.latitude, _pos!.longitude),
        16,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = _pos != null
        ? LatLng(_pos!.latitude, _pos!.longitude)
        : LatLng(-7.4246, 109.2332);

    return Scaffold(
      appBar: AppBar(title: const Text('OpenStreetMap')),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.event_kampus_locator',
          ),

          /// ------------------------------
          /// MARKERS (pakai 'child:' sekarang)
          /// ------------------------------
          MarkerLayer(
            markers: [
              // marker user
              Marker(
                point: center,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.blue,
                  size: 40,
                ),
              ),

              // marker events
              for (var e in events)
                Marker(
                  point: LatLng(e['lat'], e['lng']),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () {
                      final dist = _pos != null
                          ? distanceM(_pos!, e).toStringAsFixed(0)
                          : 'N/A';

                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(e['title']),
                          content: Text('Jarak dari Anda: $dist m'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            )
                          ],
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 36,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
