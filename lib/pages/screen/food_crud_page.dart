import 'package:flutter/material.dart';
import 'package:food_delivery_app/core/models/food_model.dart';
import 'package:food_delivery_app/service/food_database.dart';

class FoodCrudPage extends StatefulWidget {
  const FoodCrudPage({super.key});

  @override
  State<FoodCrudPage> createState() => _FoodCrudPageState();
}

class _FoodCrudPageState extends State<FoodCrudPage> {
  final foodDb = FoodDatabase();

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final _imageDetailController = TextEditingController();
  final _descController = TextEditingController();
  final _rateController = TextEditingController();
  final _specialController = TextEditingController();
  final _kcalController = TextEditingController();
  final _timeController = TextEditingController();

  void _showFoodDialog({FoodModel? food}) {
    // Fill controllers if editing
    if (food != null) {
      _nameController.text = food.name;
      _categoryController.text = food.category;
      _priceController.text = food.price.toString();
      _imageController.text = food.imageCard;
      _imageDetailController.text = food.imageDetail;
      _descController.text = food.description;
      _rateController.text = food.rate.toString();
      _specialController.text = food.specialItems;
      _kcalController.text = food.kcal.toString();
      _timeController.text = food.time;
    } else {
      _nameController.clear();
      _categoryController.clear();
      _priceController.clear();
      _imageController.clear();
      _imageDetailController.clear();
      _descController.clear();
      _rateController.clear();
      _specialController.clear();
      _kcalController.clear();
      _timeController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(food == null ? "Add Food" : "Update Food"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Category')),
              TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
              TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'Image Card')),
              TextField(controller: _imageDetailController, decoration: const InputDecoration(labelText: 'Image Detail')),
              TextField(controller: _rateController, decoration: const InputDecoration(labelText: 'Rate'), keyboardType: TextInputType.number),
              TextField(controller: _specialController, decoration: const InputDecoration(labelText: 'Special Items')),
              TextField(controller: _kcalController, decoration: const InputDecoration(labelText: 'Kcal'), keyboardType: TextInputType.number),
              TextField(controller: _timeController, decoration: const InputDecoration(labelText: 'Time')),
              TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final newFood = FoodModel(
                id: food?.id,
                name: _nameController.text,
                category: _categoryController.text,
                price: double.tryParse(_priceController.text) ?? 0,
                imageCard: _imageController.text,
                imageDetail: _imageDetailController.text,
                rate: double.tryParse(_rateController.text) ?? 0,
                specialItems: _specialController.text,
                kcal: int.tryParse(_kcalController.text) ?? 0,
                time: _timeController.text,
                description: _descController.text,
              );

              if (food == null) {
                await foodDb.insertFood(newFood);
              } else {
                await foodDb.updateFood(newFood);
              }

              if (mounted) setState(() {});
              Navigator.pop(context);
            },
            child: Text(food == null ? "Save" : "Update"),
          ),
        ],
      ),
    );
  }

  /// ✅ Option 2: Delete by FoodModel
  void _deleteFood(FoodModel food) async {
    await foodDb.deleteFood(food);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Food CRUD")),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFoodDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<FoodModel>>(
        stream: foodDb.fetchFoods(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final foods = snapshot.data!;
          return ListView.builder(
            itemCount: foods.length,
            itemBuilder: (context, index) {
              final food = foods[index];
              return Card(
                child: ListTile(
                  leading: food.imageCard.isNotEmpty
                      ? Image.asset(food.imageCard, width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.fastfood),
                  title: Text(food.name),
                  subtitle: Text("${food.category} | \$${food.price}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () => _showFoodDialog(food: food), icon: const Icon(Icons.edit)),
                      IconButton(onPressed: () => _deleteFood(food), icon: const Icon(Icons.delete)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
