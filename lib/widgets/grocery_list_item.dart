import 'package:flutter/material.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/widgets/color_square.dart';

class GroceryListItem extends StatelessWidget {
  final GroceryItem groceryItem;
  final void Function(GroceryItem) onDismissed;

  const GroceryListItem({super.key, required this.groceryItem, required this.onDismissed});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(groceryItem.id),
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: .4),
        child: Center(
          child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onErrorContainer,),
        ),
      ),
      onDismissed: (direction) {
        onDismissed(groceryItem);
      },
      child: ListTile(
        leading: ColorSquare(color: groceryItem.category.color),
        title: Text(groceryItem.name),
        trailing: Text(
          '${groceryItem.quantity}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}
