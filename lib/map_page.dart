import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'data.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  GoogleMapController? _controller;
  Position? _pos;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever || perm == LocationPermission.denied) return;

    final p = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
    setState(() { _pos = p; });

    _updateMarkers();
    _moveCamera();
  }

  void _updateMarkers() {
    _markers.clear();

    if (_pos != null) {
      _markers.add(Marker(
        markerId: const MarkerId('me'),
        position: LatLng(_pos!.latitude, _pos!.longitude),
        infoWindow: const InfoWindow(title: 'Posisi Saya'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ));
    }

    for (var e in events) {
      final LatLng pos = LatLng(e['lat'] as double, e['lng'] as double);
      final String title = e['title'] as String;
      String snippet = '';
      if (_pos != null) {
        final d = distanceM(_pos!, e);
        snippet = '${d.toStringAsFixed(0)} m dari kamu';
      }
      _markers.add(Marker(
        markerId: MarkerId(title),
        position: pos,
        infoWindow: InfoWindow(title: title, snippet: snippet),
      ));
    }

    setState(() {});
  }

  void _moveCamera() {
    if (_controller == null || _pos == null) return;
    _controller!.animateCamera(CameraUpdate.newLatLngZoom(LatLng(_pos!.latitude, _pos!.longitude), 16));
  }

  @override
  Widget build(BuildContext context) {
    final center = _pos != null ? LatLng(_pos!.latitude, _pos!.longitude) : const LatLng(-7.4246, 109.2332);
    return Scaffold(
      appBar: AppBar(title: const Text('Google Maps')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(target: center, zoom: 14),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: _markers,
        onMapCreated: (c) {
          _controller = c;
          _updateMarkers();
          _moveCamera();
        },
      ),
    );
  }
}
