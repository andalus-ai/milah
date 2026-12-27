class MapTileCatalog {
  const MapTileCatalog({
    required this.datasetId,
    required this.datasetSlug,
    required this.datasetName,
    required this.domain,
    required this.version,
    required this.attribution,
    required this.tileJsonBase,
    required this.sources,
    this.publishedAt,
    this.featureCount,
    this.sourceChecksum,
  });
  final String datasetId;
  final String datasetSlug;
  final String datasetName;
  final String domain;
  final String version;
  final String attribution;
  final String tileJsonBase;
  final List<MapTileSource> sources;
  final DateTime? publishedAt;
  final int? featureCount;
  final String? sourceChecksum;

  factory MapTileCatalog.fromJson(Map<String, dynamic> json) => MapTileCatalog(
    datasetId: json['dataset_id'] as String,
    datasetSlug: json['dataset_slug'] as String,
    datasetName: json['dataset_name'] as String,
    domain: json['domain'] as String,
    version: json['version'] as String,
    attribution: json['attribution'] as String,
    tileJsonBase: json['tilejson_base'] as String,
    publishedAt: json['published_at'] == null ? null : DateTime.parse(json['published_at'] as String),
    featureCount: (json['feature_count'] as num?)?.toInt(),
    sourceChecksum: json['source_checksum'] as String?,
    sources: (json['sources'] as List<dynamic>? ?? const [])
        .map((item) => MapTileSource.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
  );
}

class MapTileSource {
  const MapTileSource({
    required this.layerId,
    required this.layerSlug,
    required this.name,
    required this.chartDomain,
    required this.minZoom,
    required this.maxZoom,
    required this.tileSource,
    required this.tileJsonUrl,
    required this.attribution,
    this.geometryType,
    this.style = const {},
  });
  final String layerId;
  final String layerSlug;
  final String name;
  final String chartDomain;
  final String? geometryType;
  final int minZoom;
  final int maxZoom;
  final String tileSource;
  final String tileJsonUrl;
  final String attribution;
  final Map<String, dynamic> style;

  factory MapTileSource.fromJson(Map<String, dynamic> json) => MapTileSource(
    layerId: json['layer_id'] as String,
    layerSlug: json['layer_slug'] as String,
    name: json['name'] as String,
    chartDomain: json['chart_domain'] as String,
    geometryType: json['geometry_type'] as String?,
    minZoom: (json['min_zoom'] as num).toInt(),
    maxZoom: (json['max_zoom'] as num).toInt(),
    tileSource: json['tile_source'] as String,
    tileJsonUrl: json['tilejson_url'] as String,
    attribution: json['attribution'] as String,
    style: Map<String, dynamic>.from(json['style'] as Map? ?? const {}),
  );
}
