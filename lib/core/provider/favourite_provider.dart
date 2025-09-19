
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final favoriteProvider =
    ChangeNotifierProvider<FavoriteProvider>((ref) => FavoriteProvider());

class FavoriteProvider extends ChangeNotifier {
  List<String> _favoriteIds = [];
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  List<String> get favoriteIds => _favoriteIds;
  String? get userId => _supabaseClient.auth.currentUser?.id;

  FavoriteProvider() {
    loadFavorites();
  }

  Future<void> toggleFavorite(String productId) async {
    if (userId == null) return;
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
      await _supabaseClient
          .from("favourites")
          .delete()
          .match({"user_id": userId!, "product_id": productId});
    } else {
      _favoriteIds.add(productId);
      await _supabaseClient.from("favourites").insert({
        "user_id": userId,
        "product_id": productId,
      });
    }
    notifyListeners();
  }

  bool isExist(String productId) => _favoriteIds.contains(productId);

  Future<void> loadFavorites() async {
    if (userId == null) return;
    final data = await _supabaseClient
        .from("favourites")
        .select("product_id")
        .eq("user_id", userId!);

    _favoriteIds =
        (data as List).map((row) => row['product_id'].toString()).toList();
    notifyListeners();
  }
}
