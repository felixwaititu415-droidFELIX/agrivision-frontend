import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class NDVIMapScreen extends StatefulWidget {
  final String tileUrl;
  final double lat;
  final double lon;
  final List<dynamic> points;

  const NDVIMapScreen(
    this.tileUrl,
    this.lat,
    this.lon,
    this.points, {
    super.key,
  });

  @override
  State<NDVIMapScreen> createState() => _NDVIMapScreenState();
}

class _NDVIMapScreenState extends State<NDVIMapScreen> {
  final MapController mapController = MapController();

  bool showNDVI = true;
  bool showBoundary = true;
  bool showSatellite = true;

  @override
  Widget build(BuildContext context) {
    final polygonPoints = widget.points.map((p) {
      return LatLng(
        p["lat"].toDouble(),
        p["lon"].toDouble(),
      );
    }).toList();

    final bounds = LatLngBounds.fromPoints(
      polygonPoints,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(40),
        ),
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text("🌿 NDVI Heatmap"),
      ),

      body: Stack(
        children: [

          // ==========================
          // MAP
          // ==========================
          FlutterMap(
            mapController: mapController,

            options: const MapOptions(),

            children: [

              // ==========================
              // SATELLITE BASEMAP
              // ==========================
              if (showSatellite)
                TileLayer(
                  urlTemplate:
                      "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
                  userAgentPackageName:
                      "com.agrivision.app",
                ),

              // ==========================
              // NDVI HEATMAP
              // ==========================
              if (showNDVI)
                TileLayer(
                  urlTemplate: widget.tileUrl,
                  userAgentPackageName:
                      "com.agrivision.app",
                ),

              // ==========================
              // FARM BOUNDARY
              // ==========================
              if (showBoundary)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: polygonPoints,
                      borderStrokeWidth: 3,
                      color:
                          Colors.blue.withOpacity(0.15),
                    ),
                  ],
                ),
            ],
          ),

          // ==========================
          // LAYERS PANEL BUTTON
          // ==========================
          Positioned(
            top: 15,
            right: 15,
            child: FloatingActionButton.small(
              heroTag: "layers",
              child: const Icon(Icons.layers),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (_) {
                    return StatefulBuilder(
                      builder: (
                        context,
                        setSheetState,
                      ) {
                        return Padding(
                          padding:
                              const EdgeInsets.all(16),

                          child: Column(
                            mainAxisSize:
                                MainAxisSize.min,

                            children: [

                              const Text(
                                "Map Layers",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(
                                height: 20,
                              ),

                              SwitchListTile(
                                title: const Text(
                                  "🌿 NDVI Layer",
                                ),
                                value: showNDVI,
                                onChanged: (value) {
                                  setState(() {
                                    showNDVI =
                                        value;
                                  });

                                  setSheetState(() {
                                    showNDVI =
                                        value;
                                  });
                                },
                              ),

                              SwitchListTile(
                                title: const Text(
                                  "🔷 Farm Boundary",
                                ),
                                value:
                                    showBoundary,
                                onChanged: (value) {
                                  setState(() {
                                    showBoundary =
                                        value;
                                  });

                                  setSheetState(() {
                                    showBoundary =
                                        value;
                                  });
                                },
                              ),

                              SwitchListTile(
                                title: const Text(
                                  "🛰 Satellite Imagery",
                                ),
                                value:
                                    showSatellite,
                                onChanged: (value) {
                                  setState(() {
                                    showSatellite =
                                        value;
                                  });

                                  setSheetState(() {
                                    showSatellite =
                                        value;
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}