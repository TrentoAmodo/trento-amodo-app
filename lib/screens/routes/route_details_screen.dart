import 'package:material_ui/material_ui.dart';

import '../../models/route_configuration.dart';
import '../../models/walking_route.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';
import '../navigation/live_navigation_screen.dart';

class RouteDetailsScreen extends StatelessWidget {
  final WalkingRoute route;
  final RouteConfiguration configuration;
  final String routeTitle;

  const RouteDetailsScreen({
    super.key,
    required this.route,
    required this.configuration,
    required this.routeTitle,
  });

  String _formatDuration(double seconds) {
    return '${(seconds / 60).ceil()} min';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }

    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  String _preferenceLabel(String preference) {
    switch (preference) {
      case 'Brighter':
        return 'Well-lit';
      case 'Quieter':
        return 'Quiet';
      case 'Shadier':
        return 'Shaded';
      case 'Safer':
        return 'Lower-risk';
      case 'Flatter':
        return 'Flat';
      case 'StepFree':
        return 'Step-free';
      default:
        return preference;
    }
  }

  IconData _preferenceIcon(String preference) {
    switch (preference) {
      case 'Brighter':
        return Icons.lightbulb_outline;
      case 'Quieter':
        return Icons.volume_off;
      case 'Shadier':
        return Icons.park;
      case 'Safer':
        return Icons.shield_outlined;
      case 'Flatter':
        return Icons.terrain;
      case 'StepFree':
        return Icons.accessible;
      default:
        return Icons.directions_walk;
    }
  }

  String _formatPercentage(RoutePreferenceAssessment assessment) {
    if (assessment.dataCoverage <= 0) {
      return 'No data';
    }

    final percentage = (assessment.share * 100).round();
    final prefix = assessment.dataCoverage < 1 ? '≈' : '';

    return '$prefix$percentage%';
  }

  String _warningLabel(String warning) {
    switch (warning) {
      case 'StepsOnRoute':
        return 'This route includes stairs.';
      case 'BarrierOnRoute':
        return 'This route includes barriers.';
      case 'SteepSections':
        return 'This route includes steep sections.';
      case 'IncompleteElevationData':
        return 'Elevation data is incomplete.';
      default:
        return 'Route warning: $warning';
    }
  }

  String _formatStreetName(String name) {
    if (name != name.toUpperCase()) {
      return name;
    }

    const lowercaseWords = {
      'di',
      'del',
      'della',
      'dei',
      'delle',
      'da',
      'dal',
      'dello',
    };

    return name
        .toLowerCase()
        .split(' ')
        .map((word) {
          if (word.isEmpty || lowercaseWords.contains(word)) {
            return word;
          }

          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');
  }

  String _segmentLabel(RouteSegment segment) {
    final name = segment.name == null
        ? null
        : _formatStreetName(segment.name!.trim());

    if (segment.kind == 'Steps') {
      return name != null && name.isNotEmpty
          ? 'Take the stairs at $name'
          : 'Take the stairs';
    }

    if (name != null && name.isNotEmpty) {
      return 'Continue along $name';
    }

    switch (segment.kind) {
      case 'Street':
        return 'Continue along an unnamed street';
      case 'Path':
        return 'Continue along a walking path';
      default:
        return 'Continue walking';
    }
  }

  List<_WalkingDirection> _buildDirections() {
    final directions = <_WalkingDirection>[
      _WalkingDirection(
        label: 'Depart from ${configuration.startingPoint}',
        elapsedSeconds: 0,
      ),
    ];

    double elapsedSeconds = 0;
    String? previousLabel;
    String? previousKind;

    for (final segment in route.segments) {
      final label = _segmentLabel(segment);

      if (label != previousLabel || segment.kind != previousKind) {
        directions.add(
          _WalkingDirection(label: label, elapsedSeconds: elapsedSeconds),
        );
      }

      elapsedSeconds += segment.durationSeconds;
      previousLabel = label;
      previousKind = segment.kind;
    }

    directions.add(
      _WalkingDirection(
        label: 'Arrive at ${configuration.destination}',
        elapsedSeconds: route.durationSeconds,
      ),
    );

    return directions;
  }

  void _showIndicatorExplanation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            'How is this calculated?',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Text(
              'Route indicators describe the estimated '
              'proportion of the route that satisfies '
              'each preference.\n\n'
              'They are calculated using available map '
              'and environmental data.\n\n'
              'An approximate value (≈) means that '
              'some underlying data is incomplete.\n\n'
              'These indicators are estimates and do '
              'not guarantee safety, accessibility or '
              'current conditions.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close', style: TextStyle(color: AppColors.accent)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPreferenceCard(RoutePreferenceAssessment assessment) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _preferenceIcon(assessment.preference),
            color: AppColors.accent,
            size: 22,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _formatPercentage(assessment),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _preferenceLabel(assessment.preference),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceIndicators() {
    final selectedPreferences = route.preferences
        .where(
          (assessment) =>
              configuration.preferences.contains(assessment.preference),
        )
        .toList();

    final assessments = selectedPreferences.isNotEmpty
        ? selectedPreferences
        : route.preferences;

    if (assessments.isEmpty) {
      return Text(
        'No route indicators available.',
        style: TextStyle(color: AppColors.textSecondary),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxColumns = constraints.maxWidth >= 320 ? 3 : 2;
        final columns = assessments.length < maxColumns
            ? assessments.length
            : maxColumns;
        final cardWidth =
            (constraints.maxWidth - (columns - 1) * AppSpacing.sm) / columns;

        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final assessment in assessments)
              SizedBox(
                width: cardWidth,
                child: _buildPreferenceCard(assessment),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRouteSummary(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          routeTitle,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(
              Icons.directions_walk,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${_formatDuration(route.durationSeconds)}'
              ' · ${_formatDistance(route.lengthMeters)}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildPreferenceIndicators(),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Route indicators are estimates based on '
          'available map data, not guarantees.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        TextButton(
          onPressed: () => _showIndicatorExplanation(context),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),
          child: Text(
            'How is this calculated?',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 12,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWarnings() {
    if (route.warnings.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.accent),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Route warnings',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final warning in route.warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                _warningLabel(warning),
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDirectionRow(
    _WalkingDirection direction, {
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 5),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Text(
                direction.label,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            _formatDuration(direction.elapsedSeconds),
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildWalkingDirections() {
    final directions = _buildDirections();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Walking directions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Route overview · Estimated elapsed time',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: AppSpacing.md),
        if (route.segments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              'Detailed walking directions are not '
              'available for this route.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ),
        for (int i = 0; i < directions.length; i++)
          _buildDirectionRow(directions[i], isLast: i == directions.length - 1),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
        ),
        Expanded(
          child: Text(
            'Route details',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildNavigationButton(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LiveNavigationScreen(
                    route: route,
                    configuration: configuration,
                    routeTitle: routeTitle,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
              disabledForegroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Start navigation',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildRouteSummary(context),
                        const SizedBox(height: AppSpacing.md),
                        _buildWarnings(),
                        Divider(color: AppColors.border),
                        const SizedBox(height: AppSpacing.lg),
                        _buildWalkingDirections(),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _buildNavigationButton(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WalkingDirection {
  final String label;
  final double elapsedSeconds;

  const _WalkingDirection({required this.label, required this.elapsedSeconds});
}
