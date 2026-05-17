import '../models/home_item_model.dart';

/// Fetches data for the home feature.
class HomeRepository {
  Future<List<HomeItemModel>> fetchItems() async {
    // TODO: replace with real API call
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      HomeItemModel(id: '1', title: 'Welcome', description: 'Sample item'),
    ];
  }
}
