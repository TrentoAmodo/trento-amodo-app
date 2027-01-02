import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';

import '../theme/colors.dart';

class MapView extends StatefulWidget {
  final bool showTiles;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final EdgeInsets routePadding;
  final MapController? mapController;
  final VoidCallback? onMapReady;

  const MapView({
    super.key,
    this.showTiles = true,
    this.markers = const [],
    this.polylines = const [],
    this.routePadding = const EdgeInsets.all(50),
    this.mapController,
    this.onMapReady,
  });

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const String mapTilerApiKey = String.fromEnvironment(
    'MAPTILER_API_KEY',
  );

  static const String darkMapId = '01a237cf-5f0e-76d9-9fb0-31e87a5b4adc';

  // Light basemap used when the light theme is active. Override with
  // --dart-define=MAPTILER_LIGHT_MAP_ID=<map id> to use a custom style.
  static const String lightMapId = String.fromEnvironment(
    'MAPTILER_LIGHT_MAP_ID',
    defaultValue: 'streets-v2-light',
  );

  Future<vt.Style>? mapStyle;
  bool? _styleIsDark;

  bool get _usesVectorTiles => widget.showTiles && mapTilerApiKey.isNotEmpty;

  void _loadStyle(bool dark) {
    mapStyle?.then((style) => style.dispose()).ignore();
    _styleIsDark = dark;
    mapStyle = vt.StyleReader(
      uri:
          'https://api.maptiler.com/maps/${dark ? darkMapId : lightMapId}/style.json?key={key}',
      apiKey: mapTilerApiKey,
    ).read();
  }

  @override
  void initState() {
    super.initState();

    if (_usesVectorTiles) _loadStyle(AppColors.isDark);
  }

  @override
  void dispose() {
    mapStyle?.then((style) => style.dispose()).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The basemap follows the app theme.
    if (_usesVectorTiles && _styleIsDark != AppColors.isDark) {
      _loadStyle(AppColors.isDark);
    }

    if (mapStyle == null) {
      return buildMap();
    }

    return FutureBuilder<vt.Style>(
      future: mapStyle,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Unable to load the map.'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return buildMap(style: snapshot.data);
      },
    );
  }

  Widget buildMap({vt.Style? style}) {
    final routePoints = widget.polylines
        .expand((polyline) => polyline.points)
        .toList();

    return FlutterMap(
      mapController: widget.mapController,
      options: MapOptions(
        onMapReady: widget.onMapReady,
        initialCenter: const LatLng(46.0748, 11.1217),
        initialZoom: 14,
        maxZoom: 21,
        initialCameraFit: routePoints.length >= 2
            ? CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(routePoints),
                padding: widget.routePadding,
                maxZoom: 18,
              )
            : null,
      ),
      children: [
        if (widget.showTiles)
          if (style != null)
            vt.VectorTileLayer(
              theme: style.theme,
              tileProviders: style.providers,
              rasterSources: style.rasterSources,
              sprites: style.sprites,
              glyphs: style.glyphs,
            )
          else
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'org.trentoamodo.app',
            ),
        if (widget.polylines.isNotEmpty)
          PolylineLayer(polylines: widget.polylines, drawInSingleWorld: true),
        if (widget.markers.isNotEmpty) MarkerLayer(markers: widget.markers),
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsets.all(4),
            color: AppColors.background,
            child: Text(
              style != null
                  ? '© MapTiler | © OpenStreetMap contributors'
                  : '© OpenStreetMap contributors',
              textAlign: TextAlign.right,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}
