import 'package:flutter/material.dart';
import '../models/summary_item.dart';
import '../models/tab_item.dart';
import '../models/category_item.dart';
import '../screens/category_screens/personal_electronics_screen.dart';
import '../screens/category_screens/computing_office_screen.dart';
import '../screens/category_screens/entertainment_media_screen.dart';
import '../screens/category_screens/household_appliances_screen.dart';
import '../screens/category_screens/batteries_accessories_screen.dart';
import '../screens/category_screens/miscellaneous_screen.dart';


// 🔹 Dummy summary data
const List<SummaryItem> dummySummaries = [
  SummaryItem(title: "Working", value: "8"),
  SummaryItem(title: "Broken", value: "4"),
  SummaryItem(title: "To be Recycled", value: "2"),
];

// 🔹 Dummy tab data
const List<TabItem> dummyTabs = [
  TabItem(label: "Categories", route: "/categories"),
  TabItem(label: "Devices", route: "/devices"),
  TabItem(label: "Summary", route: "/summary"), // blank placeholder
];

const List<CategoryItem> dummyCategories = [
  CategoryItem(
    icon: Icons.smartphone,
    label: "Personal Electronics",
    screen: PersonalElectronicsScreen(),
  ),
  CategoryItem(
    icon: Icons.computer,
    label: "Computing & Office Equipment",
    screen: ComputingOfficeScreen(),
  ),
  CategoryItem(
    icon: Icons.tv,
    label: "Entertainment & Media",
    screen: EntertainmentMediaScreen(),
  ),
  CategoryItem(
    icon: Icons.kitchen,
    label: "Household Appliances",
    screen: HouseholdAppliancesScreen(),
  ),
  CategoryItem(
    icon: Icons.battery_charging_full,
    label: "Batteries & Accessories",
    screen: BatteriesAccessoriesScreen(),
  ),
  CategoryItem(
    icon: Icons.lightbulb,
    label: "Miscellaneous / Others",
    screen: MiscellaneousScreen(),
  ),
];

