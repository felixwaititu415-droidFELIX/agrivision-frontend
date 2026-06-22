import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {

  List farmers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFarmers();
  }

  Future<void> loadFarmers() async {
    final data = await ApiService.getFarmers();

    setState(() {
      farmers = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("🚨 Alerts"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: farmers.map((f) {

                // TEMP LOGIC (you will replace later with real risk from backend)
                bool isAlert = (f["crop"] ?? "")
                    .toString()
                    .toLowerCase()
                    .contains("potato");

                if (!isAlert) return const SizedBox();

                return Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: const Icon(
                      Icons.warning,
                      color: Colors.red,
                    ),

                    title: Text("Farmer: ${f["name"]}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Crop: ${f["crop"]}"),
                        const SizedBox(height: 5),
                        const Text("⚠ HIGH RISK ALERT"),
                        const Text("Action: Improve drainage"),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}