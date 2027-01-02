import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../components/map_view.dart';
import '../../models/route_configuration.dart';
import '../../models/walking_route.dart';
import '../../services/route_service.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import 'route_details_screen.dart';

class RouteComparisonScreen extends StatefulWidget {
  final RouteConfiguration configuration;

  const RouteComparisonScreen({super.key, required this.configuration});

  @override
  State<RouteComparisonScreen> createState() => _RouteComparisonScreenState();
}

class _RouteComparisonScreenState extends State<RouteComparisonScreen> {
  final RouteService _routeService = RouteService();

  late Future<List<WalkingRoute>> _routesFuture;

  int? _selectedRouteIndex;

  @override
  void initState() {
    super.initState();
    _routesFuture = _routeService.getRoutes(widget.configuration);
  }

  void _retry() {
    setState(() {
      _selectedRouteIndex = null;
      _routesFuture = _routeService.getRoutes(widget.configuration);
    });
  }

  int _getSelectedIndex(List<WalkingRoute> routes) {
    if (_selectedRouteIndex != null && _selectedRouteIndex! < routes.length) {
      return _selectedRouteIndex!;
    }

    final suggestedIndex = routes.indexWhere((route) => route.suggested);

    return suggestedIndex >= 0 ? suggestedIndex : 0;
  }

  Color _routeColor(WalkingRoute route) {
    if (route.suggested) {
      return AppColors.primary;
    }

    if (route.kind == 'Fastest') {
      return const Color(0xFF719EC8);
    }

    return const Color(0xFFAE86CB);
  }

  String _routeTitle(WalkingRoute route) {
    if (route.suggested) {
      return 'Suggested route';
    }

    switch (route.kind) {
      case 'Fastest':
        return 'Fastest route';
      case 'MoreComfortable':
        return 'More comfortable';
      case 'SinglePreference':
        return _preferenceTitle(route.focus);
      default:
        return route.focus ?? route.kind;
    }
  }

  String _preferenceTitle(String? preference) {
    switch (preference) {
      case 'Brighter':
        return 'Brighter route';
      case 'Quieter':
        return 'Quieter route';
      case 'Shadier':
        return 'Shadier route';
      case 'Safer':
        return 'Lower-risk route';
      case 'Flatter':
        return 'Flatter route';
      case 'StepFree':
        return 'Step-free preference';
      default:
        return 'Alternative route';
    }
  }

  String _preferenceLabel(String preference) {
    switch (preference) {
      case 'Brighter':
        return 'well-lit';
      case 'Quieter':
        return 'quiet';
      case 'Shadier':
        return 'shaded';
      case 'Safer':
        return 'lower-risk';
      case 'Flatter':
        return 'flat';
      case 'StepFree':
        return 'step-free';
      default:
        return preference;
    }
  }

  String _formatPreference(RoutePreferenceAssessment assessment) {
    final label = _preferenceLabel(assessment.preference);
    if (assessment.dataCoverage <= 0) {
      return '$label: no data';
    }
    final percentage = (assessment.share * 100).round();
    final prefix = assessment.dataCoverage < 1 ? '≈' : '';
    return '$prefix$percentage% $label';
  }

  String _preferenceSummary(WalkingRoute route) {
    return route.preferences
        .where(
          (assessment) =>
              widget.configuration.preferences.contains(assessment.preference),
        )
        .map(_formatPreference)
        .join(' · ');
  }

  String _formatDuration(double seconds) {
    final minutes = (seconds / 60).ceil();
    return '$minutes min';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _formatComparison(WalkingRoute route) {
    if (route.kind == 'Fastest') {
      return 'Fastest route';
    }

    if (route.extraSeconds <= 0) {
      return 'Same time as fastest';
    }

    if (route.extraSeconds < 60) {
      return '+${route.extraSeconds.round()} sec vs fastest';
    }

    return '+${(route.extraSeconds / 60).round()} min vs fastest';
  }

  List<Polyline> _buildPolylines(List<WalkingRoute> routes, int selectedIndex) {
    return [
      for (int i = 0; i < routes.length; i++)
        if (i != selectedIndex)
          Polyline(
            points: routes[i].coordinates,
            strokeWidth: 4,
            color: _routeColor(routes[i]),
          ),
      Polyline(
        points: routes[selectedIndex].coordinates,
        strokeWidth: 6,
        color: _routeColor(routes[selectedIndex]),
      ),
    ];
  }

  List<Marker> _buildMarkers(WalkingRoute route) {
    if (route.coordinates.isEmpty) return [];

    return [
      Marker(
        point: route.coordinates.first,
        width: 24,
        height: 24,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF719EC8),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ),
      Marker(
        point: route.coordinates.last,
        width: 36,
        height: 36,
        alignment: Alignment.topCenter,
        child: Icon(Icons.location_on, color: AppColors.error, size: 36),
      ),
    ];
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          Expanded(
            child: Text(
              '${widget.configuration.startingPoint} → '
              '${widget.configuration.destination}',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildRouteCard(WalkingRoute route, int index, bool isSelected) {
    final routeColor = _routeColor(route);
    final preferenceSummary = _preferenceSummary(route);

    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRouteIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? routeColor : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: routeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _routeTitle(route),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${_formatDuration(route.durationSeconds)}'
                    ' · ${_formatDistance(route.lengthMeters)}',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Text(
                    _formatComparison(route),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  if (preferenceSummary.isNotEmpty)
                    Text(
                      preferenceSummary,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonPanel(List<WalkingRoute> routes, int selectedIndex) {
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
                  'Compare walking routes',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Edit filters',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 12,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: routes.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                return _buildRouteCard(
                  routes[index],
                  index,
                  index == selectedIndex,
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final selectedRoute = routes[selectedIndex];

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RouteDetailsScreen(
                      route: selectedRoute,
                      configuration: widget.configuration,
                      routeTitle: _routeTitle(selectedRoute),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                disabledBackgroundColor: AppColors.primary,
                disabledForegroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'View selected route details →',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteLayout(List<WalkingRoute> routes) {
    final selectedIndex = _getSelectedIndex(routes);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 768;
        final routePadding = isWide
            ? const EdgeInsets.fromLTRB(440, 100, 50, 50)
            : EdgeInsets.fromLTRB(
                32,
                90,
                32,
                constraints.maxHeight * 0.55 + 40,
              );

        return Stack(
          children: [
            Positioned.fill(
              child: MapView(
                routePadding: routePadding,
                polylines: _buildPolylines(routes, selectedIndex),
                markers: _buildMarkers(routes[selectedIndex]),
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
                  child: _buildTopBar(),
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.md,
              right: isWide ? null : AppSpacing.md,
              bottom: AppSpacing.lg,
              width: isWide ? 400 : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.55,
                ),
                child: _buildComparisonPanel(routes, selectedIndex),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _routeService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder<List<WalkingRoute>>(
          future: _routesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: AppSpacing.md),
                    Text('Calculating your routes...'),
                  ],
                ),
              );
            }

            if (snapshot.hasError) {
              final error = snapshot.error;

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 40,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        error is RouteApiException
                            ? error.message
                            : 'Unable to load routes.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton(
                        onPressed: _retry,
                        child: const Text('Try again'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go back'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final routes = snapshot.data ?? [];

            if (routes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No walking routes found.'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go back'),
                    ),
                  ],
                ),
              );
            }

            return _buildRouteLayout(routes);
          },
        ),
      ),
    );
  }
}
