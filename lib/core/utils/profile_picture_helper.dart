import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ProfilePictureHelper {
  static const String _keySelectedAvatar = 'selected_profile_asset';
  static const String _keyCapturedImagePath = 'captured_profile_image_path';
  static const String _defaultAvatar = 'assets/profile.png'; // This will be handled gracefully by ProfilePictureWidget

  /// Get the currently selected profile picture asset path or captured image path
  static Future<String> getCurrentProfilePicture() async {
    final prefs = await SharedPreferences.getInstance();
    
    // First check for captured images
    final capturedImagePath = prefs.getString(_keyCapturedImagePath);
    if (capturedImagePath != null && await File(capturedImagePath).exists()) {
      return capturedImagePath;
    }
    
    // Then check for asset paths
    final storedPath = prefs.getString(_keySelectedAvatar) ?? _defaultAvatar;
    
    // Validate the stored path - reject base64 data URLs
    if (_isValidAssetPath(storedPath)) {
      return storedPath;
    } else {
      // If invalid (like base64 data), clean it up and return default
      await _cleanupInvalidData();
      return _defaultAvatar;
    }
  }

  /// Check if the current profile picture is a captured image (not an asset)
  static Future<bool> isCapturedImage() async {
    final prefs = await SharedPreferences.getInstance();
    final capturedImagePath = prefs.getString(_keyCapturedImagePath);
    return capturedImagePath != null && await File(capturedImagePath).exists();
  }

  /// Validate if the stored path is a valid asset path (not base64 data)
  static bool _isValidAssetPath(String path) {
    // Check if it's base64 data URL
    if (path.startsWith('data:image/')) {
      print('⚠️  Base64 image data detected in SharedPreferences: ${path.substring(0, 50)}...');
      print('🧹 This will be cleaned up to prevent AssetImage errors');
      return false;
    }
    
    // Check if it contains base64 data anywhere
    if (path.contains('base64,')) {
      print('⚠️  Base64 data detected in path: ${path.substring(0, 50)}...');
      return false;
    }
    
    // Check if it's a reasonable asset path
    if (path.startsWith('assets/') && path.endsWith('.png')) {
      return true;
    }
    
    // For backward compatibility, allow other asset formats
    if (path.startsWith('assets/')) {
      final validExtensions = ['.jpg', '.jpeg', '.gif', '.bmp', '.webp'];
      return validExtensions.any((ext) => path.toLowerCase().endsWith(ext));
    }
    
    return false;
  }

  /// Save the selected profile picture asset path
  static Future<void> saveProfilePicture(String assetPath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySelectedAvatar, assetPath);
    // Clear captured image when selecting an asset
    await prefs.remove(_keyCapturedImagePath);
  }

  /// Save a captured image from camera or gallery
  static Future<void> saveCapturedImage(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    
    try {
      // Copy the image to app's documents directory for persistence
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final newPath = path.join(appDir.path, fileName);
      
      // Copy the file
      await File(imagePath).copy(newPath);
      
      // Save the new path
      await prefs.setString(_keyCapturedImagePath, newPath);
      
      // Clear asset selection when using captured image
      await prefs.remove(_keySelectedAvatar);
      
      print('✅ Captured image saved to: $newPath');
    } catch (e) {
      print('❌ Error saving captured image: $e');
      throw Exception('Failed to save captured image');
    }
  }

  /// Reset to default profile picture
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Delete captured image file if it exists
    final capturedImagePath = prefs.getString(_keyCapturedImagePath);
    if (capturedImagePath != null && await File(capturedImagePath).exists()) {
      try {
        await File(capturedImagePath).delete();
        print('✅ Deleted captured image: $capturedImagePath');
      } catch (e) {
        print('⚠️ Could not delete captured image: $e');
      }
    }
    
    // Clear both preferences and set default
    await prefs.remove(_keyCapturedImagePath);
    await prefs.setString(_keySelectedAvatar, _defaultAvatar);
  }

  /// Get default profile picture
  static String getDefaultProfilePicture() {
    return _defaultAvatar;
  }

  /// Check if a profile picture is set (not default)
  static Future<bool> hasCustomProfilePicture() async {
    final current = await getCurrentProfilePicture();
    return current != _defaultAvatar;
  }

  /// Clean up invalid data from SharedPreferences
  static Future<void> _cleanupInvalidData() async {
    print('🧹 Cleaning up invalid profile picture data from SharedPreferences');
    final prefs = await SharedPreferences.getInstance();
    
    // Clean up invalid captured images
    final capturedImagePath = prefs.getString(_keyCapturedImagePath);
    if (capturedImagePath != null && !await File(capturedImagePath).exists()) {
      await prefs.remove(_keyCapturedImagePath);
      print('✅ Removed reference to non-existent captured image');
    }
    
    // Clean up invalid asset paths
    await prefs.remove(_keySelectedAvatar);
    print('✅ Invalid profile picture data removed');
  }

  /// Public method to manually clean up invalid profile picture data
  static Future<void> cleanupInvalidData() async {
    await _cleanupInvalidData();
  }

  /// Check if stored data is valid without returning the path
  static Future<bool> isStoredDataValid() async {
    final prefs = await SharedPreferences.getInstance();
    final storedPath = prefs.getString(_keySelectedAvatar);
    
    if (storedPath == null) return true; // No data is valid (will use default)
    
    return _isValidAssetPath(storedPath);
  }
}