/// Sample data model for the home feature.
class HomeItemModel {
  final String id;
  final String title;
  final String? description;

  const HomeItemModel({
    required this.id,
    required this.title,
    this.description,
  });
}
