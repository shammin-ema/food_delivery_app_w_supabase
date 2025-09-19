import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FoodDatabase {
  final _table = Supabase.instance.client.from('food_product');

  // Create / Insert
  Future<void> insertFood(FoodModel food) async {
    try {
      await _table.insert(food.toMap());
    } catch (e) {
      print("Insert Error: $e");
      rethrow;
    }
  }

  // Read / Fetch as Stream
  Stream<List<FoodModel>> fetchFoods() {
    return _table.stream(primaryKey: ['id']).order('id').map((maps) {
      try {
        final data = List<Map<String, dynamic>>.from(maps);
        return data.map((e) => FoodModel.fromMap(e)).toList();
      } catch (e) {
        print("Fetch Error: $e");
        return <FoodModel>[];
      }
    });
  }

  // Update
  Future<void> updateFood(FoodModel food) async {
    if (food.id == null) return; // Null-safe check
    try {
      await _table.update(food.toMap()).eq('id', food.id!);
    } catch (e) {
      print("Update Error: $e");
      rethrow;
    }
  }

  // Delete by FoodModel
  Future<void> deleteFood(FoodModel food) async {
    if (food.id == null) return; 
    try {
      await _table.delete().eq('id', food.id!);
    } catch (e) {
      print("Delete Error: $e");
      rethrow;
    }
  }

  // Delete by ID directly
  Future<void> deleteFoodById(int? id) async {
    if (id == null) return;
    try {
      await _table.delete().eq('id', id);
    } catch (e) {
      print("Delete by ID Error: $e");
      rethrow;
    }
  }
}
