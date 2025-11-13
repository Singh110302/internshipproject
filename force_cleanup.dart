import 'package:shared_preferences/shared_preferences.dart';

/// Utility script to force cleanup invalid profile picture data
Future<void> main() async {
  print('🧹 Starting forced cleanup of invalid profile picture data...');
  
  try {
    final prefs = await SharedPreferences.getInstance();
    
    // Check what's currently stored
    final currentValue = prefs.getString('selected_profile_asset');
    print('📄 Current stored value: $currentValue');
    
    if (currentValue != null) {
      if (currentValue.startsWith('data:image/') || currentValue.contains('base64')) {
        print('🔍 Detected base64 data! Cleaning up...');
        await prefs.remove('selected_profile_asset');
        print('✅ Successfully removed invalid base64 data from SharedPreferences');
      } else {
        print('✅ Stored data appears valid (not base64)');
      }
    } else {
      print('ℹ️ No profile picture data stored - this is fine');
    }
    
    // Verify cleanup
    final afterCleanup = prefs.getString('selected_profile_asset');
    print('🔍 After cleanup check: $afterCleanup');
    
    print('🎉 Cleanup completed successfully!');
    
  } catch (e) {
    print('❌ Error during cleanup: $e');
  }
}