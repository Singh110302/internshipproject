import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple Flutter app to force cleanup of invalid profile picture data
void main() {
  runApp(CleanupApp());
}

class CleanupApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CleanupScreen(),
    );
  }
}

class CleanupScreen extends StatefulWidget {
  @override
  _CleanupScreenState createState() => _CleanupScreenState();
}

class _CleanupScreenState extends State<CleanupScreen> {
  String _status = 'Ready to cleanup';
  
  @override
  void initState() {
    super.initState();
    _performCleanup();
  }
  
  Future<void> _performCleanup() async {
    try {
      setState(() {
        _status = 'Starting cleanup...';
      });
      
      final prefs = await SharedPreferences.getInstance();
      
      // Check what's currently stored
      final currentValue = prefs.getString('selected_profile_asset');
      
      setState(() {
        _status = 'Current value: ${currentValue ?? "null"}';
      });
      
      await Future.delayed(Duration(seconds: 1));
      
      if (currentValue != null) {
        if (currentValue.startsWith('data:image/') || currentValue.contains('base64')) {
          await prefs.remove('selected_profile_asset');
          setState(() {
            _status = 'Successfully removed base64 data!';
          });
        } else {
          setState(() {
            _status = 'Data appears valid (not base64)';
          });
        }
      } else {
        setState(() {
          _status = 'No profile picture data stored';
        });
      }
      
      // Verify cleanup
      await Future.delayed(Duration(seconds: 1));
      final afterCleanup = prefs.getString('selected_profile_asset');
      setState(() {
        _status = 'Final check: ${afterCleanup ?? "null"} - Cleanup complete!';
      });
      
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile Picture Cleanup')),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cleaning_services, size: 64),
              SizedBox(height: 20),
              Text(
                'Profile Picture Data Cleanup',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _performCleanup,
                child: Text('Run Cleanup Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}