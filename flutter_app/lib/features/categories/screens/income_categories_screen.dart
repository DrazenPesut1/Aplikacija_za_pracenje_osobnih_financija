// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/categories/widgets/MyCategory.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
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
  List<Map<String, dynamic>> _incomeCategories = [];

  Future<void> _handleGetCategories() async {
    final response = await _categoriesController.getCategories();

    setState(() {
      _incomeCategories = response
          .where((category) => category["category_type"] == "income")
          .toList()
          .cast<Map<String, dynamic>>();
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

  Future<void> _handleDeleteCategory({required String id}) async {
    await _categoriesController.deleteCategory(id: id);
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
                              Iconsax.money_recive,
                              Iconsax.people,
                              Iconsax.gift,
                              Iconsax.receipt_discount,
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
            _incomeCategories.isEmpty
              ? const Expanded(
                  child: Center(child: Text("No categories")),
                )
              : Expanded(
                  child: ListView.builder(
                    itemCount: _incomeCategories.length,
                    itemBuilder: (context, index) {
                      final category = _incomeCategories[index];
                      return Slidable(
                        endActionPane: ActionPane(
                          motion: const ScrollMotion(),
                          children: [
                            SlidableAction(
                              onPressed: (_) async  {
                                context.router.push(CategoryDetailsRoute(data: category));

                                await _handleGetCategories();
                              },
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              icon: Iconsax.more,
                              label: 'Details',
                              borderRadius: BorderRadius.circular(16.0),
                              padding: EdgeInsets.zero,
                            ),
                            SlidableAction(
                              onPressed: (_) async {
                                await _handleDeleteCategory(
                                  id: category["id"],
                                );
                                setState(() {
                                  _incomeCategories.removeAt(index);
                                });
                              },
                              backgroundColor: Colors.red.shade600,
                              foregroundColor: Colors.white,
                              icon: Iconsax.trash,
                              label: 'Delete',
                              borderRadius: BorderRadius.circular(16.0),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        child: MyCategory(
                          name: category["name"],
                          icon: AppConverters.categoryIconFromString(
                            category["icon"],
                          ),
                          categoryType: category["category_type"],
                        ),
                      );
                    },
                  ),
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
