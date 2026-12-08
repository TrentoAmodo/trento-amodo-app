import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';

class MapView extends StatefulWidget {
  final bool showTiles;
  final List<Marker> markers;
  final List<Polyline> polylines;

  const MapView({
    super.key,
    this.showTiles = true,
    this.markers = const [],
    this.polylines = const [],
  });

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const String mapTilerApiKey = String.fromEnvironment(
    'MAPTILER_API_KEY',
  );

  static const String darkMapId = '01a237cf-5f0e-76d9-9fb0-31e87a5b4adc';

  Future<vt.Style>? mapStyle;

  @override
  void initState() {
    super.initState();

    if (widget.showTiles && mapTilerApiKey.isNotEmpty) {
      mapStyle = vt.StyleReader(
        uri: 'https://api.maptiler.com/maps/$darkMapId/style.json?key={key}',
        apiKey: mapTilerApiKey,
      ).read();
    }
  }

  @override
  void dispose() {
    mapStyle?.then((style) => style.dispose()).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(46.0748, 11.1217),
        initialZoom: 14,
        maxZoom: 21,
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
          PolylineLayer(polylines: widget.polylines),
        if (widget.markers.isNotEmpty) MarkerLayer(markers: widget.markers),
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsets.all(4),
            color: const Color(0xFF101914),
            child: Text(
              style != null
                  ? '© MapTiler | © OpenStreetMap contributors'
                  : '© OpenStreetMap contributors',
              textAlign: TextAlign.right,
              style: const TextStyle(color: Color(0xFFDFE7E1), fontSize: 10),
            ),
          ),
        ),
      ],
    );
  }
}
