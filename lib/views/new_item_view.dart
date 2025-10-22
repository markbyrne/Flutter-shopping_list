import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/services/database_handler.dart';
import 'package:shopping_list/widgets/color_square.dart';


class NewItemView extends StatefulWidget {
  const NewItemView({super.key});

  @override
  State<NewItemView> createState() => _NewItemViewState();
}

class _NewItemViewState extends State<NewItemView> {
  final _formKey = GlobalKey<FormState>();
  Category? _selectedCategory;
  late String _name;
  late int _quantity;
  bool _isSending = false;
  late DatabaseHandler _dbHandler;

  @override
  void initState() {
    super.initState();
    _dbHandler = DatabaseHandler();
    _dbHandler.initializeDB();
  }


  void _saveItem() async {

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final newItem = GroceryItem(
        name: _name,
        quantity: _quantity,
        category: _selectedCategory!,
      );

      setState(() {
        _isSending = true;
      });

      try {
        _dbHandler.insertItem(newItem);
      } catch (e) {
        developer.log(
          'Unable to save item.',
          name: '_NewItemViewState._saveItem',
          error: e,
        );
        setState(() {
          _isSending = false;

          _showErrorSnackbar(
            'Unable to save item. Please try again later.',
          );
        });
        return;
      }

      setState(() {
        _isSending = false;
      });

      // if app context has changed (not on this page anymore) don't pop
      if (!mounted) {
        return;
      }

      Navigator.of(
        context,
      ).pop(newItem);
    }
  }

  void _reset() {
    _formKey.currentState!.reset();
  }

  void _showErrorSnackbar(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    _selectedCategory ??= categories.entries.first.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Add a new item')),
      body: Padding(
        padding: const EdgeInsetsGeometry.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Grocery Item Name
              TextFormField(
                maxLength: 50,
                decoration: const InputDecoration(label: Text('Name')),
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      value.trim().length <= 1 ||
                      value.trim().length > 50) {
                    return 'Must be 2 to 50 characters.';
                  }
                  return null;
                },
                onSaved: (value) {
                  _name = value!;
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    // Grocery Item Quantity
                    child: TextFormField(
                      decoration: InputDecoration(
                        label: const Text('Quantity'),
                      ),
                      initialValue: '1',
                      keyboardType: TextInputType.numberWithOptions(),
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            int.tryParse(value) == null ||
                            int.tryParse(value)! <= 0) {
                          return 'Must be a positive number.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _quantity = int.parse(value!);
                      },
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField(
                      items: categories.entries
                          .map(
                            (entry) => DropdownMenuItem<Category>(
                              value: entry.value,
                              child: Row(
                                children: [
                                  ColorSquare(
                                    color: entry.value.color,
                                    size: 16.0,
                                  ),
                                  SizedBox(width: 6),
                                  Text(entry.value.name),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value!;
                        });
                      },
                      initialValue: _selectedCategory,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: Key('reset-add-item-screen-button'),
                    onPressed: _isSending ? null : _reset,
                    child: const Text('Reset'),
                  ),
                  ElevatedButton(
                    key: Key('add-item-submit-button'),
                    onPressed: _isSending ? null : _saveItem,
                    child: _isSending
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(),
                          )
                        : const Text('Add Item'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
