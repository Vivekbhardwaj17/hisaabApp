import 'package:flutter/material.dart';

import '../models/saved_place_model.dart';
import '../repositories/saved_places_repository.dart';

class SavedPlacesProvider extends ChangeNotifier {
  final SavedPlacesRepository _repo = SavedPlacesRepository();

  List<SavedPlaceModel> _places = [];
  bool _loading = true;

  List<SavedPlaceModel> get places => _places;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _places = await _repo.getAll();
    _loading = false;
    notifyListeners();
  }

  Future<void> addPlace(SavedPlaceModel place) async {
    await _repo.add(place);
    await load();
  }

  Future<void> updatePlace(SavedPlaceModel place) async {
    await _repo.update(place);
    await load();
  }

  Future<void> deletePlace(int id) async {
    await _repo.delete(id);
    await load();
  }
}
