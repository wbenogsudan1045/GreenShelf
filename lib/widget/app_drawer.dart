import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Text(
              "Menu",
              style: TextStyle(fontSize: 22, color: Colors.white),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () => Navigator.pushNamed(context, '/home'),
          ),
          ListTile(
            leading: const Icon(Icons.devices),
            title: const Text("Devices"),
            onTap: () => Navigator.pushNamed(context, '/devices'),
          ),
          ExpansionTile(
            leading: const Icon(Icons.category),
            title: const Text("Categories"),
            children: [
              ListTile(
                title: const Text("Personal Electronics"),
                onTap: () =>
                    Navigator.pushNamed(context, '/personal_electronics'),
              ),
              ListTile(
                title: const Text("Computing & Office Equipment"),
                onTap: () => Navigator.pushNamed(context, '/computing_office'),
              ),
              ListTile(
                title: const Text("Entertainment & Media"),
                onTap: () =>
                    Navigator.pushNamed(context, '/entertainment_media'),
              ),
              ListTile(
                title: const Text("Household Appliances"),
                onTap: () =>
                    Navigator.pushNamed(context, '/household_appliances'),
              ),
              ListTile(
                title: const Text("Batteries & Accessories"),
                onTap: () =>
                    Navigator.pushNamed(context, '/batteries_accessories'),
              ),
              ListTile(
                title: const Text("Miscellaneous / Others"),
                onTap: () => Navigator.pushNamed(context, '/miscellaneous'),
              ),
            ],
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            onTap: () => Navigator.pushNamed(context, '/profile'),
          ),
          ListTile(
            leading: const Icon(Icons.summarize),
            title: const Text("Summary"),
            onTap: () => Navigator.pushNamed(context, '/summary'),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
    );
  }
}
