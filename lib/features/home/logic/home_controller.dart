import 'package:flutter/foundation.dart';
import '../data/models/home_item_model.dart';
import '../data/repositories/home_repository.dart';

class HomeController extends ChangeNotifier {
  HomeController({HomeRepository? repository})
      : _repository = repository ?? HomeRepository();

  final HomeRepository _repository;

  List<HomeItemModel> _items = const [];
  bool _isLoading = false;

  List<HomeItemModel> get items => _items;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _items = await _repository.fetchItems();
    _isLoading = false;
    notifyListeners();
  }
}
