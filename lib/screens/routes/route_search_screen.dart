import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../components/address_autocomplete_field.dart';
import '../../components/map_view.dart';
import '../../components/app_snack_bar.dart';
import '../../components/primary_button.dart';
import '../../models/address_candidate.dart';
import '../../services/address_service.dart';
import '../../services/location_service.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../navigation/location_permission_screen.dart';
import '../filters/route_filters_screen.dart';

class RouteSearchScreen extends StatefulWidget {
  final bool showTiles;
  final LocationService? locationService;
  final AddressService? addressService;

  const RouteSearchScreen({
    super.key,
    this.showTiles = true,
    this.locationService,
    this.addressService,
  });

  @override
  State<RouteSearchScreen> createState() => _RouteSearchScreenState();
}

class _RouteSearchScreenState extends State<RouteSearchScreen> {
  final destinationController = TextEditingController();
  final startingPointController = TextEditingController();
  AddressCandidate? _origin;
  AddressCandidate? _destination;
  bool _locating = false;
  bool _permissionGranted = false;
  late final AddressService _addressService = widget.addressService ?? AddressService();
  late final LocationService _locationService = widget.locationService ?? LocationService();

  bool get isInputValid =>
      _destination != null && _origin != null;

  @override
  void initState() {
    super.initState();
    destinationController.addListener(_invalidateDestination);
    startingPointController.addListener(_invalidateOrigin);
  }

  void _invalidateDestination() {
    if (_destination != null && destinationController.text != _destination!.label) {
      setState(() => _destination = null);
    } else {
      setState(() {});
    }
  }

  void _invalidateOrigin() {
    if (_origin != null && startingPointController.text != _origin!.label) {
      setState(() => _origin = null);
    } else {
      setState(() {});
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_locating) return;

    // Explain why the location is needed before the system prompt appears.
    // Shown only while the permission has not been requested yet, and never
    // again once the user has granted it.
    final permission = await _locationService.checkPermission();
    if (!_permissionGranted && permission == LocationPermission.denied) {
      if (!mounted) return;
      final granted = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              LocationPermissionScreen(locationService: _locationService),
        ),
      );
      if (!mounted) return;
      if (granted == true) {
        _permissionGranted = true;
      } else {
        _showMessage('Location access is off. You can still type a starting address.');
        return;
      }
    }

    setState(() => _locating = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      if (position == null) {
        _showMessage(
          'Location unavailable. Check your permissions and GPS.',
          type: AppMessageType.error,
        );
        return;
      }

      AddressCandidate? nearestAddress;
      try {
        nearestAddress = await _addressService.reverse(
          position.latitude,
          position.longitude,
        );
      } on AddressApiException catch (error) {
        if (error.isOutsideServiceArea) {
          _showMessage(error.message, type: AppMessageType.error);
          return;
        }
      } catch (_) {
        // GPS coordinates remain usable if reverse geocoding is unavailable.
      }
      if (!mounted) return;

      final label = nearestAddress?.label ?? 'Current location';
      final candidate = AddressCandidate(
        label: label,
        officialLabel: nearestAddress?.officialLabel,
        latitude: position.latitude,
        longitude: position.longitude,
        matchType: 'CurrentLocation',
        streetCode: nearestAddress?.streetCode,
        street: nearestAddress?.street,
        houseNumber: nearestAddress?.houseNumber,
        postalCode: nearestAddress?.postalCode,
        hamlet: nearestAddress?.hamlet,
        distanceMeters: nearestAddress?.distanceMeters,
      );
      startingPointController.text = label;
      setState(() => _origin = candidate);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _showMessage(
    String message, {
    AppMessageType type = AppMessageType.info,
  }) {
    showAppMessage(context, message, type: type);
  }

  void openRoutePreferences() {
    if (!isInputValid) {
      _showMessage(
        'Select a valid address from the suggestions for both fields.',
        type: AppMessageType.error,
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RouteFiltersScreen(
          destination: destinationController.text.trim(),
          startingPoint: startingPointController.text.trim(),
          origin: _origin,
          destinationAddress: _destination,
        ),
      ),
    );
  }

  @override
  void dispose() {
    destinationController.removeListener(_invalidateDestination);
    startingPointController.removeListener(_invalidateOrigin);
    destinationController.dispose();
    startingPointController.dispose();
    if (widget.addressService == null) _addressService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 768;
          return Stack(
            fit: StackFit.expand,
            children: [
              MapView(showTiles: widget.showTiles),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        tooltip: 'Settings',
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: isDesktop ? Alignment.topLeft : Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.md, AppSpacing.md, 32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Where do you want to go?',
                                  style: Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: AppSpacing.sm),
                              const Text(
                                'Plan a walk that fits your preferences',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AddressAutocompleteField(
                                label: 'Destination',
                                hint: 'e.g. Piazza Duomo',
                                icon: Icons.location_on_outlined,
                                controller: destinationController,
                                addressService: _addressService,
                                onSelected: (address) => setState(() => _destination = address),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AddressAutocompleteField(
                                label: 'Starting point',
                                hint: 'e.g. Via Belenzani 12',
                                icon: Icons.my_location,
                                controller: startingPointController,
                                addressService: _addressService,
                                onSelected: (address) => setState(() => _origin = address),
                                onUseCurrentLocation: _useCurrentLocation,
                              ),
                              if (_locating)
                                const Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: LinearProgressIndicator(minHeight: 2),
                                ),
                              const SizedBox(height: AppSpacing.lg),
                              SizedBox(
                                width: double.infinity,
                                child: PrimaryButton(
                                  text: 'Choose route preferences',
                                  icon: Icons.arrow_forward,
                                  onPressed: isInputValid ? openRoutePreferences : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
