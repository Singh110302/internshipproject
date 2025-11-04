import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../features/address/data/providers/address_service.dart';
import '../../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _borderColor = Color(0xFFBFC4CA);
const Color _chipBackground = Color(0xFFF4F5F7);
const Color _cardOutlineColor = Color(0xFFB5BABE);
const Color _chipTextColor = Color(0xFF6B7280);

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({
    super.key,
    this.address,
    this.location,
    this.city,
    this.state,
    this.zip,
    this.country,
  });

  final SavedAddress? address;
  final Map<String, double>? location; // {'latitude': ..., 'longitude': ...}
  final String? city;
  final String? state;
  final String? zip;
  final String? country;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late AddressType _selectedType;
  late TextEditingController _labelController;
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _zipController;
  late TextEditingController _countryController;
  Map<String, double>? _currentLocation;
  bool _isFetchingLocation = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _currentLocation = widget.location;
    _selectedType = address?.type ?? AddressType.home;
    _labelController = TextEditingController(
      text: address != null ? _typeLabel(address.type) : _typeLabel(_selectedType),
    );
    _streetController = TextEditingController(
      text: address?.building ?? '', // Use building as street for existing addresses
    );
    _cityController = TextEditingController(text: widget.city ?? '');
    _stateController = TextEditingController(text: widget.state ?? '');
    _zipController = TextEditingController(text: widget.zip ?? '');
    _countryController = TextEditingController(text: widget.country ?? 'India');
  }

  @override
  void dispose() {
    _labelController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 20, 10, 26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _chipTextColor, width: 1.1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Address Label',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: _primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: AddressType.values
                            .map(
                              (type) => ChoiceChip(
                                label: Text(
                                  _typeLabel(type).toLowerCase(),
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w500,
                                    color: _selectedType == type
                                        ? _chipTextColor
                                        : _chipTextColor,
                                  ),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                selected: _selectedType == type,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedType = type;
                                    _labelController.text = _typeLabel(type).toLowerCase();
                                  });
                                },
                                selectedColor: Colors.white,
                                backgroundColor: _chipBackground,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: _selectedType == type
                                        ? _primaryGreen
                                        : _borderColor,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _labelController,
                        label: 'Label (home, office, etc.)',
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _streetController,
                        label: 'Street Address *',
                        validator: _requiredValidator,
                        hintText: 'e.g., rani jhansi road delhi',
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _cityController,
                        label: 'City *',
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _stateController,
                        label: 'State *',
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _zipController,
                        label: 'Zip Code *',
                        validator: _requiredValidator,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _countryController,
                        label: 'Country',
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location (GPS Coordinates)',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: _chipBackground,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          color: _primaryGreen,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _currentLocation != null
                                                ? 'Lat: ${_currentLocation!['latitude']?.toStringAsFixed(4)}, Lng: ${_currentLocation!['longitude']?.toStringAsFixed(4)}'
                                                : 'No location set',
                                            style: GoogleFonts.poppins(
                                              fontSize: 13,
                                              color: _chipTextColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: _isFetchingLocation ? null : _getCurrentLocation,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: _isFetchingLocation
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : const Text('Get Location'),
                                ),
                              ],
                            ),
                            if (_locationError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _locationError!,
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 110),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: const StadiumBorder(),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Save Address'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    String? hintText,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText ?? label,
        hintStyle: GoogleFonts.poppins(
          color: Colors.grey[600],
          fontWeight: FontWeight.w400,
        ),
        labelStyle: GoogleFonts.poppins(
          color: Colors.grey[700],
          fontWeight: FontWeight.w500,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _chipTextColor),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _primaryGreen, width: 1.2),
          borderRadius: BorderRadius.circular(16),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.redAccent),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    return null;
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final addressService = context.read<AddressService>();

    // Prepare payload exactly matching your API structure
    final label = _labelController.text.trim().toLowerCase();
    final street = _streetController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final country = _countryController.text.trim();
    final zip = _zipController.text.trim();

    // Format location as { lat: number, lng: number }
    Map<String, double>? location;
    if (_currentLocation != null) {
      location = {
        'lat': _currentLocation!['latitude']!,
        'lng': _currentLocation!['longitude']!,
      };
    } else {
      // Default location if none provided
      location = {
        'lat': 28.4744,  // Default latitude for Greater Noida
        'lng': 77.5040,  // Default longitude for Greater Noida
      };
    }

    // Use AddressService to add address
    () async {
      try {
        await addressService.addAddress(
          label: label,
          street: street,
          city: city,
          state: state,
          country: country,
          zip: zip,
          location: location,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Address saved successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save address: ${e.toString()}',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isFetchingLocation = true;
      _locationError = null;
    });

    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationError = 'Location services are disabled. Please enable them.';
          _isFetchingLocation = false;
        });
        return;
      }

      // Check location permission
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationError = 'Location permission denied';
            _isFetchingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'Location permissions permanently denied. Please enable in settings.';
          _isFetchingLocation = false;
        });
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentLocation = {
          'latitude': position.latitude,  // Keep latitude for internal use
          'longitude': position.longitude, // Keep longitude for internal use
        };
        _locationError = null;
      });
    } catch (e) {
      setState(() {
        _locationError = 'Error getting location: $e';
      });
    } finally {
      setState(() {
        _isFetchingLocation = false;
      });
    }
  }

  String _typeLabel(AddressType type) {
    switch (type) {
      case AddressType.home:
        return 'Home';
      case AddressType.work:
        return 'Work';
      case AddressType.others:
        return 'Others';
    }
  }
}
