import 'dart:convert';
import 'dart:typed_data';

void main() {
  // Test base64 detection and decoding
  const base64Image = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==";
  
  print('Testing base64 detection:');
  print('Is base64 image: ${_isBase64Image(base64Image)}');
  
  print('\nTesting base64 decoding:');
  final imageData = _decodeBase64Image(base64Image);
  print('Decoded successfully: ${imageData != null}');
  if (imageData != null) {
    print('Image data length: ${imageData.length} bytes');
  }
  
  print('\nTesting asset path validation:');
  print('Valid asset: ${_isValidAssetPath("assets/profile.png")}');
  print('Invalid base64: ${_isValidAssetPath(base64Image)}');
}

bool _isBase64Image(String path) {
  return path.startsWith('data:image/');
}

bool _isValidAssetPath(String path) {
  if (_isBase64Image(path)) {
    return true; // Base64 is valid, but needs different handling
  }
  
  if (!path.startsWith('assets/')) {
    return false;
  }
  
  final validExtensions = ['.png', '.jpg', '.jpeg', '.gif', '.bmp', '.webp'];
  return validExtensions.any((ext) => path.toLowerCase().endsWith(ext));
}

Uint8List? _decodeBase64Image(String base64String) {
  try {
    if (base64String.contains(',')) {
      base64String = base64String.split(',')[1];
    }
    return base64Decode(base64String);
  } catch (e) {
    print('Error decoding base64 image: $e');
    return null;
  }
}