import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _borderColor = Color(0xFFE2E6EB);

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.address});

  final SavedAddress? address;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late AddressType _selectedType;
  late TextEditingController _floorController;
  late TextEditingController _buildingController;
  late TextEditingController _landmarkController;
  late TextEditingController _receiverNameController;
  late TextEditingController _receiverPhoneController;

  @override
  void initState() {
    super.initState();
    final address = widget.address;
    _selectedType = address?.type ?? AddressType.home;
    _floorController = TextEditingController(text: address?.floor ?? '');
    _buildingController = TextEditingController(text: address?.building ?? '');
    _landmarkController = TextEditingController(text: address?.landmark ?? '');
    _receiverNameController = TextEditingController(
      text: address?.receiverName ?? '',
    );
    _receiverPhoneController = TextEditingController(
      text: address?.receiverPhone ?? '',
    );
  }

  @override
  void dispose() {
    _floorController.dispose();
    _buildingController.dispose();
    _landmarkController.dispose();
    _receiverNameController.dispose();
    _receiverPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? 'Edit Address' : 'Add Address',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Save address as',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _primaryGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: AddressType.values
                      .map(
                        (type) => ChoiceChip(
                          label: Text(
                            _typeLabel(type),
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: _selectedType == type
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          selected: _selectedType == type,
                          onSelected: (_) {
                            setState(() {
                              _selectedType = type;
                            });
                          },
                          selectedColor: _primaryGreen,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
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
                const SizedBox(height: 24),
                _buildTextField(
                  controller: _floorController,
                  label: 'Floor *',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _buildingController,
                  label: 'House/Flat Number & Building Name*',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _landmarkController,
                  label: 'Landmark*',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _receiverNameController,
                  label: 'Receiver Name',
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _receiverPhoneController,
                  label: 'Receiver Number',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      'Save Address',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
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
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _borderColor),
          borderRadius: BorderRadius.circular(16),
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

    final state = context.read<AppState>();
    final saved = state.addOrUpdateAddress(
      id: widget.address?.id,
      type: _selectedType,
      floor: _floorController.text,
      building: _buildingController.text,
      landmark: _landmarkController.text,
      receiverName: _receiverNameController.text,
      receiverPhone: _receiverPhoneController.text,
    );

    Navigator.of(context).pop(saved);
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
