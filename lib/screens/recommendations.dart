import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RecommendationsScreen extends StatefulWidget {
  final String farmerId;

  const RecommendationsScreen({
    super.key,
    required this.farmerId,
  });

  @override
  State<RecommendationsScreen> createState() =>
      _RecommendationsScreenState();
}

class _RecommendationsScreenState
    extends State<RecommendationsScreen> {

  Map<String, dynamic>? data;
  bool loading = true;

  // ⚠️ CHANGE THIS TO YOUR PC IP
  final String baseUrl = "http://192.168.0.104:3000";

  @override
  void initState() {
    super.initState();
    loadAdvisory();
  }

  Future<void> loadAdvisory() async {
    try {
      final url =
          Uri.parse("$baseUrl/advisory/${widget.farmerId}");

      final response = await http.get(url);

      final jsonData = jsonDecode(response.body);

      setState(() {
        data = jsonData;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("🧠 AI Recommendations"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())

          : data == null
              ? const Center(
                  child: Text("Failed to load advisory"),
                )

              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                        Card(
  child: ListTile(
    title: Text(
      advisory!["farmer"]["name"],
    ),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "📍 ${advisory!["farmer"]["location"]}",
        ),

        Text(
          "🌾 ${advisory!["farmer"]["crop"]}",
        ),

        Text(
          "📏 ${advisory!["farmer"]["farm_size"]} acres",
        ),
      ],
    ),
  ),
),

const SizedBox(height: 15),

const Text(
  "🌦 Weather Conditions",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

Card(
  child: ListTile(
    title: const Text("🌡 Temperature"),
    subtitle: Text(
      "${advisory!["weather"]["temperature"]} °C",
    ),
  ),
),

Card(
  child: ListTile(
    title: const Text("🌧 Rainfall"),
    subtitle: Text(
      "${advisory!["weather"]["rainfall"]} mm",
    ),
  ),
),

Card(
  child: ListTile(
    title: const Text("💧 Humidity"),
    subtitle: Text(
      "${advisory!["weather"]["humidity"]} %",
    ),
  ),
),

Card(
  child: ListTile(
    title: const Text("💨 Wind Speed"),
    subtitle: Text(
      "${advisory!["weather"]["wind_speed"]} km/h",
    ),
  ),
),

const SizedBox(height: 15),

const Text(
  "🛰 Satellite Analysis",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

Card(
  child: ListTile(
    title: const Text("🌿 NDVI"),
    subtitle: Text(
      advisory!["gis"]["ndvi"].toString(),
    ),
  ),
),

                    children: [

  Card(
    child: ListTile(
      title: const Text("🌿 Health Score"),

                      // =====================
                      // AI SUMMARY
                      // =====================
                      Text(
                        "🧠 AI Advisory",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "AI recommendations generated from satellite imagery, weather conditions and crop-specific analysis.",
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),

                      const Divider(height: 30),

                      // =====================
                      // GIS DATA
                      // =====================
                      Text(
                        "🌍 Satellite Data",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "NDVI: ${data!["gis"]["ndvi"]}",
                      ),

                      Text(
                        "Rainfall: ${data!["gis"]["rainfall"]}",
                      ),

                      Text(
                        "Temperature: ${data!["gis"]["temperature"]}",
                      ),

                      Text(
                        "Risk: ${data!["gis"]["risk"]}",
                      ),

                      const Divider(height: 30),

                      // =====================
                      // RECOMMENDATIONS
                      // =====================
                      Text(
                        "🌾 Recommendations",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Expanded(
                        child: ListView.builder(
                          itemCount:
                              (data!["recommendations"] as List)
                                  .length,

                          itemBuilder: (context, index) {

                            final item =
                                data!["recommendations"][index];

                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.agriculture),
                                title: Text(item),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}