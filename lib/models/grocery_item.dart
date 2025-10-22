import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/category.dart';
import 'package:uuid/uuid.dart';

part 'grocery_item.g.dart';

const uuid = Uuid();

@HiveType(typeId: 0)
class GroceryItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int quantity;

  @HiveField(3)
  final String categoryName; // Store category name instead of Category object

  // Computed property to get the Category object
  Category get category => categories.entries
      .firstWhere((c) => c.value.name == categoryName)
      .value;

  GroceryItem({
    String? id,
    required this.name,
    required this.quantity,
    required Category category,
  })  : id = id ?? uuid.v4(),
        categoryName = category.name;

  GroceryItem.withCategoryName({required this.id, required this.name, required this.quantity, required this.categoryName});

  GroceryItem.fromJson(String jsonString) : this.fromMap(json.decode(jsonString));

  GroceryItem.fromMap(Map<String, dynamic> map)
      : id = map['id'],
        name = map['name'],
        quantity = map['quantity'],
        categoryName = map['category'];

  GroceryItem.copyFrom(GroceryItem groceryItem, {id, name, quantity, category})
      : id = id ?? groceryItem.id,
        name = name ?? groceryItem.name,
        quantity = quantity ?? groceryItem.quantity,
        categoryName = category?.name ?? groceryItem.categoryName;

  String get toJson {
    return json.encode(toMap);
  }

  Map<String, dynamic> get toMap {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'category': categoryName,
    };
  }

  @override
  String toString() {
    return "GroceryItem{'id': $id, 'name': $name, 'quantity': $quantity, 'category': $categoryName}";
  }
}