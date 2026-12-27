class MapDataset {
  const MapDataset({
    required this.id,
    required this.slug,
    required this.name,
    required this.domain,
    required this.status,
    this.description,
  });
  final String id;
  final String slug;
  final String name;
  final String domain;
  final String status;
  final String? description;

  factory MapDataset.fromJson(Map<String, dynamic> json) => MapDataset(
    id: json['id'] as String,
    slug: json['slug'] as String,
    name: json['name'] as String,
    domain: json['domain'] as String,
    status: json['status'] as String,
    description: json['description'] as String?,
  );
}
