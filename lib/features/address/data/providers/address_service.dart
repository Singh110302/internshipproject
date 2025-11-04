import 'package:flutter/foundation.dart';
import '../address_repository.dart';
import '../models/address_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressService extends ChangeNotifier {
  final AddressRepository repository;
  bool _isLoading = false;
  String? _error;
  List<Address> _addresses = [];

  AddressService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Address> get addresses => List.unmodifiable(_addresses);
  Address? get defaultAddress => _addresses.cast<Address?>().firstWhere(
        (address) => address?.isDefault == true,
        orElse: () => null,
      );

  /// Add a new address
  Future<Address> addAddress({
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
    Map<String, double>? location,
  }) async {
    _validateAddress(
      label: label,
      street: street,
      city: city,
      state: state,
      country: country,
      zip: zip,
    );

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final address = await repository.addAddress(
        label: label.trim(),
        street: street.trim(),
        city: city.trim(),
        state: state.trim(),
        country: country.trim(),
        zip: zip.trim(),
        location: location,
      );

      // Update local list
      _addresses = [..._addresses, address];
      return address;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all addresses
  Future<void> loadAddresses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _addresses = await repository.listAddresses();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _addresses = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update an existing address
  Future<Address> updateAddress({
    required String id,
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
    Map<String, double>? location,
    bool? isDefault,
  }) async {
    _validateAddress(
      label: label,
      street: street,
      city: city,
      state: state,
      country: country,
      zip: zip,
    );

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedAddress = await repository.updateAddress(
        id: id,
        label: label.trim(),
        street: street.trim(),
        city: city.trim(),
        state: state.trim(),
        country: country.trim(),
        zip: zip.trim(),
        location: location,
        isDefault: isDefault,
      );

      // Update local list
      _addresses = _addresses.map((address) {
        return address.id == id ? updatedAddress : address;
      }).toList();

      return updatedAddress;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete an address
  Future<void> deleteAddress(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await repository.deleteAddress(id: id);
      // Remove from local list if delete was successful
      _addresses = _addresses.where((address) => address.id != id).toList();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set an address as default
  Future<void> setDefaultAddress(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Find the address to set as default
      final addressToUpdate = _addresses.firstWhere((address) => address.id == id);
      
      // Convert Location object to Map format expected by repository
      Map<String, double>? locationMap;
      if (addressToUpdate.location != null) {
        locationMap = {
          'latitude': addressToUpdate.location!.latitude,
          'longitude': addressToUpdate.location!.longitude,
        };
      }
      
      // Update the address to be default
      await repository.updateAddress(
        id: id,
        label: addressToUpdate.label,
        street: addressToUpdate.street,
        city: addressToUpdate.city,
        state: addressToUpdate.state,
        country: addressToUpdate.country,
        zip: addressToUpdate.zip,
        location: locationMap,
        isDefault: true,
      );

      // Update local list - set all to non-default first, then set the selected one as default
      _addresses = _addresses.map((address) {
        if (address.id == id) {
          return address.copyWith(isDefault: true);
        } else {
          return address.copyWith(isDefault: false);
        }
      }).toList();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset the service state
  void reset() {
    _isLoading = false;
    _error = null;
    _addresses = [];
    notifyListeners();
  }

  // Validate address input
  void _validateAddress({
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
  }) {
    if (label.trim().isEmpty) {
      throw ArgumentError('Label cannot be empty');
    }
    if (street.trim().isEmpty) {
      throw ArgumentError('Street cannot be empty');
    }
    if (city.trim().isEmpty) {
      throw ArgumentError('City cannot be empty');
    }
    if (state.trim().isEmpty) {
      throw ArgumentError('State cannot be empty');
    }
    if (country.trim().isEmpty) {
      throw ArgumentError('Country cannot be empty');
    }
    if (zip.trim().isEmpty) {
      throw ArgumentError('ZIP code cannot be empty');
    }
    // Could add more validation like ZIP code format, etc.
  }
}