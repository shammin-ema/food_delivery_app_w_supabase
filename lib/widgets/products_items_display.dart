import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/core/provider/favourite_provider.dart';
import 'package:food_delivery_app/pages/screen/food_detail_screen.dart';

class ProductsItemsDisplay extends ConsumerWidget {
  final FoodModel foodModel;

  const ProductsItemsDisplay({super.key, required this.foodModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(favoriteProvider);
    Size size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 800),
            pageBuilder: (_, __, ___) => FoodDetailScreen(product: foodModel),
          ),
        );
      },
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background card
          Positioned(
            bottom: 35,
            child: Container(
              height: 200,
              width: size.width * 0.5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    spreadRadius: 5,
                    blurRadius: 15,
                  ),
                ],
              ),
            ),
          ),

          // Favorite / hot icon (video-style, backgroundColor removed)
          Positioned(
            top: 10,
            right: 10,
            child: GestureDetector(
              onTap: () {
                  ref.read(favoriteProvider).toggleFavorite(foodModel.name);
              },
              child: provider.isExist(foodModel.name)
                  ? Image.asset(
                      "assets/food_delivery/icon/fire.png",
                      height: 22,
                    )
                  : const Icon(
                      Icons.local_fire_department,
                      color: Colors.red,
                      size: 22,
                    ),
            ),
          ),

          // Food content
          Container(
            width: size.width * 0.5,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Hero(
                  tag: foodModel.imageCard,
                  child: Image.network(
                    foodModel.imageCard ,
                    height: 140,
                    width: 150,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image, size: 40),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  foodModel.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  foodModel.specialItems,
                  style: const TextStyle(
                    height: 1.2,
                    letterSpacing: 0.5,
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 3),
                    Text(
                      foodModel.rate.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      foodModel.category,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    children: [
                      const TextSpan(
                        text: "\$",
                        style: TextStyle(fontSize: 14, color: Colors.red),
                      ),
                      TextSpan(
                        text: "${foodModel.price}",
                        style: const TextStyle(fontSize: 22, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
