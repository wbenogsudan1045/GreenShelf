import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewDeviceHistory extends StatefulWidget {
  final int deviceId;
  const ViewDeviceHistory({super.key, required this.deviceId});

  @override
  State<ViewDeviceHistory> createState() => _ViewDeviceHistoryState();
}

class _ViewDeviceHistoryState extends State<ViewDeviceHistory> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _updates = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchUpdates();
  }

  Future<void> _fetchUpdates() async {
    final data = await _supabase
        .from('device_updates')
        .select()
        .eq('device_id', widget.deviceId)
        .order('updated_at', ascending: false);

    setState(() {
      _updates = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Device Update History"),
      content: _loading
          ? const Center(child: CircularProgressIndicator())
          : _updates.isEmpty
          ? const Text("No update history found.")
          : SizedBox(
              width: 400,
              height: 450,
              child: ListView.builder(
                itemCount: _updates.length,
                itemBuilder: (context, index) {
                  final update = _updates[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        update['name'] ?? 'Unnamed Device',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "Status: ${update['status']}\n"
                        "Category: ${update['category']}\n"
                        "Age: ${update['age']} years\n"
                        "Purchased: ${update['date_bought'] ?? 'Unknown'}\n"
                        "Updated at: ${update['updated_at']}",
                      ),
                    ),
                  );
                },
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}
