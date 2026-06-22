import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class DrawFarmScreen extends StatefulWidget {
  const DrawFarmScreen({super.key});

  @override
  State<DrawFarmScreen> createState() =>
      _DrawFarmScreenState();
}

class _DrawFarmScreenState
    extends State<DrawFarmScreen> {

  final MapController mapController =
      MapController();

  final TextEditingController
      searchController =
          TextEditingController();

  List<LatLng> polygonPoints = [];

  // ==========================
  // SEARCH LOCATION
  // ==========================
  Future<void> searchLocation() async {
    try {
      final response = await http.get(
        Uri.parse(
          "https://nominatim.openstreetmap.org/search?q=${searchController.text}&format=json&limit=1",
        ),
      );

      final data =
          jsonDecode(response.body);

      if (data.isNotEmpty) {
        final lat =
            double.parse(data[0]["lat"]);

        final lon =
            double.parse(data[0]["lon"]);

        mapController.move(
          LatLng(lat, lon),
          16,
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // ==========================
  // SAVE POLYGON
  // ==========================
  void savePolygon() {
    Navigator.pop(
      context,
      polygonPoints,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title:
            const Text("🗺 Draw Farm Boundary"),
      ),

      body: Column(
        children: [

          // ==========================
          // SEARCH BAR
          // ==========================
          Padding(
            padding:
                const EdgeInsets.all(10),
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller:
                        searchController,

                    decoration:
                        const InputDecoration(
                      hintText:
                          "Search location...",
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                IconButton(
                  icon:
                      const Icon(Icons.search),
                  onPressed:
                      searchLocation,
                ),
              ],
            ),
          ),

          // ==========================
          // MAP
          // ==========================
          Expanded(
            child: FlutterMap(
              mapController:
                  mapController,

              options: MapOptions(
                initialCenter:
                    const LatLng(
                  -1.286389,
                  36.817223,
                ),

                initialZoom: 10,

                onTap:
                    (tapPosition, point) {

                  setState(() {
                    polygonPoints.add(
                      point,
                    );
                  });
                },
              ),

              children: [

                // ==========================
                // SATELLITE
                // ==========================
                TileLayer(
                  urlTemplate:
                      "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
                ),

                // ==========================
                // LABELS
                // ==========================
                TileLayer(
  urlTemplate:
      "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
),

                // ==========================
// POLYGON
// ==========================
PolygonLayer(
  polygons: polygonPoints.length >= 3
      ? <Polygon>[
          Polygon(
            points: polygonPoints,
            borderStrokeWidth: 3,
            color: Colors.green.withOpacity(0.25),
            borderColor: Colors.green,
          ),
        ]
      : <Polygon>[],
),
                // ==========================
                // POINT MARKERS
                // ==========================
                MarkerLayer(
                  markers:
                      polygonPoints.map(
                    (point) {

                      return Marker(
                        point: point,
                        width: 30,
                        height: 30,

                        child: const Icon(
                          Icons.location_on,
                          color:
                              Colors.red,
                        ),
                      );
                    },
                  ).toList(),
                ),
              ],
            ),
          ),

          // ==========================
          // FOOTER
          // ==========================
          Padding(
            padding:
                const EdgeInsets.all(10),
            child: Column(
              children: [

                Text(
                  "Points Selected: ${polygonPoints.length}",
                ),

                const SizedBox(height: 10),

                Row(
                  children: [

                    Expanded(
                      child:
                          ElevatedButton.icon(
                        icon: const Icon(
                          Icons.undo,
                        ),

                        label:
                            const Text(
                          "Undo",
                        ),

                        onPressed: () {

                          if (polygonPoints
                              .isNotEmpty) {

                            setState(() {
                              polygonPoints
                                  .removeLast();
                            });
                          }
                        },
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Expanded(
                      child:
                          ElevatedButton.icon(
                        icon: const Icon(
                          Icons.save,
                        ),

                        label:
                            const Text(
                          "Save Farm",
                        ),

                        onPressed:
                            polygonPoints.length <
                                    3
                                ? null
                                : savePolygon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}