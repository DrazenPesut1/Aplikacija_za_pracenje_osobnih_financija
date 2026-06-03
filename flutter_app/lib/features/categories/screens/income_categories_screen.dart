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
    final nameController = TextEditingController();
    IconData selectedIcon = Iconsax.money_recive;
    String selectedType = "expense";
    final colors = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: colors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                "New Category",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Name",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: "e.g. Salary",
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontFamily: AppFont.font,
                        color: colors.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: colors.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Type",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedType = "expense"),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedType == "expense"
                                  ? colors.primary
                                  : colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                "Expense",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontWeight: FontWeight.bold,
                                  color: selectedType == "expense"
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedType = "income"),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selectedType == "income"
                                  ? colors.primary
                                  : colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                "Income",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontWeight: FontWeight.bold,
                                  color: selectedType == "income"
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Icon",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                          Iconsax.money_recive,
                          Iconsax.people,
                          Iconsax.gift,
                          Iconsax.receipt_discount,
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
                                    ? colors.primary
                                    : colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: isSelected
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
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
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await _handleAddCategory(
                      nameController.text.trim(),
                      AppConverters.categoryIconToString(selectedIcon),
                      selectedType,
                    );
                    if (mounted) {
                      Navigator.pop(context);
                      await _handleGetCategories();
                    }
                  },
                  child: Text(
                    "Save",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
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
                ? const Expanded(child: Center(child: Text("No categories")))
                : Expanded(
                    child: ListView.builder(
                      itemCount: _incomeCategories.length,
                      itemBuilder: (context, index) {
                        final category = _incomeCategories[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Slidable(
                            endActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) async {
                                    context.router.push(
                                      CategoryDetailsRoute(data: category),
                                    );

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
