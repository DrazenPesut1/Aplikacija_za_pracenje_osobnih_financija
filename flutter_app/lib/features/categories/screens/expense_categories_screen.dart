import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/categories/widgets/MyCategory.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ExpenseCategoriesScreen extends StatefulWidget {
  const ExpenseCategoriesScreen({super.key});

  @override
  ExpenseCategoriesScreenState createState() => ExpenseCategoriesScreenState();
}

class ExpenseCategoriesScreenState extends State<ExpenseCategoriesScreen> {
  final _categoriesController = CategoriesController();
  List<Map<String, dynamic>> _expenseCategories = [];

  @override
  void initState() {
    super.initState();
    _handleGetCategories();
  }

  Future<void> _handleGetCategories() async {
    final response = await _categoriesController.getCategories();
    setState(() {
      _expenseCategories = response
          .where((category) => category["category_type"] == "expense")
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
    final nameController = TextEditingController();
    IconData selectedIcon = Iconsax.shopping_cart;
    String selectedType = "expense";

    await showDialog(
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
                    controller: nameController,
                    decoration: const InputDecoration(label: Text("Name")),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text("Expense"),
                        selected: selectedType == 'expense',
                        onSelected: (_) =>
                            setDialogState(() => selectedType = 'expense'),
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text("Income"),
                        selected: selectedType == 'income',
                        onSelected: (_) =>
                            setDialogState(() => selectedType = 'income'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      Iconsax.coffee,
                      Iconsax.car,
                      Iconsax.health,
                      Iconsax.bill,
                      Iconsax.shopping_cart,
                      Iconsax.game,
                      Iconsax.bag,
                      Iconsax.people,
                      Iconsax.pet
                    ].map((icon) {
                      final isSelected = selectedIcon == icon;
                      return GestureDetector(
                        onTap: () =>
                            setDialogState(() => selectedIcon = icon),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Icon(
                              icon,
                              size: 20,
                              color: isSelected
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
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
                    await _handleAddCategory(
                      nameController.text.trim(),
                      AppConverters.categoryIconToString(selectedIcon),
                      selectedType,
                    );
                    if (context.mounted) {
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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
      child: Column(
        children: [
          _expenseCategories.isEmpty
              ? Expanded(
                  child: Center(child: Text("No categories", style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14,
                    color: colors.onSurfaceVariant
                  ),)),
                )
              : Expanded(
                  child: ListView.builder(
                    itemCount: _expenseCategories.length,
                    itemBuilder: (context, index) {
                      final category = _expenseCategories[index];
                      return Slidable(
                        endActionPane: ActionPane(
                          motion: const DrawerMotion(),
                          children: [
                            SlidableAction(
                              onPressed: (_) async  {
                                final didUpdate = await context.router.push(CategoryDetailsRoute(data: category));

                                if(didUpdate == true && mounted){
                                  await _handleGetCategories();
                                }
                              },
                              backgroundColor: colors.primary,
                              foregroundColor: colors.onSurface,
                              icon: Iconsax.more,
                              label: 'Details',
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                            SlidableAction(
                              onPressed: (_) async {
                                await _handleDeleteCategory(
                                  id: category["id"],
                                );
                                setState(() {
                                  _expenseCategories.removeAt(index);
                                });
                              },
                              backgroundColor: IndicatorColors.negativeFlowColor,
                              foregroundColor: colors.onSurface,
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

          MyButton(
            text: "Add Category",
            onTap: () async => await _showAddCategoryDialog(context),
          ),

          const SizedBox(
            height: 24.0,
          )
        ],
      ),
    );
  }
}