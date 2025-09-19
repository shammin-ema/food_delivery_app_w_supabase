import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/service/snack_bar.dart';
import 'package:readmore/readmore.dart';
import 'package:food_delivery_app/core/provider/cart_provider.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final FoodModel product;

  const FoodDetailScreen({super.key, required this.product});

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  int quantity = 1;
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final String imagePath = product.imageDetail.isNotEmpty
        ? product.imageDetail
        : "assets/food_delivery/product/cheese_burger1.png";

    final String description = product.description.isNotEmpty
        ? product.description
        : "Description not available";

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 176, 153, 78).withAlpha(76),
              image: const DecorationImage(
                image: AssetImage('assets/food_delivery/food_pattern.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.black),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              setState(() {
                                isFavorite = !isFavorite;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Image
                  Hero(
                    tag: product.imageCard,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        imagePath,
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.35,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title + Price
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "\$${product.price}",
                                style: const TextStyle(
                                  fontSize: 30,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const TextSpan(
                                text: " / per item",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Info Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            foodInfo("assets/food_delivery/icon/star.png",
                                product.rate.toString()),
                            foodInfo("assets/food_delivery/icon/fire.png",
                                "${product.kcal} Kcal"),
                            foodInfo("assets/food_delivery/icon/time.png",
                                product.time),
                          ],
                        ),

                        const SizedBox(height: 25),

                        // Quantity selector
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (quantity > 1) {
                                        setState(() {
                                          quantity--;
                                        });
                                      }
                                    },
                                    icon: const Icon(Icons.remove,
                                        color: Colors.white),
                                  ),
                                  Text(
                                    quantity.toString(),
                                    style: const TextStyle(
                                        fontSize: 18, color: Colors.white),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        quantity++;
                                      });
                                    },
                                    icon: const Icon(Icons.add,
                                        color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              "\$${(product.price * quantity).toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.redAccent),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        // Description
                        const Text(
                          "Description",
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ReadMoreText(
                          description,
                          trimLines: 3,
                          trimMode: TrimMode.Line,
                          trimCollapsedText: "Read More",
                          trimExpandedText: "Read Less",
                          colorClickableText: Colors.orange,
                          style: const TextStyle(
                              fontSize: 16, color: Colors.black87, height: 1.5),
                          moreStyle: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Add to Cart
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: MaterialButton(
              onPressed: () async {
                await ref.read(cartProvider).addCart(
                      widget.product.id.toString(), // ✅ productId পাঠাচ্ছি
                      widget.product.toMap(),       // ✅ পুরো ডেটা
                      quantity,
                    );

                showSnackBar(
                  context,
                  "${widget.product.name} added to cart!",
                  color: Colors.green,
                );
              },
              height: 65,
              color: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(40),
              ),
              minWidth: double.infinity,
              child: const Text(
                "Add to Cart",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method
  Row foodInfo(String image, String value) {
    return Row(
      children: [
        Image.asset(image, width: 25),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 16, color: Colors.black),
        ),
      ],
    );
  }
}
