import 'package:material_ui/material_ui.dart';

import '../../components/address_autocomplete_field.dart';
import '../../components/primary_button.dart';
import '../../components/secondary_button.dart';
import '../../models/address_candidate.dart';
import '../../services/address_service.dart';
import '../../services/location_service.dart';
import '../../theme/spacing.dart';
import '../filters/route_filters_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  AddressCandidate? _origin;
  AddressCandidate? _destination;
  bool _locating = false;
  final _locationService = LocationService();
  final _addressService = AddressService();

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      if (position == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Posizione non disponibile. Controlla i permessi e il GPS.')),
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
        if (error.message.contains('fuori dal territorio')) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.message)),
            );
          }
          return;
        }
      } catch (_) {
        // GPS coordinates remain usable if reverse geocoding is unavailable.
      }
      if (!mounted) return;

      final label = nearestAddress?.label ?? 'Posizione attuale';
      _originController.text = label;
      setState(() => _origin = AddressCandidate(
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
      ));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _findRoute() {
    if (_origin == null || _destination == null) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => RouteFiltersScreen(
        startingPoint: _originController.text,
        destination: _destinationController.text,
        origin: _origin,
        destinationAddress: _destination,
      ),
    ));
  }

  @override
  void initState() {
    super.initState();
    _originController.addListener(_invalidateOrigin);
    _destinationController.addListener(_invalidateDestination);
  }

  void _invalidateOrigin() {
    if (_origin != null && _originController.text != _origin!.label) {
      setState(() => _origin = null);
    }
  }

  void _invalidateDestination() {
    if (_destination != null && _destinationController.text != _destination!.label) {
      setState(() => _destination = null);
    }
  }

  @override
  void dispose() {
    _originController.removeListener(_invalidateOrigin);
    _destinationController.removeListener(_invalidateDestination);
    _originController.dispose();
    _destinationController.dispose();
    _addressService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('TrentoAModo', style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('Your city, your way.'),
                  const SizedBox(height: AppSpacing.xl),
                  AddressAutocompleteField(
                    label: 'Starting point',
                    hint: 'Search a Trento address',
                    icon: Icons.my_location,
                    controller: _originController,
                    addressService: _addressService,
                    onSelected: (address) => setState(() => _origin = address),
                    onUseCurrentLocation: _useCurrentLocation,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AddressAutocompleteField(
                    label: 'Destination',
                    hint: 'Search a Trento address',
                    icon: Icons.location_on_outlined,
                    controller: _destinationController,
                    addressService: _addressService,
                    onSelected: (address) => setState(() => _destination = address),
                  ),
                  if (_locating) const LinearProgressIndicator(),
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    text: 'Find a route',
                    onPressed: _origin != null && _destination != null ? _findRoute : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(text: 'Learn more', onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
