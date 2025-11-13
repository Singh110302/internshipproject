import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../utils/profile_picture_helper.dart';

class ProfilePictureWidget extends StatefulWidget {
  final double size;
  final String? fallbackAsset;

  const ProfilePictureWidget({
    Key? key,
    this.size = 50.0,
    this.fallbackAsset,
  }) : super(key: key);

  @override
  _ProfilePictureWidgetState createState() => _ProfilePictureWidgetState();
}

class _ProfilePictureWidgetState extends State<ProfilePictureWidget> {
  String? _currentProfilePicture;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    try {
      final profilePicture = await ProfilePictureHelper.getCurrentProfilePicture();
      if (mounted && profilePicture != null) {
        setState(() {
          _currentProfilePicture = profilePicture;
          _hasError = false;
        });
      }
    } catch (e) {
      print('Error loading profile picture: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  bool _isBase64Image(String path) {
    return path.startsWith('data:image/');
  }

  bool _isFilePath(String path) {
    // Check if it's a file path (starts with '/')
    return path.startsWith('/');
  }

  bool _isValidAssetPath(String path) {
    // Check for base64 data URLs which should be handled differently
    if (_isBase64Image(path)) {
      return true; // Base64 is valid, but needs different handling
    }
    
    // Check if it's a file path
    if (_isFilePath(path)) {
      return true; // File paths are valid, but need different handling
    }
    
    // Check for valid asset path format
    if (!path.startsWith('assets/')) {
      return false;
    }
    
    // Check for valid image extensions
    final validExtensions = ['.png', '.jpg', '.jpeg', '.gif', '.bmp', '.webp'];
    return validExtensions.any((ext) => path.toLowerCase().endsWith(ext));
  }

  Uint8List? _decodeBase64Image(String base64String) {
    try {
      // Extract base64 data from data URL
      if (base64String.contains(',')) {
        base64String = base64String.split(',')[1];
      }
      return base64Decode(base64String);
    } catch (e) {
      print('Error decoding base64 image: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
      child: ClipOval(
        child: _buildProfileImage(),
      ),
    );
  }

  Widget _buildProfileImage() {
    // If there's an error or no profile picture, show default
    if (_hasError || _currentProfilePicture == null) {
      return _buildDefaultImage();
    }

    // Handle base64 images with Image.memory()
    if (_isBase64Image(_currentProfilePicture!)) {
      final imageData = _decodeBase64Image(_currentProfilePicture!);
      if (imageData != null) {
        return Image.memory(
          imageData,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('Image.memory error for base64 data: $error');
            // Clean up invalid base64 data and show default
            ProfilePictureHelper.cleanupInvalidData();
            return _buildDefaultImage();
          },
        );
      } else {
        // Failed to decode base64, clean up and show default
        ProfilePictureHelper.cleanupInvalidData();
        return _buildDefaultImage();
      }
    }

    // Handle file paths (captured images)
    if (_isFilePath(_currentProfilePicture!)) {
      final imageFile = File(_currentProfilePicture!);
      if (imageFile.existsSync()) {
        return Image.file(
          imageFile,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('Image.file error for $_currentProfilePicture: $error');
            // Trigger cleanup on error and rebuild with default
            ProfilePictureHelper.cleanupInvalidData();
            return _buildDefaultImage();
          },
        );
      } else {
        // File doesn't exist, clean up and show default
        ProfilePictureHelper.cleanupInvalidData();
        return _buildDefaultImage();
      }
    }

    // Handle regular asset paths
    if (_isValidAssetPath(_currentProfilePicture!)) {
      return Image.asset(
        _currentProfilePicture!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print('AssetImage error for $_currentProfilePicture: $error');
          // Trigger cleanup on error and rebuild with default
          ProfilePictureHelper.cleanupInvalidData();
          return _buildDefaultImage();
        },
      );
    }

    // Invalid path format, clean up and show default
    ProfilePictureHelper.cleanupInvalidData();
    return _buildDefaultImage();
  }

  Widget _buildDefaultImage() {
    final defaultAsset = widget.fallbackAsset ?? 'assets/profile/profile.png';
    
    return Image.asset(
      defaultAsset,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        print('Default image error for $defaultAsset: $error');
        // Last resort: show a simple icon
        return Container(
          width: widget.size,
          height: widget.size,
          color: Colors.grey.shade200,
          child: Icon(
            Icons.person,
            size: widget.size * 0.6,
            color: Colors.grey.shade400,
          ),
        );
      },
    );
  }

  /// Public method to refresh the profile picture
  void refresh() {
    _loadProfilePicture();
  }
}

/// A circular profile picture widget with consistent styling
class CircularProfilePicture extends StatelessWidget {
  const CircularProfilePicture({
    super.key,
    this.size = 40,
    this.borderWidth = 0,
    this.borderColor = Colors.transparent,
    this.onTap,
  });

  final double size;
  final double borderWidth;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ProfilePictureWidget(
      size: size,
      fallbackAsset: null,
    );
  }
}

/// Profile picture that automatically refreshes when the app comes back to foreground
class AutoRefreshProfilePicture extends StatefulWidget {
  const AutoRefreshProfilePicture({
    super.key,
    this.width = 40,
    this.height = 40,
    this.borderWidth = 0,
    this.borderColor = Colors.transparent,
    this.onTap,
  });

  final double width;
  final double height;
  final double borderWidth;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  State<AutoRefreshProfilePicture> createState() => _AutoRefreshProfilePictureState();
}

class _AutoRefreshProfilePictureState extends State<AutoRefreshProfilePicture>
    with WidgetsBindingObserver {
  final GlobalKey<_ProfilePictureWidgetState> _profilePictureKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh profile picture when app comes back to foreground
      _profilePictureKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: widget.borderWidth > 0
              ? Border.all(
                  color: widget.borderColor,
                  width: widget.borderWidth,
                )
              : null,
        ),
        child: ProfilePictureWidget(
          key: _profilePictureKey,
          size: widget.width,
          fallbackAsset: null,
        ),
      ),
    );
  }
}