import '../services/pdf_service.dart';
import 'ask_agronomist_screen.dart';
import 'ndvi_history_screen.dart';
import 'farm_map_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'ndvi_map_screen.dart';
import 'edit_farmer_screen.dart';

class FarmerDetails extends StatefulWidget {
  final String farmerId;

  const FarmerDetails({
    super.key,
    required this.farmerId,
  });

  @override
  State<FarmerDetails> createState() =>
      _FarmerDetailsState();
}

class _FarmerDetailsState
    extends State<FarmerDetails> {

  Map<String, dynamic>? advisory;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadAdvisory();
  }

  Future<void> loadAdvisory() async {
    try {
      final data =
          await ApiService.getAdvisory(
        widget.farmerId,
      );

      setState(() {
        advisory = data;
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

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (advisory == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Failed to load farmer data",
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
  title: Text(
    advisory!["farmer"]["name"],
  ),

  actions: [

    IconButton(
      icon: const Icon(
        Icons.edit,
      ),

      onPressed: () async {

        final result =
            await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                EditFarmerScreen(
              farmerId:
                  widget.farmerId,
              farmer:
                  advisory!["farmer"],
            ),
          ),
        );

        if (result == true) {
          loadAdvisory();
        }
      },
    ),
  ],
),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // =========================
            // FARMER INFO
            // =========================
            Card(
              child: ListTile(
                title: Text(
                  advisory!["farmer"]["name"],
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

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

            const SizedBox(height: 20),

            // =========================
            // WEATHER
            // =========================
            const Text(
              "🌦 Weather Conditions",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "🌡 Temperature",
                ),
                subtitle: Text(
                  "${advisory!["weather"]["temperature"]} °C",
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "🌧 Rainfall",
                ),
                subtitle: Text(
                  "${advisory!["weather"]["rainfall"]} mm",
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "💧 Humidity",
                ),
                subtitle: Text(
                  "${advisory!["weather"]["humidity"]} %",
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "💨 Wind Speed",
                ),
                subtitle: Text(
                  "${advisory!["weather"]["wind_speed"]} km/h",
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =========================
// SATELLITE
// =========================
const Text(
  "🛰 Satellite Analysis",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 10),

ElevatedButton.icon(
  icon: const Icon(
    Icons.show_chart,
  ),

  label: const Text(
    "View NDVI Trend",
  ),

  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NDVIHistoryScreen(
          farmerId: widget.farmerId,
        ),
      ),
    );
  },
),

const SizedBox(height: 10),

            Card(
              child: ListTile(
                title: const Text(
                  "🌿 NDVI",
                ),
                subtitle: Text(
                  advisory!["gis"]["ndvi"]
                      .toString(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // =========================
            // HEALTH
            // =========================
            Card(
              child: ListTile(
                title: const Text(
                  "🌿 Health Score",
                ),
                subtitle: Text(
                  advisory!["healthScore"]
                      .toString(),
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "📈 Trend",
                ),
                subtitle: Text(
                  advisory!["trend"],
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "⚠ Predicted Risk",
                ),
                subtitle: Text(
                  advisory!["predictedRisk"],
                ),
              ),
            ),

            Card(
              child: ListTile(
                title: const Text(
                  "🌾 Predicted Yield",
                ),
                subtitle: Text(
                  advisory!["predictedYield"],
                ),
              ),
            ),

            Card(
  child: ListTile(
    title: const Text(
      "🦠 Disease Risk",
    ),
    subtitle: Text(
      advisory!["diseaseRisk"],
    ),
  ),
),

Card(
  child: ListTile(
    title: const Text(
      "🔬 Possible Disease",
    ),
    subtitle: Text(
      advisory!["possibleDisease"],
    ),
  ),
),

            Card(
  child: ListTile(
    title: const Text(
      "📊 Yield Status",
    ),
    subtitle: Text(
      advisory!["yieldStatus"],
    ),
  ),
),

            const SizedBox(height: 20),

            // =========================
            // NDVI MAP BUTTON
            // =========================
            ElevatedButton.icon(
              icon: const Icon(Icons.map),
              label: const Text(
                "View NDVI Map",
              ),

              onPressed: () {

  double lat;
  double lon;

  if (advisory!["farmer"]["lat"] != null &&
      advisory!["farmer"]["lon"] != null) {

    lat =
        advisory!["farmer"]["lat"].toDouble();

    lon =
        advisory!["farmer"]["lon"].toDouble();

  } else {

    lat = advisory!["farmer"]["geometry"]
            ["points"][0]["lat"]
        .toDouble();

    lon = advisory!["farmer"]["geometry"]
            ["points"][0]["lon"]
        .toDouble();
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => NDVIMapScreen(
        advisory!["ndvi_map"],
        lat,
        lon,
        advisory!["farmer"]["geometry"]
            ["points"],
       ),
  ),
);
},
),
ElevatedButton.icon(
  icon: const Icon(Icons.map),
  label: const Text(
    "View Farm Boundary",
  ),

  onPressed: () {

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => FarmMapScreen(
          points: advisory![
              "farmer"]["geometry"]["points"],
        ),
      ),
    );
  },
),

const SizedBox(height: 20),
            const SizedBox(height: 20),

ElevatedButton.icon(

  icon: const Icon(
    Icons.picture_as_pdf,
  ),

  label: const Text(
    "Export PDF Report",
  ),

  onPressed: () async {

    await PdfService
        .generateFarmReport(
      advisory!,
    );

  },
),

const SizedBox(
  height: 15,
),

ElevatedButton.icon(

  icon: const Icon(
    Icons.smart_toy,
  ),

  label: const Text(
    "Ask Agronomist",
  ),

  onPressed: () {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder: (_) =>
            AskAgronomistScreen(

  crop:
      advisory!["farmer"]["crop"],

  location:
      advisory!["farmer"]["location"],

),
      ),
    );
  },
),

const SizedBox(
  height: 20,
),

const Text(
  "🔔 Alerts",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(
  height: 10,
),

...(advisory!["alerts"] as List)
    .map<Widget>(

  (alert) => Card(

    child: ListTile(

      leading: Icon(

        alert["type"] ==
                "danger"
            ? Icons.warning

            : alert["type"] ==
                    "warning"
                ? Icons.error_outline

                : Icons.check_circle,

      ),

      title: Text(
        alert["message"],
      ),

    ),
  ),
),

const Text(
  "🤖 AI Agronomist Analysis",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(
  height: 10,
),

Card(
  child: ListTile(
    leading: const Icon(
      Icons.eco,
    ),
    title: const Text(
      "Farm Status",
    ),
    subtitle: Text(
      advisory!["aiStatus"] ??
          "No status available",
    ),
  ),
),

Card(
  child: ListTile(
    leading: const Icon(
      Icons.warning,
    ),
    title: const Text(
      "Main Risk",
    ),
    subtitle: Text(
      advisory!["aiRisk"] ??
          "No risk available",
    ),
  ),
),

Card(
  child: Padding(
    padding: const EdgeInsets.all(12),

    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        const Text(
          "Recommended Actions",
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        ...(advisory!["aiActions"]
                as List)
            .map<Widget>(

          (action) => Padding(

            padding:
                const EdgeInsets.only(
              bottom: 8,
            ),

            child: Text(
              "• $action",
            ),
          ),
        ),
      ],
    ),
  ),
),

const SizedBox(
  height: 20,
),


          ],
        ),
      ),
    );
  }
}