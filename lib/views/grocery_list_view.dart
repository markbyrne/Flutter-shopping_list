import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/services/database_handler.dart';
import 'package:shopping_list/views/new_item_view.dart';
import 'package:shopping_list/widgets/grocery_list_item.dart';

class GroceryListView extends StatefulWidget {
  const GroceryListView({super.key});

  @override
  State<GroceryListView> createState() => _GroceryListViewState();
}

class _GroceryListViewState extends State<GroceryListView> {
  List<GroceryItem> _groceryList = [];
  bool _isLoading = true;
  String? _error;
  late DatabaseHandler _dbHandler;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    _dbHandler = DatabaseHandler();
    await _dbHandler.initializeDB();
    
    List<GroceryItem> loadedItems;
    try {
      loadedItems = await _dbHandler.getItems();
    } catch (e) {
      developer.log(
        'Error occurred',
        name: '_GroceryListViewState._loadItems',
        error: e,
      );
      setState(() {
        _error = 'Failed to fetch data. Please try again later.';
      });
      return;
    }

    setState(() {
      _groceryList = loadedItems;
      _isLoading = false;
    });
  }

  void _addItem() async {
    final newItem = await Navigator.of(context).push<GroceryItem>(
      MaterialPageRoute(builder: (ctx) => const NewItemView()),
    );

    if (newItem == null) {
      return;
    }

    setState(() {
      _groceryList.add(newItem);
    });
  }

  void _reAddItem(idx, item) async {
    developer.log(
      'Re-add item ${item.id}',
      name: '_GroceryListViewState._reAddItem',
    );

    try {
      _dbHandler.insertItem(item);
    } catch (e) {
      _showErrorSnackbar('An error occured while attempting to undo.');
      developer.log(
        'Failed to Re-add item ${item.id}',
        name: '_GroceryListViewState._reAddItem',
        error: e,
      );
      return;
    }

    setState(() {
      _groceryList.insert(idx, item);
    });
  }

  void _deleteItem(GroceryItem item) async {
    int idx = _groceryList.indexOf(item);
    developer.log(
      'User delete item ${item.id}',
      name: '_GroceryListViewState._deleteItem',
    );

    setState(() {
      _groceryList.remove(item);
    });

    try {
      await _dbHandler.deleteItem(item);
    } catch (e) {
      _showErrorSnackbar('An error occured while attempting to delete.');

      setState(() {
        _groceryList.insert(idx, item);
      });

      developer.log(
        'Error Deleting Item.',
        name: '_GroceryListViewState._deleteItem',
        error: e,
      );

      return;
    }
    _showUndoDeleteSnackbar(item, idx);
  }

  void _showErrorSnackbar(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showUndoDeleteSnackbar(GroceryItem item, int idx) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Item Deleted.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            developer.log(
              'Undo delete of ${item.id}',
              name: '_GroceryListViewState._showUndoDeleteSnackbar',
            );
            setState(() {
              _reAddItem(idx, item);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groceries'),
        actions: [IconButton(onPressed: _addItem, icon: const Icon(Icons.add))],
        actionsPadding: EdgeInsets.only(right: 12),
      ),
      body: _error != null
          ? Center(
              child: Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _groceryList.isEmpty
          ? const Center(
              child: Text('That\'s everything! No more items on list.'),
            )
          : ListView.builder(
              itemCount: _groceryList.length,
              itemBuilder: (ctx, i) {
                return GroceryListItem(
                  groceryItem: _groceryList[i],
                  onDismissed: _deleteItem,
                );
              },
            ),
    );
  }
}
