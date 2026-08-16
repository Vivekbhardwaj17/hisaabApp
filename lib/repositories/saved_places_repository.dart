import '../database/db_helper.dart';
import '../models/saved_place_model.dart';

class SavedPlacesRepository {
  final DBHelper _db = DBHelper.instance;

  Future<List<SavedPlaceModel>> getAll() => _db.getAllSavedPlaces();

  Future<int> add(SavedPlaceModel place) => _db.insertSavedPlace(place);

  Future<int> update(SavedPlaceModel place) => _db.updateSavedPlace(place);

  Future<int> delete(int id) => _db.deleteSavedPlace(id);
}
