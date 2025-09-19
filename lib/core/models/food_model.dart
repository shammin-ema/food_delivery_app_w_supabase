
class FoodModel {
  final int? id;
  final String name;
  final String category;
  final double price;
  final String imageCard;
  final String imageDetail;
  final double rate;
  final String specialItems;
  final int kcal;
  final String time;
  final String description;

  FoodModel({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageCard,
    required this.imageDetail,
    required this.rate,
    required this.specialItems,
    required this.kcal,
    required this.time,
    required this.description,
  });

  /// Parse dynamic data safely
  factory FoodModel.fromMap(Map<String, dynamic> map) {
    int? parseId(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString());
    }

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString()) ?? 0;
    }

    String pick(Map<String, dynamic> m, List<String> keys) {
      for (final k in keys) {
        if (m.containsKey(k) && m[k] != null) return m[k].toString();
      }
      return '';
    }

    return FoodModel(
      id: parseId(map['id']),
      name: pick(map, ['name', 'title']),
      category: pick(map, ['category', 'cat']),
      price: parseDouble(map['price']),
      imageCard: pick(map, ['image_card', 'imageCard', 'image']),
      imageDetail: pick(map, ['image_detail', 'imageDetail']),
      rate: parseDouble(map['rate']),
      specialItems: pick(map, ['special_items', 'specialItems']),
      kcal: parseInt(map['kcal']),
      time: pick(map, ['time']),
      description: pick(map, ['description', 'desc']),
    );
  }

  factory FoodModel.fromJson(Map<String, dynamic> json) => FoodModel.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'price': price,
      'image_card': imageCard,
      'image_detail': imageDetail,
      'rate': rate,
      'special_items': specialItems,
      'kcal': kcal,
      'time': time,
      'description': description,
    };
  }

  Map<String, dynamic> toJson() => toMap();
}
