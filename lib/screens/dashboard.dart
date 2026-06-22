import 'login_screen.dart';
import 'profile_screen.dart';
import 'add_farmer.dart';
import 'farmer_details.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<dynamic> farmers = [];
  List<dynamic> filteredFarmers = [];

  bool isLoading = true;
  String error = "";
  String searchText = "";

  // ==========================
  // DASHBOARD STATS
  // ==========================
  int totalFarmers = 0;
  int maizeFarmers = 0;
  int coffeeFarmers = 0;
  int wheatFarmers = 0;

  @override
  void initState() {
    super.initState();
    loadFarmers();
  }

  Future<void> loadFarmers() async {
    try {
      final data =
    await ApiService.getMyFarmers();

      setState(() {
        farmers = data;
        filteredFarmers = data;

        calculateStats();

        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  // ==========================
  // DASHBOARD STATS
  // ==========================
  void calculateStats() {
    totalFarmers = farmers.length;

    maizeFarmers = farmers
        .where((f) =>
            (f["crop"] ?? "")
                .toString()
                .toLowerCase() ==
            "maize")
        .length;

    coffeeFarmers = farmers
        .where((f) =>
            (f["crop"] ?? "")
                .toString()
                .toLowerCase() ==
            "coffee")
        .length;

    wheatFarmers = farmers
        .where((f) =>
            (f["crop"] ?? "")
                .toString()
                .toLowerCase() ==
            "wheat")
        .length;
  }

  // ==========================
  // SEARCH
  // ==========================
  void filterFarmers(String query) {
    setState(() {
      searchText = query;

      filteredFarmers = farmers.where((farmer) {
        return farmer["name"]
            .toString()
            .toLowerCase()
            .contains(query.toLowerCase());
      }).toList();
    });
  }

  // ==========================
  // FARM CARD COLOR
  // ==========================
  Color getFarmerColor(dynamic farmer) {
    final crop =
        (farmer["crop"] ?? "")
            .toString()
            .toLowerCase();

    if (crop == "coffee") {
      return Colors.green.shade100;
    }

    if (crop == "maize") {
      return Colors.yellow.shade100;
    }

    if (crop == "wheat") {
      return Colors.orange.shade100;
    }

    return Colors.blue.shade100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
  title: const Text(
    "🌾 AgriVision Dashboard",
  ),

  centerTitle: true,

  actions: [

    IconButton(
      icon: const Icon(
        Icons.person,
      ),

      onPressed: () {

        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (_) =>
                const ProfileScreen(),
          ),
        );

      },
    ),

    IconButton(
      icon: const Icon(
        Icons.logout,
      ),

      onPressed: () async {

        final prefs =
            await SharedPreferences
                .getInstance();

        await prefs.clear();

        if (context.mounted) {

          Navigator.pushAndRemoveUntil(
            context,

            MaterialPageRoute(
              builder: (_) =>
                  const LoginScreen(),
            ),

            (route) => false,
          );

        }
      },
    ),
  ],
),

  floatingActionButton: FloatingActionButton(
    child: const Icon(Icons.add),

    onPressed: () async {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AddFarmerScreen(),
        ),
      );

      if (result == true) {
        loadFarmers();
      }
    },
  ),

  body: isLoading
    ? const Center(
              child: CircularProgressIndicator(),
            )
          : error.isNotEmpty
              ? Center(
                  child: Text(
                    "Error: $error",
                    style: const TextStyle(
                      color: Colors.red,
                    ),
                  ),
                )
              : Column(
                  children: [

                    // ==========================
// ANALYTICS CARD
// ==========================
Padding(
  padding: const EdgeInsets.all(10),
  child: InkWell(
    onTap: () {
      setState(() {
        filteredFarmers = farmers;
      });
    },
    child: Card(
      color: Colors.green.shade100,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            const Icon(
              Icons.agriculture,
              size: 40,
              color: Colors.green,
            ),

            const SizedBox(height: 10),

            const Text(
              "Total Farmers",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              totalFarmers.toString(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    ),
  ),
),
                    // ==========================
                    // SEARCH
                    // ==========================
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText:
                              "Search farmer...",
                          border:
                              OutlineInputBorder(),
                        ),
                        onChanged: filterFarmers,
                      ),
                    ),

                    // ==========================
                    // FARMER LIST
                    // ==========================
                    Expanded(
                      child: filteredFarmers.isEmpty
                          ? const Center(
                              child: Text(
                                "No farmers found",
                              ),
                            )
                          : ListView.builder(
                              itemCount:
                                  filteredFarmers.length,

                              itemBuilder:
                                  (context, index) {
                                final farmer =
                                    filteredFarmers[
                                        index];

                                return Card(
                                  color:
                                      getFarmerColor(
                                          farmer),

                                  margin:
                                      const EdgeInsets
                                          .symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),

                                  child: ListTile(
                                    leading:
                                        const Icon(
                                      Icons
                                          .agriculture,
                                      size: 32,
                                    ),

                                    title: Text(
                                      farmer["name"] ??
                                          "Unknown",
                                      style:
                                          const TextStyle(
                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),

                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [

                                        Text(
                                          "🌾 ${farmer["crop"] ?? "-"}",
                                        ),

                                        Text(
                                          "📍 ${farmer["location"] ?? "Unknown"}",
                                        ),

                                        Text(
                                          "📏 ${farmer["farm_size"] ?? "-"} acres",
                                        ),
                                      ],
                                    ),

                                    trailing:
                                        const Icon(
                                      Icons
                                          .chevron_right,
                                    ),

                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              FarmerDetails(
                                            farmerId:
                                                farmer[
                                                    "id"],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}