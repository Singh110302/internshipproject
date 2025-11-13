import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceSearchService extends ChangeNotifier {
  bool _isListening = false;
  bool _isAvailable = true; // For demo purposes, assume it's available
  String _lastWords = '';
  String? _error;
  
  // Getters
  bool get isListening => _isListening;
  bool get isAvailable => _isAvailable;
  String get lastWords => _lastWords;
  String? get error => _error;

  VoiceSearchService() {
    _initSpeech();
  }

  /// Initialize speech recognition
  Future<void> _initSpeech() async {
    try {
      // Check if microphone permission is available at initialization
      final permissionStatus = await Permission.microphone.status;
      debugPrint('Voice Search Init: Permission status: $permissionStatus');
      
      // For demo purposes, assume speech recognition is available if permissions are not permanently denied
      _isAvailable = !permissionStatus.isPermanentlyDenied;
      
      if (!_isAvailable) {
        _error = 'Microphone permission is permanently denied. Please enable in device settings.';
      }
      
      debugPrint('Voice Search Init: Available: $_isAvailable');
      notifyListeners();
    } catch (e) {
      debugPrint('Voice Search Init Error: $e');
      _error = 'Failed to initialize voice search: ${e.toString()}';
      _isAvailable = false;
      notifyListeners();
    }
  }

  /// Start voice search (demo implementation)
  Future<void> startVoiceSearch({
    required Function(String) onResult,
    String locale = 'en_US',
  }) async {
    if (!_isAvailable) {
      _error = 'Speech recognition not available';
      notifyListeners();
      return;
    }

    // Check microphone permission
    try {
      final permissionStatus = await Permission.microphone.status;
      debugPrint('Voice Search: Current permission status: $permissionStatus');
      
      if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
        debugPrint('Voice Search: Requesting microphone permission...');
        final result = await Permission.microphone.request();
        debugPrint('Voice Search: Permission request result: $result');
        
        if (!result.isGranted) {
          _error = 'Microphone permission is required for voice search';
          debugPrint('Voice Search: Permission denied by user');
          notifyListeners();
          return;
        }
      }
      
      if (permissionStatus.isPermanentlyDenied) {
        _error = 'Microphone permission permanently denied. Please enable in device settings.';
        debugPrint('Voice Search: Permission permanently denied');
        notifyListeners();
        return;
      }
      
      debugPrint('Voice Search: Permission granted, proceeding with voice search');
    } catch (e) {
      _error = 'Failed to check microphone permission: ${e.toString()}';
      debugPrint('Voice Search: Permission check error: $e');
      notifyListeners();
      return;
    }

    try {
      _error = null;
      _isListening = true;
      notifyListeners();

      // Simulate voice input for demo purposes  
      debugPrint('Voice Search: Starting demo voice recognition...');
      debugPrint('Voice Search: Listening... (Demo mode - will complete in 3 seconds)');
      
      // Simulate listening for 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      
      // Check if still mounted/listening (user might have canceled)
      if (!_isListening) {
        debugPrint('Voice Search: Canceled by user');
        return;
      }
      
      // Demo recognized words (notebook related)
      final demoWords = [
        'notebook',
        'classmate notebook', 
        'A4 notebook',
        'spiral notebook',
        'exercise book',
        'ruled notebook',
        'blank notebook',
        'hardcover notebook'
      ];
      
      _lastWords = demoWords[DateTime.now().millisecond % demoWords.length];
      debugPrint('Voice Search: Demo recognized words: "$_lastWords"');
      
      // Call the callback with the recognized text
      onResult(_lastWords);
      _isListening = false;
      notifyListeners();
      
    } catch (e) {
      debugPrint('Voice Search: Error during demo: $e');
      _error = 'Demo voice search failed: ${e.toString()}';
      _isListening = false;
      notifyListeners();
    }
  }

  /// Stop voice search
  Future<void> stopVoiceSearch() async {
    if (_isListening) {
      _isListening = false;
      notifyListeners();
    }
  }

  /// Check if device has speech recognition capability
  Future<bool> checkAvailability() async {
    try {
      _isAvailable = true; // For demo purposes
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error checking speech availability: ${e.toString()}';
      _isAvailable = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear any errors
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    // Clean up resources
    super.dispose();
  }
}