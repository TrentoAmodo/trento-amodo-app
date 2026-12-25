import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../components/map_view.dart';
import '../../models/route_configuration.dart';
import '../../models/walking_route.dart';
import '../../services/location_service.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';

class LiveNavigationScreen extends StatefulWidget {
  final WalkingRoute route;
  final RouteConfiguration configuration;
  final String routeTitle;

  const LiveNavigationScreen({
    super.key,
    required this.route,
    required this.configuration,
    required this.routeTitle,
  });

  @override
  State<LiveNavigationScreen> createState() => _LiveNavigationScreenState();
}

class _LiveNavigationScreenState extends State<LiveNavigationScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  StreamSubscription<Position>? _positionSubscription;
  Timer? _locationTimeout;

  LatLng? _currentLocation;

  bool _mapReady = false;
  bool _loadingLocation = true;
  bool _locationUnavailable = false;
  bool _offRoute = false;

  double _progress = 0;

  late final List<double> _cumulativeDistances;
  late final double _geometryLength;

  @override
  void initState() {
    super.initState();
    _prepareRoute();
    _startLocationTracking();
  }

  void _prepareRoute() {
    final points = widget.route.coordinates;

    _cumulativeDistances = [0];

    for (int i = 1; i < points.length; i++) {
      final distance = Geolocator.distanceBetween(
        points[i - 1].latitude,
        points[i - 1].longitude,
        points[i].latitude,
        points[i].longitude,
      );

      _cumulativeDistances.add(_cumulativeDistances.last + distance);
    }

    _geometryLength = _cumulativeDistances.last;
  }

  Future<void> _startLocationTracking() async {
    _locationTimeout?.cancel();
    await _positionSubscription?.cancel();

    if (!mounted) return;

    setState(() {
      _loadingLocation = true;
      _locationUnavailable = false;
    });

    try {
      final position = await _locationService.getCurrentPosition();

      if (!mounted) return;

      if (position == null) {
        _handleLocationError();
        return;
      }

      _updatePosition(position);

      _positionSubscription = _locationService.watchPosition().listen(
        _updatePosition,
        onError: (Object error) {
          _handleLocationError();
        },
        onDone: _handleLocationError,
      );
    } catch (_) {
      _handleLocationError();
    }
  }

  void _handleLocationError() {
    if (!mounted) return;

    _locationTimeout?.cancel();

    setState(() {
      _loadingLocation = false;
      _locationUnavailable = true;
    });
  }

  void _updatePosition(Position position) {
    if (!mounted) return;

    if (!position.latitude.isFinite ||
        !position.longitude.isFinite ||
        !position.accuracy.isFinite ||
        position.accuracy < 0 ||
        position.accuracy > 50) {
      _handleLocationError();
      return;
    }

    final location = LatLng(position.latitude, position.longitude);

    final routeMatch = _matchLocationToRoute(location);

    setState(() {
      _currentLocation = location;
      _loadingLocation = false;
      _locationUnavailable = false;

      _offRoute = routeMatch == null || routeMatch.distanceFromRoute > 50;

      if (!_offRoute && routeMatch != null) {
        _progress = routeMatch.progress;
      }
    });

    _locationTimeout?.cancel();

    // A lack of movement does not necessarily mean GPS is lost,
    // because the stream uses a distance filter.

    _centerOnLocation();
  }

  _RouteMatch? _matchLocationToRoute(LatLng location) {
    final points = widget.route.coordinates;

    if (points.length < 2 || _geometryLength <= 0) {
      return null;
    }

    double nearestDistance = double.infinity;
    double distanceAlongRoute = 0;

    // Local metric approximation for projecting the GPS position
    // onto each segment of the walking route.
    final longitudeScale = math.cos(location.latitude * math.pi / 180);

    const metersPerDegree = 111320.0;

    for (int i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];

      final ax =
          (start.longitude - location.longitude) *
          metersPerDegree *
          longitudeScale;

      final ay = (start.latitude - location.latitude) * metersPerDegree;

      final bx =
          (end.longitude - location.longitude) *
          metersPerDegree *
          longitudeScale;

      final by = (end.latitude - location.latitude) * metersPerDegree;

      final dx = bx - ax;
      final dy = by - ay;

      final squaredLength = dx * dx + dy * dy;

      if (squaredLength == 0) continue;

      final projection = (-(ax * dx + ay * dy) / squaredLength)
          .clamp(0.0, 1.0)
          .toDouble();

      final projectedX = ax + projection * dx;
      final projectedY = ay + projection * dy;

      final distance = math.sqrt(
        projectedX * projectedX + projectedY * projectedY,
      );

      if (distance < nearestDistance) {
        nearestDistance = distance;

        final segmentLength =
            _cumulativeDistances[i + 1] - _cumulativeDistances[i];

        distanceAlongRoute =
            _cumulativeDistances[i] + projection * segmentLength;
      }
    }

    if (!nearestDistance.isFinite) return null;

    return _RouteMatch(
      progress: (distanceAlongRoute / _geometryLength)
          .clamp(0.0, 1.0)
          .toDouble(),
      distanceFromRoute: nearestDistance,
    );
  }

  void _centerOnLocation() {
    if (!_mapReady || _currentLocation == null) return;

    _mapController.move(_currentLocation!, 17);
  }

  double get _remainingDistance => widget.route.lengthMeters * (1 - _progress);

  double get _remainingTime => widget.route.durationSeconds * (1 - _progress);

  String _formatDuration(double seconds) {
    return '${(seconds / 60).ceil()} min';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  List<Polyline> _buildPolylines() {
    if (widget.route.coordinates.length < 2) {
      return [];
    }

    return [
      Polyline(
        points: widget.route.coordinates,
        strokeWidth: 5,
        color: AppColors.primary,
      ),
    ];
  }

  List<Marker> _buildMarkers() {
    return [
      if (widget.route.coordinates.isNotEmpty)
        Marker(
          point: widget.route.coordinates.last,
          width: 36,
          height: 36,
          alignment: Alignment.topCenter,
          child: Icon(Icons.location_on, color: AppColors.error, size: 36),
        ),
      if (_currentLocation != null && !_locationUnavailable)
        Marker(
          point: _currentLocation!,
          width: 26,
          height: 26,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF719EC8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
    ];
  }

  String get _navigationTitle {
    if (_loadingLocation) {
      return 'Finding your location...';
    }

    if (_locationUnavailable) {
      return 'Location unavailable';
    }

    if (_offRoute) {
      return 'You are away from the route';
    }

    return 'Follow the highlighted route';
  }

  String get _navigationSubtitle {
    if (_loadingLocation) {
      return 'Waiting for GPS';
    }

    if (_locationUnavailable) {
      return 'Check your GPS and location permissions';
    }

    if (_offRoute) {
      return 'Return to the highlighted route';
    }

    return 'Towards ${widget.configuration.destination}';
  }

  Widget _buildNavigationBar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            _locationUnavailable || _offRoute
                ? Icons.warning_amber_rounded
                : Icons.navigation_outlined,
            color: AppColors.textPrimary,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _navigationTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _navigationSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: _locationUnavailable
                ? 'Retry location'
                : 'Center on my location',
            onPressed: _loadingLocation
                ? null
                : _locationUnavailable
                ? _startLocationTracking
                : _centerOnLocation,
            icon: Icon(
              _locationUnavailable ? Icons.refresh : Icons.my_location,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishJourney() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'Finish journey?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: Text(
            'This will end your current navigation.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Finish journey',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildJourneyPanel() {
    final hasReliableProgress =
        !_loadingLocation && !_locationUnavailable && !_offRoute;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.routeTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${_formatDuration(widget.route.durationSeconds)}'
                ' · ${_formatDistance(widget.route.lengthMeters)}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              Text(
                'Remaining:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              Text(
                hasReliableProgress
                    ? '${_formatDuration(_remainingTime)}'
                          ' · ${_formatDistance(_remainingDistance)}'
                    : 'Waiting for route position',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 5,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: OutlinedButton(
              onPressed: _finishJourney,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.6)),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Finish journey',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _locationTimeout?.cancel();
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: MapView(
                mapController: _mapController,
                onMapReady: () {
                  _mapReady = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _centerOnLocation();
                    }
                  });
                },
                routePadding: const EdgeInsets.fromLTRB(40, 110, 40, 220),
                polylines: _buildPolylines(),
                markers: _buildMarkers(),
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _buildNavigationBar(),
                ),
              ),
            ),
            Positioned(
              bottom: AppSpacing.xl,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _buildJourneyPanel(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteMatch {
  final double progress;
  final double distanceFromRoute;

  const _RouteMatch({required this.progress, required this.distanceFromRoute});
}
