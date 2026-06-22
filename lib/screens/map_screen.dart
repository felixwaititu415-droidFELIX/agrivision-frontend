import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  GoogleMapController? mapController;

  final LatLng kenyaCenter = const LatLng(-1.286, 36.817);

  final Set<Marker> markers = {};

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;

    // Sample farm marker (we will replace with API later)
    setState(() {
      markers.add(
        const Marker(
          markerId: MarkerId("farm1"),
          position: LatLng(-1.286, 36.817),
          infoWindow: InfoWindow(
            title: "Sample Farm",
            snippet: "Maize Farm",
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🌍 Farm Map"),
        centerTitle: true,
      ),

      body: GoogleMap(
        onMapCreated: onMapCreated,

        initialCameraPosition: const CameraPosition(
          target: LatLng(-1.286, 36.817),
          zoom: 7,
        ),

        markers: markers,

        mapType: MapType.hybrid, // IMPORTANT for agriculture
        zoomControlsEnabled: true,
        myLocationEnabled: false,
      ),
    );
  }
}