import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class FarmMapScreen extends StatelessWidget {
  final List<dynamic> points;

  const FarmMapScreen({
    super.key,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    final polygonPoints = points
        .map(
          (p) => LatLng(
            p["lat"].toDouble(),
            p["lon"].toDouble(),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🌍 Farm Boundary",
        ),
      ),

      body: FlutterMap(
        options: MapOptions(
          initialCenter: polygonPoints.first,
          initialZoom: 16,
        ),

        children: [

          // SATELLITE
          TileLayer(
            urlTemplate:
                "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
          ),

          // FARM POLYGON
          PolygonLayer(
            polygons: [
              Polygon(
                points: polygonPoints,
                borderStrokeWidth: 3,
                borderColor: Colors.lime,
                color: Colors.green.withOpacity(
                  0.25,
                ),
              ),
            ],
          ),

          // VERTEX MARKERS
          MarkerLayer(
            markers: polygonPoints.map(
              (p) {
                return Marker(
                  point: p,
                  width: 30,
                  height: 30,

                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                  ),
                );
              },
            ).toList(),
          ),
        ],
      ),
    );
  }
}