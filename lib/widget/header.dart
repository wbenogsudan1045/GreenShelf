import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/device_item.dart';
import '../theme/app_colors.dart';
import '../screens/device_expand_screen.dart';

class Header extends StatefulWidget {
  const Header({super.key});

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
  final TextEditingController _searchController = TextEditingController();
  final _supabase = Supabase.instance.client;

  Future<void> _searchDevice(BuildContext context) async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    try {
      final response = await _supabase
          .from('devices')
          .select()
          .ilike('name', '%$query%') // case-insensitive search
          .limit(1);

      if (response.isNotEmpty) {
        final device = DeviceItem.fromJson(response.first);

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DeviceExpandScreen(device: device)),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No device found")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error searching device: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          // Burger button → open drawer
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, size: 24, color: AppColors.ink),
              onPressed: () => Scaffold.of(context).openDrawer(),
              splashRadius: 22,
            ),
          ),

          // Search bar
          Expanded(
            child: Container(
              height: 40,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.blushAlt,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.black26, width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(1, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                textAlignVertical: TextAlignVertical.center,
                style: const TextStyle(color: AppColors.ink),
                onSubmitted: (_) => _searchDevice(context),
                decoration: InputDecoration(
                  prefixIcon: IconButton(
                    icon: const Icon(
                      Icons.search,
                      size: 20,
                      color: Colors.black54,
                    ),
                    onPressed: () => _searchDevice(context),
                  ),
                  hintText: 'Search',
                  hintStyle: const TextStyle(color: Colors.black54),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          // Profile button
          IconButton(
            icon: const Icon(Icons.person, size: 26, color: AppColors.ink),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            splashRadius: 22,
          ),
        ],
      ),
    );
  }
}
