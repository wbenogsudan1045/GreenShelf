import 'package:flutter/material.dart';
import 'package:greenshelf/widget/device_card.dart';
import '../theme/app_colors.dart';
import '../widget/header.dart';
import '../widget/app_drawer.dart';
import '../widget/add_device.dart';
import '../models/device_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<DeviceItem> _devices = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  /// Fetch only devices for the logged-in user
  Future<void> _fetchDevices() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        setState(() {
          _error = "You must be logged in.";
          _loading = false;
        });
        return;
      }

      // 👇 Filter devices by user_id column
      final data = await _supabase
          .from('devices')
          .select()
          .eq('user_id', user.id);

      debugPrint("Devices raw data: $data");

      setState(() {
        _devices = (data as List<dynamic>).map((e) {
          final map = Map<String, dynamic>.from(e as Map);
          return DeviceItem.fromJson(map);
        }).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  /// Open modal and insert into Supabase
  void _openAddDeviceModal() {
    showDialog(
      context: context,
      builder: (ctx) => AddDeviceModal(
        onAddDevice: (device) async {
          Navigator.of(ctx).pop();
          try {
            await _supabase.from('devices').insert(device.toJson());

            // Refresh list
            await _fetchDevices();

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Device added")));
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text("Failed to add device: $e")));
          }
        },
      ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Header(),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "Devices",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _error != null
                        ? Center(child: Text("Error: $_error"))
                        : _devices.isEmpty
                        ? const Center(child: Text("No devices found"))
                        : GridView.builder(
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
                ),
              ],
            ),

            // ✅ Floating button to add devices
            AddDeviceButton(onPressed: _openAddDeviceModal),
          ],
        ),
      ),
    );
  }
}
