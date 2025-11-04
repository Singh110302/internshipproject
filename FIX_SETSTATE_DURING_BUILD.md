# Fix for setState() During Build Exception

## Problem
```
setState() or markNeedsBuild() called during build.
The AddressService sending notification was: Instance of 'AddressService'
```

## Root Cause
The `AddressListScreen` was calling `loadAddresses()` in its `initState()` method, which triggers `notifyListeners()` in the `AddressService`. This happens during the widget build process, causing Flutter to throw an exception because state changes cannot occur during the build phase.

### Problematic Code:
```dart
@override
void initState() {
  super.initState();
  _fetchAddresses(); // This calls loadAddresses() immediately
}

Future<void> _fetchAddresses() async {
  final addressService = Provider.of<AddressService>(context, listen: false);
  await addressService.loadAddresses(); // This triggers notifyListeners() during build
}
```

## Solution
Use `WidgetsBinding.instance.addPostFrameCallback()` to defer the address loading until after the build phase is complete.

### Fixed Code:
```dart
@override
void initState() {
  super.initState();
  // Defer the address loading until after the build is complete
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _fetchAddresses();
  });
}

Future<void> _fetchAddresses() async {
  final addressService = Provider.of<AddressService>(context, listen: false);
  await addressService.loadAddresses();
}
```

## How It Works

1. **Build Phase**: The widget builds without triggering any state changes
2. **Post-Frame Callback**: After the build is complete, the callback executes
3. **Address Loading**: `loadAddresses()` is called safely after the build phase
4. **State Update**: `notifyListeners()` triggers a rebuild, which is now safe

## Why This Happens

Flutter follows a strict rule: **No state changes during the build phase**. This ensures:
- Predictable widget building
- Prevents infinite build loops
- Maintains UI consistency

When `initState()` directly calls methods that trigger `notifyListeners()`, it violates this rule because `initState()` is called during the widget mounting process, which is part of the build phase.

## Files Modified

- `lib/features/profile/presentation/Address/address_list_screen.dart`

## Result

✅ **Exception fixed**: No more setState() during build errors
✅ **Address loading works**: Addresses are loaded after the widget is built
✅ **UI updates correctly**: The screen shows loading state then displays addresses
✅ **No performance impact**: The delay is imperceptible to users

The address selection functionality now works smoothly without any build-time exceptions!