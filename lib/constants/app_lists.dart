import 'package:flutter/material.dart';
import 'package:recycle_muscat_app_flutter/Screens/home/home_screen.dart';
import 'package:recycle_muscat_app_flutter/Screens/profile/profile_screen.dart';
import 'package:recycle_muscat_app_flutter/Screens/settings/settings_screen.dart';
import 'package:recycle_muscat_app_flutter/model/recycle_muscat_item_model.dart';

List<RecycleMuscatHomeItemModel> recycleMuscatHomeItemList = [
  RecycleMuscatHomeItemModel(description: 'Learn how to sort your waste properly', title: 'Waste Sorting', image: 'assets/images/waste.png'),
  RecycleMuscatHomeItemModel(description: 'Find recycling centers near you', title: 'Nearby Centers', image: 'assets/images/nearby.png'),
  RecycleMuscatHomeItemModel(description: 'Educational recourses about recycling', title: 'Learn', image: 'assets/images/learn.png'),

];

final List<Widget> pages = const [
  HomeScreen(),
  ProfileScreen(),
  SettingsScreen(),
];