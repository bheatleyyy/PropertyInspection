import 'dart:io';
import 'package:flutter/material.dart';
import 'package:finalproject/databasehelper.dart';
import 'package:finalproject/inspection.dart';
import 'package:finalproject/loginscreen.dart';
import 'package:finalproject/newinspectionscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Inspection> inspections = [];
  String username = "User";

  @override
  void initState() {
    super.initState();
    loadUsername();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1976D2),
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NewInspectionScreen()),
          );
          loadData();
        },
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Smart Property Inspection",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Welcome, $username",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: showLogoutDialog,
                ),
              ],
            ),
          ),

          Expanded(
            child: inspections.isEmpty
                ? const Center(
                    child: Text(
                      "No inspections found.\nTap + to add a new inspection",
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: inspections.length,
                    itemBuilder: (_, index) {
                      final item = inspections[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: loadImage(item.photos),
                          ),
                          title: Text(item.propertyName,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(item.description,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => editInspection(item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteInspection(item.id),
                              ),
                            ],
                          ),
                          onTap: () => showDetails(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget loadImage(String path) {
    if (path.isEmpty || path == "NA") {
      return const Icon(Icons.image_not_supported, size: 50, color: Colors.grey);
    }
    final file = File(path.split(',').first);
    return file.existsSync()
        ? Image.file(file, width: 50, height: 50, fit: BoxFit.cover)
        : const Icon(Icons.broken_image, size: 50, color: Colors.grey);
  }

  Future<void> loadUsername() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? "User";
    });
  }

  Future<void> loadData() async {
    inspections = await DatabaseHelper().getAllInspections();
    setState(() {});
  }

  void deleteInspection(int id) async {
    await DatabaseHelper().deleteInspection(id);
    loadData();
  }

  void editInspection(Inspection item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewInspectionScreen(existingInspection: item),
      ),
    ).then((_) => loadData());
  }

  void showDetails(Inspection item) {
    final photos = item.photos.split(',');

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photos Gallery
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      itemCount: photos.length,
                      itemBuilder: (context, index) {
                        final file = File(photos[index]);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: file.existsSync()
                              ? Image.file(file, fit: BoxFit.cover)
                              : const Icon(Icons.broken_image, size: 50),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    item.propertyName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(item.description, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.rating,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text("Latitude: ${item.latitude}", style: const TextStyle(fontSize: 14)),
                  Text("Longitude: ${item.longitude}", style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 8),
                  Text("Date: ${item.date}", style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        openMap(item.latitude, item.longitude);
                      },
                      icon: const Icon(Icons.map),
                      label: const Text("Show Location"),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Close"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> openMap(double lat, double lng) async {
    final uri = Uri.parse("geo:$lat,$lng?q=$lat,$lng");
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: const Text("Logout")),
        ],
      ),
    );
  }
}
