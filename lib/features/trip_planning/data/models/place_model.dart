
class PlaceModel {
  final String id;
  final String destinationId;
  final String categoryId;
  final String categoryName;
  final String name;
  final String? description;
  final String? imageUrl;
  final double estimatedCost;

  const PlaceModel({
    required this.id,
    required this.destinationId,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    this.description,
    this.imageUrl,
    required this.estimatedCost,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final category = json['categories'] as Map<String, dynamic>?;

    return PlaceModel(
      id: json['id'].toString(),
      destinationId: json['destination_id'].toString(),
      categoryId: json['category_id'].toString(),
      categoryName: category?['name']?.toString() ?? 'Unknown Category',
      name: json['name'].toString(),
      description: json['description']?.toString(),
      imageUrl: json['image_url']?.toString(),
      estimatedCost: (json['estimated_cost'] as num?)?.toDouble() ?? 0,
    );
  }
}
