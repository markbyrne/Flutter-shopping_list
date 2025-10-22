import 'package:hive_flutter/hive_flutter.dart';
import 'package:shopping_list/models/grocery_item.dart';

class DatabaseHandler {
  Box<GroceryItem>? db;

  DatabaseHandler();

  void _checkIsInit() {
    if (db == null) {
      throw StateError(
          'Database is not initialized. Must await initializeDB() prior to making any further requests.');
    }
  }

  Future<bool> initializeDB() async {
    try {
      // Initialize Hive
      await Hive.initFlutter();

      // Register the adapter if not already registered
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(GroceryItemAdapter());
      }

      // Open the box
      db = await Hive.openBox<GroceryItem>('groceryList');
      return true;
    } catch (e) {
      print('Error initializing database: $e');
      return false;
    }
  }

  Future<void> insertItem(GroceryItem item) async {
    _checkIsInit();

    // Use the item's id as the key
    await db!.put(item.id, item);
  }

  Future<List<GroceryItem>> getItems() async {
    _checkIsInit();

    // Get all values from the box
    return db!.values.toList();
  }

  Future<void> deleteItem(GroceryItem item) async {
    _checkIsInit();
    await db!.delete(item.id);
  }

  // Optional: Close the database when done
  Future<void> close() async {
    await db?.close();
  }
}