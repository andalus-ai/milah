import 'geo_point.dart';
class MapPlace { const MapPlace({required this.id,required this.name,required this.description,required this.position,required this.category}); final String id,name,description,category; final GeoPoint position; }
