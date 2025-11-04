// Test file to check imports and basic functionality
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'lib/features/common/services/location_service.dart';
import 'lib/features/address/data/providers/address_service.dart';
import 'lib/features/dashboard/presentation/home_screen.dart';

void main() {
  // This file is just to test imports and compilation
  print('Testing imports...');
  
  // Test LocationService instantiation
  final locationService = LocationService();
  print('LocationService created: $locationService');
  
  // Test basic functionality
  print('All imports successful!');
}