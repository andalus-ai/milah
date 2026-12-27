import 'package:flutter_map/flutter_map.dart';
/// OSM raster tiles. Identify the app user agent and follow the tile usage policy.
class OsmTileLayer{const OsmTileLayer({required this.userAgentPackageName,this.urlTemplate='https://tile.openstreetmap.org/{z}/{x}/{y}.png'});final String userAgentPackageName;final String urlTemplate;TileLayer build()=>TileLayer(urlTemplate:urlTemplate,userAgentPackageName:userAgentPackageName);}
