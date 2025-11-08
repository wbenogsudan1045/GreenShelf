// lib/screens/categories/batteries_accessories_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_colors.dart';
import '../../widget/header.dart';
import '../../widget/app_drawer.dart';
import '../../widget/add_device.dart';
import '../../models/device_item.dart';
import '../../widget/device_card.dart';

class BatteriesAccessoriesScreen extends StatefulWidget {
  const BatteriesAccessoriesScreen({super.key});

  @override
  State<BatteriesAccessoriesScreen> createState() =>
      _BatteriesAccessoriesScreenState();
}

class _BatteriesAccessoriesScreenState
    extends State<BatteriesAccessoriesScreen> {
  final _supabase = Supabase.instance.client;
  List<DeviceItem> _devices = [];
  bool _loading = true;

  final String categoryName = 'Batteries & Accessories';

  @override
  void initState() {
    super.initState();
    _loadCategoryDevices();
  }

  Future<void> _loadCategoryDevices() async {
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
          .eq('category', categoryName)
          .eq('user_id', user.id);

      setState(() {
        _devices = (response as List<dynamic>)
            .map((json) => DeviceItem.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      });
    } catch (e) {
      debugPrint("Error fetching devices: $e");
      setState(() {
        _devices = [];
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _addDevice(DeviceItem device) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in to add devices')),
        );
        return;
      }

      final inserted = await _supabase
          .from('devices')
          .insert({
            'name': device.name,
            'status': device.status,
            'category': categoryName, // enforce this screen's category
            'user_id': user.id,
          })
          .select()
          .single();

      setState(() {
        _devices.add(DeviceItem.fromJson(Map<String, dynamic>.from(inserted)));
      });
    } catch (e) {
      debugPrint("Error inserting device: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to add device")));
    }
  }

  void _openAddDeviceModal() {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must be logged in to add devices')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AddDeviceModal(onAddDevice: _addDevice),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sage,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const Header(),
                const SizedBox(height: 16),
                Text(
                  categoryName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _devices.isEmpty
                      ? const Center(
                          child: Text(
                            "No items in this category yet...",
                            style: TextStyle(fontSize: 14),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _devices.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.9,
                              ),
                          itemBuilder: (context, index) {
                            final device = _devices[index];
                            return DeviceCard(device: device);
                          },
                        ),
                ),
              ],
            ),
            AddDeviceButton(onPressed: _openAddDeviceModal),
          ],
        ),
      ),
    );
  }
}
