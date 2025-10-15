import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _borderColor = Color(0xFFBFC4CA);
const Color _chipBackground = Color(0xFFF4F5F7);
const Color _cardOutlineColor = Color(0xFFB5BABE);
const Color _chipTextColor = Color(0xFF6B7280);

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
                        'Save address as',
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
                                  _typeLabel(type),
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
                      const SizedBox(height: 40),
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
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: GoogleFonts.poppins(
          color: Colors.grey[600],
          fontWeight: FontWeight.w400,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.never,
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
