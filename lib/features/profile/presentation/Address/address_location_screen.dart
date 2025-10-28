import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

import 'address_form_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _borderColor = Color(0xFF3C8B44);

class AddressLocationScreen extends StatefulWidget {
  const AddressLocationScreen({super.key});

  @override
  State<AddressLocationScreen> createState() => _AddressLocationScreenState();
}

class _AddressLocationScreenState extends State<AddressLocationScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isFetchingLocation = false;
  String? _locationStatusMessage;
  bool _locationStatusIsError = false;

  // Default location coordinates for testing
  final Map<String, double> _defaultLocation = {
    'latitude': 10.0665,
    'longitude': 15.6565
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Search Your Location',
                  hintStyle: GoogleFonts.poppins(color: _borderColor),
                  prefixIcon: const Icon(Icons.search, color: _primaryGreen),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: _primaryGreen,
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: _primaryGreen,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _LocationButton(
                icon: Icons.my_location_outlined,
                label: 'Use My Current Location',
                onTap: _isFetchingLocation ? null : _useCurrentLocation,
                trailing: _isFetchingLocation
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                        ),
                      )
                    : const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: _primaryGreen,
                      ),
              ),
              const SizedBox(height: 4),
              _LocationButton(
                icon: Icons.add,
                label: 'Add New Address',
                onTap: () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AddressFormScreen(
                      location: _defaultLocation,
                      city: 'delhi',
                      state: 'delhi',
                      zip: '110027',
                      country: 'India',
                    )),
                  );
                  if (!mounted) return;
                  if (result != null) {
                    Navigator.of(context).pop(result);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _useCurrentLocation() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _isFetchingLocation = true;
      _locationStatusMessage = null;
    });

    Position? fetchedPosition;
    bool wasSuccessful = false;
    String statusMessage = 'Unable to fetch location. Please try again.';

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        statusMessage =
            'Location services are disabled. Please enable them and try again.';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.deniedForever ||
            permission == LocationPermission.denied) {
          statusMessage =
              'Location permission is denied. Please enable it from Settings.';
        } else {
          fetchedPosition = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          );
          wasSuccessful = true;
          statusMessage =
              'Detected at ${fetchedPosition.latitude.toStringAsFixed(5)}, ${fetchedPosition.longitude.toStringAsFixed(5)}';
        }
      }
    } catch (error) {
      statusMessage = 'Unable to fetch location. Please try again.';
    }

    if (fetchedPosition != null && mounted) {
      final locationDisplay =
          '${fetchedPosition.latitude.toStringAsFixed(6)}, ${fetchedPosition.longitude.toStringAsFixed(6)}';
      _searchController.text = locationDisplay;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Current location detected.',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      // Navigate to address form with detected location so the form can send latitude/longitude to server.
      final loc = {
        'latitude': fetchedPosition.latitude,
        'longitude': fetchedPosition.longitude,
      };
      final result = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AddressFormScreen(location: loc),
        ),
      );
      if (!mounted) return;
      if (result != null) {
        Navigator.of(context).pop(result);
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isFetchingLocation = false;
      _locationStatusMessage = statusMessage;
      _locationStatusIsError = !wasSuccessful;
    });
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: _primaryGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _primaryGreen,
                ),
              ),
            ),
            trailing ??
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: _primaryGreen,
                ),
          ],
        ),
      ),
    );
  }
}
