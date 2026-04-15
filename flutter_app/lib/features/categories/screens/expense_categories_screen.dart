import 'package:app/core/app_font.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ExpenseCategoriesScreen extends StatefulWidget {
  const ExpenseCategoriesScreen({super.key});

  @override
  ExpenseCategoriesScreenState createState() => ExpenseCategoriesScreenState();
}

class ExpenseCategoriesScreenState extends State<ExpenseCategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15.0, 5.0, 15.0, 20.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: Slidable(
                // The endActionPane is what appears when swiping left
                endActionPane: ActionPane(
                  motion: const ScrollMotion(), // How the buttons animate in
                  children: [
                    SlidableAction(
                      onPressed: (context) => {}, //* _editCategory(id),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      icon: Iconsax.edit_2,
                      label: 'Edit',
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    SlidableAction(
                      onPressed: (context) => {}, //* _deleteCategory(id),
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      icon: Iconsax.trash,
                      label: 'Delete',
                      borderRadius: BorderRadius.circular(16.0),
                      padding: EdgeInsets.all(5.0),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Icon(Iconsax.car, size: 24),
                  title: Text(
                    "Transport",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  trailing: Icon(Iconsax.edit_2),
                  tileColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: Slidable(
                // The endActionPane is what appears when swiping left
                endActionPane: ActionPane(
                  motion: const ScrollMotion(), // How the buttons animate in
                  children: [
                    SlidableAction(
                      onPressed: (context) => {}, //* _editCategory(id),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      icon: Iconsax.edit_2,
                      label: 'Edit',
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    SlidableAction(
                      onPressed: (context) => {}, //* _deleteCategory(id),
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      icon: Iconsax.trash,
                      label: 'Delete',
                      borderRadius: BorderRadius.circular(16.0),
                      padding: EdgeInsets.all(5.0),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Icon(Iconsax.shopping_bag, size: 24),
                  title: Text(
                    "Groceries",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  trailing: Icon(Iconsax.edit_2),
                  tileColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.0),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: Slidable(
                // The endActionPane is what appears when swiping left
                endActionPane: ActionPane(
                  motion: const ScrollMotion(), // How the buttons animate in
                  children: [
                    SlidableAction(
                      onPressed: (context) => {}, //* _editCategory(id),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      icon: Iconsax.edit_2,
                      label: 'Edit',
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    SlidableAction(
                      onPressed: (context) => {}, //* _deleteCategory(id),
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      icon: Iconsax.trash,
                      label: 'Delete',
                      borderRadius: BorderRadius.circular(16.0),
                      padding: EdgeInsets.all(5.0),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Icon(Iconsax.coffee, size: 24),
                  title: Text(
                    "Cafe",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  trailing: Icon(Iconsax.edit_2),
                  tileColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
