import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widget/header.dart';
import '../widget/app_drawer.dart';
import '../widget/summary_card.dart';
import '../widget/tab_card.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalDevices = 0;
  Map<String, int> _statusCounts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDeviceSummary();
  }

  Future<void> _fetchDeviceSummary() async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        setState(() {
          _totalDevices = 0;
          _statusCounts = {};
          _loading = false;
        });
        return;
      }

      final response = await supabase
          .from('devices')
          .select()
          .eq('user_id', user.id); // 👈 Filter by user_id

      final devices = response as List<dynamic>;

      final total = devices.length;

      final counts = <String, int>{};
      for (var d in devices) {
        final status = (d['status'] ?? '').toString();
        counts[status] = (counts[status] ?? 0) + 1;
      }

      setState(() {
        _totalDevices = total;
        _statusCounts = counts;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Error fetching summary: $e");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sage,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const Header(),
                  const SizedBox(height: 32),

                  const Text(
                    "Total Devices",
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    _totalDevices.toString(),
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SummaryCard(
                          title: "Working",
                          value: (_statusCounts["Working"] ?? 0).toString(),
                        ),
                        SummaryCard(
                          title: "Broken",
                          value: (_statusCounts["Broken"] ?? 0).toString(),
                        ),
                        SummaryCard(
                          title: "To be recycled",
                          value: (_statusCounts["To be recycled"] ?? 0)
                              .toString(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Tabs from dummy data
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: dummyTabs.map((tab) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: TabCard(
                            label: tab.label,
                            onTap: tab.route.isNotEmpty
                                ? () => Navigator.pushNamed(context, tab.route)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
      ),
    );
  }
}
