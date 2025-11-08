// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widget/header.dart';
import '../widget/app_drawer.dart';
import '../models/profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;

  bool _loading = true;
  Profile? _profile;
  int _deviceCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        // no logged in user
        setState(() => _loading = false);
        return;
      }

      // Fetch profile row (maybeSingle returns null if not found)
      final profileResp = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profileResp != null) {
        // Cast to Map and build Profile model
        final profileMap = Map<String, dynamic>.from(profileResp as Map);
        final profile = Profile.fromJson(profileMap);

        // Fetch user's devices (we only need count here)
        final deviceRows = await _supabase
            .from('devices')
            .select()
            .eq('user_id', user.id);

        // deviceRows is a List<dynamic>; length gives the count
        final deviceCount = (deviceRows as List<dynamic>).length;

        setState(() {
          _profile = profile;
          _deviceCount = deviceCount;
          _loading = false;
        });
      } else {
        // Profile row missing
        setState(() => _loading = false);
      }
    } catch (e, st) {
      debugPrint('Error fetching profile: $e\n$st');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9DB79B),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  const Header(),
                  const SizedBox(height: 30),

                  // Avatar
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Profile details card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      color: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow(
                              "Username",
                              _profile?.username ?? "Not set",
                            ),
                            const Divider(),
                            _buildInfoRow(
                              "Email",
                              _profile?.email ??
                                  _supabase.auth.currentUser?.email ??
                                  "Unknown",
                            ),
                            const Divider(),
                            _buildInfoRow(
                              "Created At",
                              _profile != null
                                  ? _profile!.createdAt
                                        .toLocal()
                                        .toString()
                                        .split(' ')
                                        .first
                                  : "Unknown",
                            ),
                            const Divider(),
                            _buildInfoRow(
                              "Devices Owned",
                              _deviceCount.toString(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
