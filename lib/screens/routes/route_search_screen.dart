import 'package:material_ui/material_ui.dart';
import '../../components/map_view.dart';

class RouteSearchScreen extends StatelessWidget {
  final bool showTiles;

  const RouteSearchScreen({
    super.key,
    this.showTiles = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MapView(showTiles: showTiles),
    );
  }
}