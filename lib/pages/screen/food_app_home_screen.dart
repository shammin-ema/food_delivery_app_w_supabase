

import 'package:flutter/material.dart';
import 'package:food_delivery_app/core/models/categories_model.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/pages/screen/view_all_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:food_delivery_app/pages/screen/food_detail_screen.dart';

//Main Screen
class FoodAppHomeScreen extends StatefulWidget {
  const FoodAppHomeScreen({super.key});

  @override
  State<FoodAppHomeScreen> createState() => _FoodAppHomeScreenState();
}

class _FoodAppHomeScreenState extends State<FoodAppHomeScreen> {
  late Future<List<CategoryModel>> futureCategories = fetchCategories();
  late Future<List<FoodModel>> futureFoodProducts = Future.value([]);

  List<CategoryModel> categories = [];
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  //Initialize Data
  void _initializeData() async {
    try {
      final fetchedCategories = await futureCategories;
      if (fetchedCategories.isNotEmpty) {
        if (!mounted) return;
        setState(() {
          categories = fetchedCategories;
          selectedCategory = fetchedCategories.first.name;
          futureFoodProducts = fetchFoodProduct(selectedCategory!);
        });
      }
    } catch (error) {
      print("Initialization Error : $error");
    }
  }



Future<List<FoodModel>> fetchFoodProduct(String category) async {
  try {
    final response = await Supabase.instance.client
        .from("food_product")
        .select()
        .eq("category", category);

    // Safe cast
    final data = List<Map<String, dynamic>>.from(response);

    return data.map((json) => FoodModel.fromJson(json)).toList();
  } catch (error) {
    print("Error fetching products: $error");
    return [];
  }
}





Future<List<CategoryModel>> fetchCategories() async {
  try {
    final response =
        await Supabase.instance.client.from("category_items").select();

    final data = response as List<dynamic>;

    return data.map((json) => CategoryModel.fromJson(json as Map<String, dynamic>)).toList();
  } catch (error) {
    print("Error fetching categories: $error");
    return [];
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appbarParts(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                appBanners(),
                const SizedBox(height: 25),
                const Text(
                  "Categories",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          //Category List
          _buildCategoryList(),

          const SizedBox(height: 30),

          // Popular Now + Horizontal Products
          _buildProductSection(),
        ],
      ),
    );
  }

  // Category List Builder
  Widget _buildCategoryList() {
    return FutureBuilder<List<CategoryModel>>(
      future: futureCategories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final categoriesList = snapshot.data!;

        return SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categoriesList.length,
            itemBuilder: (context, index) {
              final category = categoriesList[index];

              return Padding(
                padding:
                    EdgeInsets.only(left: index == 0 ? 15 : 0, right: 15),
                child: GestureDetector(
                  onTap: () {
                    handleCategoryTap(category.name);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedCategory == category.name
                          ? Colors.red
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selectedCategory == category.name
                                ? Colors.white
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            category.image,
                            width: 20,
                            height: 20,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.fastfood),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void handleCategoryTap(String category) {
    if (selectedCategory == category) return;
    setState(() {
      selectedCategory = category;
      futureFoodProducts = fetchFoodProduct(category);
    });
  }

  // Product Section
  Widget _buildProductSection() {
    return Expanded(
      child: FutureBuilder<List<FoodModel>>(
        future: futureFoodProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text("No Products Found"));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Popular Now",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ViewAllProductScreen()),
                        );
                      },
                      child: Row(
                        children: [
                          const Text(
                            "View All",
                            style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              //Horizontal scroll with Scrollbar
              SizedBox(
                height: 160,
                child: Scrollbar(
                  thumbVisibility: true,
                  thickness: 4,
                  radius: const Radius.circular(20),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == 0 ? 15 : 10,
                          right: index == products.length - 1 ? 15 : 0,
                        ),
                        child: ProductsItemsDisplay(
                          foodModel: products[index],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Banner 
  Container appBanners() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color.fromARGB(248, 221, 201, 195),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.only(top: 25, right: 25, left: 25),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    children: [
                      TextSpan(
                        text: "The Fastest In Delivery. ",
                        style: TextStyle(color: Colors.black),
                      ),
                      TextSpan(
                        text: "Food",
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                  child: const Text(
                    "Order Now",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Image.asset("assets/food_delivery/courier.png")
        ],
      ),
    );
  }

  //AppBar
  AppBar appbarParts() {
    return AppBar(
      backgroundColor: Colors.white,
      centerTitle: true,
      actions: [
        const SizedBox(width: 25),
        Container(
          height: 45,
          width: 45,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.asset("assets/food_delivery/icon/dash.png"),
        ),
        const Spacer(),
        Row(
          children: const [
            Icon(Icons.location_on_outlined,
                size: 18, color: Colors.redAccent),
            SizedBox(width: 5),
            Text(
              "Kathmandu, Nepal",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: Colors.orange),
          ],
        ),
        const Spacer(),
        Container(
          height: 45,
          width: 45,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.asset("assets/food_delivery/profile.png"),
        ),
        const SizedBox(width: 25),
      ],
    );
  }
}

//Product Card Widget
class ProductsItemsDisplay extends StatelessWidget {
  final FoodModel foodModel;

  const ProductsItemsDisplay({super.key, required this.foodModel});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FoodDetailScreen(product: foodModel),
          ),
        );
      },
      child: Container(
        width: 130,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20), // Rounded corner
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3), // Soft shadow
              spreadRadius: 2,
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                foodModel.imageCard,
                height: 60,
                width: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.fastfood, size: 50, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),

            // Product Name
            Text(
              foodModel.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 5),

            // Price
            Text(
              "\$${foodModel.price.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}




