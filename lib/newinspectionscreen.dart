import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:finalproject/databasehelper.dart';
import 'package:finalproject/inspection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:geolocator/geolocator.dart';

class NewInspectionScreen extends StatefulWidget {
  final Inspection? existingInspection;
  const NewInspectionScreen({super.key, this.existingInspection});

  @override
  State<NewInspectionScreen> createState() => _NewInspectionScreenState();
}

class _NewInspectionScreenState extends State<NewInspectionScreen> {
  final propertyController = TextEditingController();
  final descriptionController = TextEditingController();
  final List<File> images = [];
  final ratings = ["Excellent", "Good", "Fair", "Poor"];
  String selectedRating = "Good";
  double? latitude;
  double? longitude;
  bool isLoadingLocation = false;
  final formatter = DateFormat('dd/MM/yyyy hh:mm a');

  @override
  void initState() {
    super.initState();
    if (widget.existingInspection != null) {
      propertyController.text = widget.existingInspection!.propertyName;
      descriptionController.text = widget.existingInspection!.description;
      selectedRating = widget.existingInspection!.rating;
      latitude = widget.existingInspection!.latitude;
      longitude = widget.existingInspection!.longitude;
      images.addAll(widget.existingInspection!.photos
          .split(',')
          .map((path) => File(path)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingInspection == null
            ? "New Inspection"
            : "Update Inspection"),
        backgroundColor: const Color(0xFF1976D2),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Name
            TextField(
              controller: propertyController,
              decoration: const InputDecoration(
                labelText: "Property Name / Address",
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Inspection Description",
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Rating Dropdown
            DropdownButtonFormField<String>(
              value: selectedRating,
              items: ratings
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => setState(() => selectedRating = v!),
              decoration: const InputDecoration(
                labelText: "Overall Rating",
                prefixIcon: Icon(Icons.star),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // GPS Location
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("GPS Location",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (latitude != null && longitude != null) ...[
                    Text("Latitude: $latitude"),
                    Text("Longitude: $longitude"),
                  ] else
                    const Text("Location not captured yet"),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoadingLocation ? null : getCurrentLocation,
                      icon: isLoadingLocation
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(
                          isLoadingLocation ? "Getting Location..." : "Get Location"),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Photos Section
            const Text("Photos (Minimum 3 required)",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: takePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Camera"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Image Grid
            buildPhotoGrid(),
            const SizedBox(height: 20),

            // Save / Update button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: saveInspection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  widget.existingInspection == null ? "Save Inspection" : "Update Inspection",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPhotoGrid() {
    if (images.isEmpty) {
      return Container(
        height: 140,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
              SizedBox(height: 6),
              Text('No photos added yet', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                images[index],
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    images.removeAt(index);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> takePhoto() async {
    final picker = ImagePicker();
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, maxHeight: 900);
    if (pickedFile != null) {
      setState(() => images.add(File(pickedFile.path)));
    }
  }

  Future<void> getCurrentLocation() async {
    setState(() => isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception("Location service disabled.");

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception("Location permission denied forever.");
      }

      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        latitude = pos.latitude;
        longitude = pos.longitude;
        isLoadingLocation = false;
      });
      showMessage("Location captured successfully!");
    } catch (e) {
      setState(() => isLoadingLocation = false);
      showMessage("Error: $e");
    }
  }

  Future<void> saveInspection() async {
    if (propertyController.text.trim().isEmpty) {
      showMessage("Enter property name.");
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      showMessage("Enter description.");
      return;
    }
    if (images.length < 3) {
      showMessage("Add at least 3 photos.");
      return;
    }
    if (latitude == null || longitude == null) {
      showMessage("Capture GPS location.");
      return;
    }

    Directory appDir = await getApplicationDocumentsDirectory();
    List<String> storedPaths = [];
    for (var img in images) {
      String name =
          "${DateTime.now().millisecondsSinceEpoch}_${images.indexOf(img)}.png";
      String path = "${appDir.path}/$name";
      await img.copy(path);
      storedPaths.add(path);
    }

    final inspection = Inspection(
      widget.existingInspection?.id ?? 0,
      propertyController.text.trim(),
      descriptionController.text.trim(),
      selectedRating,
      latitude!,
      longitude!,
      formatter.format(DateTime.now()),
      storedPaths.join(','),
    );

    if (widget.existingInspection == null) {
      await DatabaseHelper().insertInspection(inspection);
      showMessage("Inspection saved!");
    } else {
      await DatabaseHelper().updateInspection(inspection);
      showMessage("Inspection updated!");
    }

    if (mounted) Navigator.pop(context);
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
