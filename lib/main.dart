import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Screens
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/login_screen.dart';
import 'screens/category_screens/batteries_accessories_screen.dart';
import 'screens/category_screens/computing_office_screen.dart';
import 'screens/category_screens/entertainment_media_screen.dart';
import 'screens/category_screens/household_appliances_screen.dart';
import 'screens/category_screens/miscellaneous_screen.dart';
import 'screens/category_screens/personal_electronics_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/summary_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tsuokfqxhjnufmcdgxqe.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRzdW9rZnF4aGpudWZtY2RneHFlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTg1MzU2MTEsImV4cCI6MjA3NDExMTYxMX0.xP63eu_YQT9AxT7AjtjcUlFr9IGBQO6Vw52WwyCl5_Y', // replace with your anon/public API key
  );

  runApp(const GreenShelf());
}

class GreenShelf extends StatelessWidget {
  const GreenShelf({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenShelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: const OnboardingScreen(), // entry point
      routes: {
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/categories': (context) => const CategoriesScreen(),
        '/login': (context) => const LoginScreen(),
        '/devices': (context) => const DevicesScreen(),
        '/summary': (context) => const SummaryScreen(),
        '/personal_electronics': (context) => const PersonalElectronicsScreen(),
        '/computing_office': (context) => const ComputingOfficeScreen(),
        '/entertainment_media': (context) => const EntertainmentMediaScreen(),
        '/household_appliances': (context) => const HouseholdAppliancesScreen(),
        '/batteries_accessories': (context) =>
            const BatteriesAccessoriesScreen(),
        '/miscellaneous': (context) => const MiscellaneousScreen(),
      },
    );
  }
}
