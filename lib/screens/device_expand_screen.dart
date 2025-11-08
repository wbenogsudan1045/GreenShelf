import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/device_item.dart';
import '../theme/app_colors.dart';
import '../widget/edit_device.dart';
import '../widget/view_device_history.dart'; // 👈 added import for the new history modal

class DeviceExpandScreen extends StatefulWidget {
  final DeviceItem device;

  const DeviceExpandScreen({super.key, required this.device});

  @override
  State<DeviceExpandScreen> createState() => _DeviceExpandScreenState();
}

class _DeviceExpandScreenState extends State<DeviceExpandScreen> {
  final _supabase = Supabase.instance.client;
  String? _displayImage;
  List<String> _attachments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDeviceImages();
  }

  /// Loads both display image (from device record)
  /// and attachments (from device_images table)
  Future<void> _loadDeviceImages() async {
    try {
      _displayImage = widget.device.displayImageUrl;

      final response = await _supabase
          .from('device_images')
          .select('image_url')
          .eq('device_id', widget.device.id)
          .order('created_at', ascending: false);

      const storageBaseUrl =
          'https://<your-project-id>.supabase.co/storage/v1/object/public/';

      _attachments = (response as List)
          .map((img) {
            final url = img['image_url'] as String? ?? '';
            return url.startsWith('http') ? url : '$storageBaseUrl$url';
          })
          .where((url) => url.isNotEmpty)
          .toList();

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint("❌ Error loading device images: $e");
      setState(() => _isLoading = false);
    }
  }

  /// Opens the edit device bottom sheet
  Future<void> _openEditDevice(DeviceItem device) async {
    final updatedDevice = await showModalBottomSheet<DeviceItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditDevice(device: device),
    );

    if (updatedDevice != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DeviceExpandScreen(device: updatedDevice),
        ),
      );
    }
  }

  /// Opens the View History modal
  void _showDeviceHistory(BuildContext context, int deviceId) {
    showDialog(
      context: context,
      builder: (_) => ViewDeviceHistory(deviceId: deviceId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;

    return Scaffold(
      backgroundColor: AppColors.sage,
      appBar: AppBar(
        title: Text(device.name),
        backgroundColor: AppColors.sage,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // === Display Image ===
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            _displayImage != null && _displayImage!.isNotEmpty
                            ? Image.network(
                                _displayImage!,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const SizedBox(
                                        height: 200,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    },
                                errorBuilder: (_, __, ___) => Container(
                                  height: 200,
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: Icon(
                                      Icons.broken_image,
                                      size: 70,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                height: 200,
                                color: Colors.grey[200],
                                child: const Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 70,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),

                      // === Device Info ===
                      Text(
                        device.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        "Age: ${device.ageInYears} year${device.ageInYears != 1 ? 's' : ''} old",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        "Status: ${device.status}",
                        style: TextStyle(
                          fontSize: 16,
                          color: device.status.toLowerCase().contains("working")
                              ? Colors.green
                              : device.status.toLowerCase().contains("broken")
                              ? Colors.red
                              : Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        "Category: ${device.category}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        "Purchased: ${device.dateBought?.toLocal().toString().split(' ')[0] ?? 'Unknown'}",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // === Attachments Section ===
                      const Text(
                        "Attachments:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      _attachments.isNotEmpty
                          ? SizedBox(
                              height: 110,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _attachments.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, index) {
                                  final imageUrl = _attachments[index];
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      imageUrl,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null) {
                                              return child;
                                            }
                                            return const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            );
                                          },
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 100,
                                        height: 100,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.broken_image,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            )
                          : const Text(
                              "No attachments available.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),

      // === Two Buttons: Edit & History ===
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: "history_btn",
            backgroundColor: Colors.blueGrey,
            onPressed: () => _showDeviceHistory(context, device.id),
            icon: const Icon(Icons.history, color: Colors.white),
            label: const Text("History"),
          ),
          const SizedBox(width: 10),
          FloatingActionButton(
            heroTag: "edit_btn",
            backgroundColor: AppColors.ink,
            onPressed: () => _openEditDevice(device),
            child: const Icon(Icons.edit, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
