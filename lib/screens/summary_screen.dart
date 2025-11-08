// lib/screens/summary_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/device_item.dart';
import '../theme/app_colors.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _supabase = Supabase.instance.client;
  List<DeviceItem> _devices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  /// ✅ Fetch devices belonging only to logged-in user
  Future<void> _fetchDevices() async {
    setState(() => _loading = true);

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        setState(() {
          _devices = [];
          _loading = false;
        });
        return;
      }

      final response = await _supabase
          .from('devices')
          .select()
          .eq('user_id', user.id); // 👈 Filter by user_id

      setState(() {
        _devices = (response as List<dynamic>)
            .map((json) => DeviceItem.fromJson(json))
            .toList();
      });
    } catch (e) {
      debugPrint("❌ Error fetching devices: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to load devices")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Stats (from _devices filtered by user_id)
    final int totalDevices = _devices.length;
    final int workingDevices = _devices
        .where((d) => d.status.toLowerCase().contains("working"))
        .length;
    final int brokenDevices = _devices
        .where((d) => d.status.toLowerCase().contains("broken"))
        .length;
    final int recycledDevices = _devices
        .where((d) => d.status.toLowerCase().contains("recycled"))
        .length;

    final Map<String, int> categoryCount = {};
    for (DeviceItem device in _devices) {
      categoryCount[device.category] =
          (categoryCount[device.category] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: AppColors.sage,
      appBar: AppBar(
        backgroundColor: AppColors.sage,
        title: const Text("Summary"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  // 🟢 High-level stats
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double screenWidth = constraints.maxWidth;
                      const int crossAxisCount = 2;

                      final double cardWidth =
                          (screenWidth - 12 * (crossAxisCount - 1)) /
                          crossAxisCount;
                      final double cardHeight = cardWidth / 2;
                      final int rowCount = (4 / crossAxisCount).ceil();
                      final double gridHeight = rowCount * (cardHeight + 12);

                      return SizedBox(
                        height: gridHeight,
                        child: GridView.count(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: cardWidth / cardHeight,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildOverviewCard(
                              "Total",
                              totalDevices,
                              Colors.black87,
                            ),
                            _buildOverviewCard(
                              "Working",
                              workingDevices,
                              Colors.green,
                            ),
                            _buildOverviewCard(
                              "Broken",
                              brokenDevices,
                              Colors.red,
                            ),
                            _buildOverviewCard(
                              "Recycled",
                              recycledDevices,
                              Colors.orange,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // 📊 Device condition breakdown
                  _buildSectionCard(
                    title: "Device Condition",
                    children: [
                      _buildProgressRow(
                        "Working",
                        workingDevices,
                        totalDevices,
                        Colors.green,
                      ),
                      _buildProgressRow(
                        "Broken",
                        brokenDevices,
                        totalDevices,
                        Colors.red,
                      ),
                      _buildProgressRow(
                        "To be Recycled",
                        recycledDevices,
                        totalDevices,
                        Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 🗂 Category distribution
                  _buildSectionCard(
                    title: "By Category",
                    children: categoryCount.entries
                        .map(
                          (entry) => _buildCategoryRow(entry.key, entry.value),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
    );
  }

  // ✅ Overview card
  Widget _buildOverviewCard(String label, int value, Color color) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Section card
  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  // ✅ Row with progress bar
  Widget _buildProgressRow(String label, int value, int total, Color color) {
    final double percentage = total > 0 ? value / total : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 14)),
              Text(
                "$value",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: percentage,
            color: color,
            backgroundColor: Colors.grey[200],
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  // ✅ Category row
  Widget _buildCategoryRow(String category, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              category,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.blush,
            ),
          ),
        ],
      ),
    );
  }
}
