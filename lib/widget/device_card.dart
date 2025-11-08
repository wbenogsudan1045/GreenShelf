import 'package:flutter/material.dart';
import '../models/device_item.dart';
import '../screens/device_expand_screen.dart';

class DeviceCard extends StatelessWidget {
  final DeviceItem device;

  const DeviceCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = device.displayImageUrl;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (ctx) => DeviceExpandScreen(device: device)),
      ),
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (imageUrl != null && imageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    imageUrl,
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, _, __) => const Icon(
                      Icons.broken_image,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
                )
              else
                const Icon(Icons.devices, size: 40, color: Colors.black54),
              const SizedBox(height: 8),
              Text(
                device.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),

              // ✅ Compute age dynamically using Dart getter
              Text(
                "Age: ${device.ageInYears} year${device.ageInYears != 1 ? 's' : ''}",
                style: const TextStyle(fontSize: 12),
              ),

              Text(
                "Status: ${device.status}",
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
