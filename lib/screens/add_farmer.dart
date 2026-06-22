import 'package:shared_preferences/shared_preferences.dart';
import 'draw_farm_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddFarmerScreen extends StatefulWidget {
  const AddFarmerScreen({super.key});

  @override
  State<AddFarmerScreen> createState() =>
      _AddFarmerScreenState();
}

class _AddFarmerScreenState
    extends State<AddFarmerScreen> {

  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final cropController = TextEditingController();
  final sizeController = TextEditingController();

  bool saving = false;
  List<dynamic> farmBoundary = [];

  Future<void> saveFarmer() async {

  setState(() {
    saving = true;
  });

  try {

    final prefs =
        await SharedPreferences.getInstance();

    final userId =
        prefs.getString("userId");
print("CURRENT USER ID: $userId");
    if (userId == null) {
      throw Exception(
        "User not logged in",
      );
    };
print("Saving farm for user: $userId");
      await ApiService.addFarmer({
  "ownerId": userId,

  "name": nameController.text,
  "location": locationController.text,
  "crop": cropController.text,
  "farm_size": sizeController.text,

  "geometry": {
    "type": "Polygon",
    "points": farmBoundary.map((p) {
      return {
        "lat": p.latitude,
        "lon": p.longitude
      };
    }).toList()
  }
});
      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

    } finally {

      setState(() {
        saving = false;
      });

    }
  }

  Widget buildField(
    String label,
    TextEditingController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border:
              const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "➕ Add Farmer",
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [

            buildField(
              "Farmer Name",
              nameController,
            ),

            buildField(
              "Location",
              locationController,
            ),

            buildField(
              "Crop",
              cropController,
            ),

            buildField(
              "Farm Size",
              sizeController,
            ),


            const SizedBox(height: 10),
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    icon: const Icon(Icons.map),
    label: const Text(
      "Draw Farm Boundary",
    ),
    onPressed: () async {

      final points = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const DrawFarmScreen(),
        ),
      );

      if (points != null) {
        setState(() {
          farmBoundary = points;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              "${farmBoundary.length} boundary points saved",
            ),
          ),
        );
      }
    },
  ),
),

if (farmBoundary.isNotEmpty)
  Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(
      "✅ Boundary saved (${farmBoundary.length} points)",
      style: const TextStyle(
        color: Colors.green,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),

const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed: saving || farmBoundary.length < 3
    ? null
    : saveFarmer,

                child: saving
                    ? const CircularProgressIndicator()
                    : const Text(
                        "SAVE FARMER",
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}