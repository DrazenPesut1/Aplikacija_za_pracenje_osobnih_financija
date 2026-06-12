import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/features/drawer_actions/recurring_transactions/recurring_transactions_controller.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddRecurringTransactionModal extends StatefulWidget {
  const AddRecurringTransactionModal({super.key});

  @override
  AddRecurringTransactionModalState createState() =>
      AddRecurringTransactionModalState();
}

class AddRecurringTransactionModalState
    extends State<AddRecurringTransactionModal> {
  String? _selectedCategoryId;
  String? _selectedAccountId;
  String _selectedFrequency = "monthly";
  DateTime _selectedStartDate = DateTime.now();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _categoriesController = CategoriesController();
  final _financialAccountsController = FinancialAccountController();
  final _recurringTransactionsController = RecurringTransactionsController();

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _accounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadModalData();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadModalData() async {
    try {
      final categories = await _categoriesController.getCategories();
      final accounts = await _financialAccountsController
          .getFinancialAccounts();
      setState(() {
        _categories = categories;
        _accounts = accounts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: colors.surfaceContainer,
              headerBackgroundColor: colors.surfaceContainer,
              headerForegroundColor: colors.onSurface,
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return colors.onSurface;
                }
                return colors.onSurface;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return colors.primary;
                }
                return Colors.transparent;
              }),
              todayForegroundColor: WidgetStateProperty.all(colors.primary),
              todayBackgroundColor: WidgetStateProperty.all(Colors.transparent),
              todayBorder: BorderSide(color: colors.primary),
              yearForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return colors.onSurface;
                }
                return colors.onSurface;
              }),
              yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return colors.primary;
                }
                return Colors.transparent;
              }),
              dividerColor: colors.onSurface.withAlpha(100),
              surfaceTintColor: Colors.transparent,
            ),
            textTheme: Theme.of(context).textTheme.copyWith(
              bodyLarge: TextStyle(
                fontFamily: AppFont.font,
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
              titleMedium: TextStyle(
                fontFamily: AppFont.font,
                fontWeight: FontWeight.bold,
                fontSize: 14.0,
                color: colors.onSurface,
              ),
              labelLarge: TextStyle(
                fontFamily: AppFont.font,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedStartDate = picked);
    }
  }

  Future<void> _handleAddRecurringTransaction() async {
    await _recurringTransactionsController.addRecurringTransaction(
      amount: double.parse(_amountController.text),
      description: _descriptionController.text,
      frequency: _selectedFrequency,
      categoryId: _selectedCategoryId!,
      accountId: _selectedAccountId!,
      startDate: _selectedStartDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.edgePadding,
        right: AppSizes.edgePadding,
        bottom: MediaQuery.of(context).viewInsets.bottom + 15,
      ),
      child: _isLoading
          ? const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16.0),

                  Center(
                    child: Text(
                      "Add Recurring Transaction",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppFont.font,
                        color: colors.onSurface,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Category",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Select category"),
                        dropdownColor: colors.surfaceContainerHigh,
                        value: _selectedCategoryId,
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c["id"],
                                child: Row(
                                  children: [
                                    Icon(
                                      AppConverters.categoryIconFromString(
                                        c["icon"],
                                      ),
                                      size: 18,
                                      color: colors.onSurface,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(c["name"]),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedCategoryId = value),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Account",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Select account"),
                        dropdownColor: colors.surfaceContainerHigh,
                        value: _selectedAccountId,
                        items: _accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a["id"],
                                child: Row(
                                  children: [
                                    FaIcon(
                                      AppConverters.brandIconFromString(
                                        a["icon"],
                                      ),
                                      size: 18,
                                      color: colors.onSurface,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(a["name"]),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _selectedAccountId = value),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Amount",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "0.00",
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontFamily: AppFont.font,
                        color: colors.onSurface,
                      ),
                      filled: true,
                      fillColor: colors.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixText: "€ ",
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      hintText: "e.g. Netflix subscription",
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontFamily: AppFont.font,
                        color: colors.onSurface,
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
                    "Frequency",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Row(
                    children: ["daily", "weekly", "monthly"].map((f) {
                      final isSelected = _selectedFrequency == f;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedFrequency = f),
                          child: Container(
                            margin: EdgeInsets.only(
                              right: f != "monthly" ? 8 : 0,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colors.primary
                                  : colors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                f[0].toUpperCase() + f.substring(1),
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  color: isSelected
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Start Date",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  GestureDetector(
                    onTap: _pickStartDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: colors.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "${_selectedStartDate.day}/${_selectedStartDate.month}/${_selectedStartDate.year}",
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: AppFont.font,
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  MyButton(
                    text: "Save",
                    onTap: () async {
                      await _handleAddRecurringTransaction();
                      if (mounted) Navigator.pop(context);
                    },
                  ),

                  const SizedBox(height: 32.0),
                ],
              ),
            ),
    );
  }
}
