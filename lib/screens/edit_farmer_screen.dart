import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'draw_farm_screen.dart';

class EditFarmerScreen extends StatefulWidget {
  final String farmerId;
  final Map<String, dynamic> farmer;

  const EditFarmerScreen({
    super.key,
    required this.farmerId,
    required this.farmer,
  });

  @override
  State<EditFarmerScreen> createState() =>
      _EditFarmerScreenState();
}

class _EditFarmerScreenState
    extends State<EditFarmerScreen> {
  late TextEditingController nameController;
  late TextEditingController cropController;
  late TextEditingController locationController;
  late TextEditingController sizeController;

  bool saving = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.farmer["name"],
    );

    cropController = TextEditingController(
      text: widget.farmer["crop"],
    );

    locationController =
        TextEditingController(
      text: widget.farmer["location"],
    );

    sizeController = TextEditingController(
      text:
          widget.farmer["farm_size"]
              .toString(),
    );
  }

  Future<void> saveChanges() async {
    setState(() {
      saving = true;
    });

    try {
      await ApiService.updateFarmer(
        widget.farmerId,
        {
          "name": nameController.text,
          "crop": cropController.text,
          "location":
              locationController.text,
          "farm_size":
              sizeController.text,
        },
      );

      if (mounted) {
        Navigator.pop(
          context,
          true,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    setState(() {
      saving = false;
    });
  }

  Widget buildField(
    String label,
    TextEditingController controller,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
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
  Widget build(
      BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Edit Farm"),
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
              "Crop",
              cropController,
            ),

            buildField(
              "Location",
              locationController,
            ),

            buildField(
              "Farm Size",
              sizeController,
            ),
SizedBox(
  width: double.infinity,

  child: ElevatedButton.icon(

    icon: const Icon(
      Icons.delete,
    ),

    label: const Text(
      "DELETE FARM",
    ),

    onPressed: () async {

      final confirm =
          await showDialog<bool>(

        context: context,

        builder: (_) =>
            AlertDialog(

          title: const Text(
            "Delete Farm?",
          ),

          content: const Text(
            "This action cannot be undone.",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child:
                  const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child:
                  const Text("Delete"),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      await ApiService.deleteFarmer(
        widget.farmerId,
      );

      if (mounted) {

        Navigator.pop(
          context,
          true,
        );

      }
    },
  ),
),

const SizedBox(
  height: 20,
),
            const SizedBox(
              height: 20,
            ),

            SizedBox(
              width: double.infinity,
              child:
                  ElevatedButton.icon(
                icon:
                    const Icon(Icons.map),
                label: const Text(
                  "REDRAW FARM BOUNDARY",
                ),
                onPressed: () async {
                  final points =
                      await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const DrawFarmScreen(),
                    ),
                  );

                  if (points != null) {
                    await ApiService
                        .updatePolygon(
                      widget.farmerId,
                      points.map((p) {
                        return {
                          "lat":
                              p.latitude,
                          "lon":
                              p.longitude,
                        };
                      }).toList(),
                    );

                    if (mounted) {
                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Boundary updated successfully",
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(
              width: double.infinity,
              child:
                  ElevatedButton(
                onPressed:
                    saving
                        ? null
                        : saveChanges,
                child: saving
                    ? const CircularProgressIndicator()
                    : const Text(
                        "SAVE CHANGES",
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}