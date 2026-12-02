class ShoppingListItem {
  ShoppingListItem(this.name, {this.id = '', this.isChecked = false});

  final String id;
  String name;
  bool isChecked;
}
