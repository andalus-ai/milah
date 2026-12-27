class GeoPoint {
 const GeoPoint({required this.latitude,required this.longitude});
 final double latitude,longitude;
 List<double> toGeoJsonCoordinates()=>[longitude,latitude];
 factory GeoPoint.fromGeoJsonCoordinates(List<dynamic> c){if(c.length<2)throw const FormatException('Expected longitude and latitude.');return GeoPoint(longitude:(c[0] as num).toDouble(),latitude:(c[1] as num).toDouble());}
}
