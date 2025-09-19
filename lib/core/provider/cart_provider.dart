import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cart_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartProvider extends ChangeNotifier {
  final SupabaseClient _supabaseClient = Supabase.instance.client;
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalPrice => _items.fold(
        0,
        (sum, item) =>
            sum + ((item.productData['price'] ?? 0) * item.quantity),
      );

  CartProvider() {
    loadCart();
  }

  Future<void> loadCart() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    final response =
        await _supabaseClient.from("cart").select().eq("user_id", userId);

    _items
      ..clear()
      ..addAll((response as List).map((e) => CartItem.fromMap(e)).toList());

    notifyListeners();
  }

  Future<void> addCart(
      String productId, Map<String, dynamic> productData, int quantity) async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    final existing = await _supabaseClient
        .from("cart")
        .select()
        .eq("user_id", userId)
        .eq("product_id", productId)
        .maybeSingle();

    if (existing != null) {
      final newQuantity = (existing['quantity'] ?? 0) + quantity;
      await _supabaseClient
          .from("cart")
          .update({'quantity': newQuantity}).eq("id", existing['id']);

      final index = _items.indexWhere((i) => i.productId == productId);
      if (index != -1) _items[index].quantity = newQuantity;
    } else {
      final response = await _supabaseClient.from("cart").insert({
        "user_id": userId,
        "product_id": productId,
        "product_data": productData,
        "quantity": quantity,
      }).select();

      if (response.isNotEmpty) {
        _items.add(CartItem.fromMap(response.first));
      }
    }
    notifyListeners();
  }

  Future<void> removeCart(String id) async {
    await _supabaseClient.from("cart").delete().eq("id", id);
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

/// ✅ Riverpod provider for CartProvider
final cartProvider = ChangeNotifierProvider<CartProvider>((ref) {
  return CartProvider();
});
