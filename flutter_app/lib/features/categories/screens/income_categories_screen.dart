// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/categories/widgets/MyCategory.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class IncomeCategoriesScreen extends StatefulWidget {
  const IncomeCategoriesScreen({super.key});

  @override
  IncomeCategoriesScreenState createState() => IncomeCategoriesScreenState();
}

class IncomeCategoriesScreenState extends State<IncomeCategoriesScreen> {
  final _categoriesController = CategoriesController();

  //* List of categories, some displayed by default
  List<MyCategory> incomeCategoriesList = [];

  Future<void> _handleGetCategories() async {
    final response = await _categoriesController.getCategories();

    setState(() {
      incomeCategoriesList = [];

      for (var category in response) {
        if (category["category_type"] == "income") {
          incomeCategoriesList.add(
            MyCategory(
              name: category["name"],
              icon: AppConverters.categoryIconFromString(category["icon"]),
              amount: 0, //* TRANSACTIONS
              categoryType: category["category_type"],
            ),
          );
        }
      }
    });
  }

  Future<void> _handleAddCategory(
    String name,
    String icon,
    String categoryType,
  ) async {
    await _categoriesController.addCategory(
      name: name,
      icon: icon,
      categoryType: categoryType,
    );
  }

  Future<void> _showAddCategoryDialog(BuildContext context) async {
    final _nameController = TextEditingController();
    IconData _selectedIcon = Iconsax.shopping_cart;
    String _selectedType = "expense";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("New Category"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(label: Text("Name")),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text("Expense"),
                        selected: _selectedType == 'expense',
                        // 2. Use setDialogState instead of setState
                        onSelected: (v) =>
                            setDialogState(() => _selectedType = 'expense'),
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text("Income"),
                        selected: _selectedType == 'income',
                        onSelected: (v) =>
                            setDialogState(() => _selectedType = 'income'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                              Iconsax.coffee,
                              Iconsax.tag,
                              Iconsax.hospital,
                              Iconsax.bill,
                            ]
                            .map(
                              (icon) => GestureDetector(
                                onTap: () {
                                  setDialogState(() => _selectedIcon = icon);
                                },
                                child: AnimatedContainer(
                                  duration: Duration(milliseconds: 200),
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: _selectedIcon == icon
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      icon,
                                      size: 20,
                                      color: _selectedIcon == icon
                                          ? Colors.white
                                          : Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Final data collection

                    await _handleAddCategory(
                      _nameController.text.trim(),
                      AppConverters.categoryIconToString(_selectedIcon),
                      _selectedType,
                    );

                    if (mounted) {
                      Navigator.pop(context);
                      await _handleGetCategories();
                    }
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _handleGetCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15.0, 5.0, 15.0, 20.0),
        child: Column(
          children: [
            incomeCategoriesList.isEmpty
                ? Text("No categories")
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: incomeCategoriesList.length,
                    itemBuilder: (context, index) {
                      return incomeCategoriesList[index];
                    },
                  ),

            Spacer(),

            MyButton(
              text: "Add Category",
              onTap: () async {
                await _showAddCategoryDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
