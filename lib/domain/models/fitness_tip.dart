/// Information data: an educational article.
class FitnessTip {
  final String id;
  final String title;
  final String category;
  final String description;
  final String content;
  final String? imageUrl;

  const FitnessTip({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.content,
    this.imageUrl,
  });

  factory FitnessTip.fromJson(Map<String, dynamic> json) {
    return FitnessTip(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      content: json['content'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }
}
