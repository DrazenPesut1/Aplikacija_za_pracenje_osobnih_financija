import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/features/drawer_actions/monthly_budgets/budgets_controller.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddTransactionModal extends StatefulWidget {
  const AddTransactionModal({super.key});

  @override
  AddTransactionModalState createState() => AddTransactionModalState();
}

class AddTransactionModalState extends State<AddTransactionModal> {
  String _selectedType = "expense";
  String? _selectedCategoryId;
  String? _selectedAccountId;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _categoriesController = CategoriesController();
  final _financialAccountsController = FinancialAccountController();
  final _transactionsController = TransactionsController();
  final _budgetsController = BudgetsController();

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _accounts = [];
  bool _isLoading = true;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: colors.surfaceContainer,
              headerBackgroundColor: colors.surfaceContainer,
              headerForegroundColor: colors.onSurface,
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.onSurface;
                return colors.onSurface;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.primary;
                return Colors.transparent;
              }),
              todayForegroundColor: WidgetStateProperty.all(colors.primary),
              todayBackgroundColor: WidgetStateProperty.all(Colors.transparent),
              todayBorder: BorderSide(color: colors.primary),
              yearForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.onSurface;
                return colors.onSurface;
              }),
              yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.primary;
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
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: colors.surfaceContainer,
              hourMinuteColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.primary;
                return colors.surfaceContainer;
              }),
              hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.onSurface;
                return colors.onSurface;
              }),
              dialBackgroundColor: colors.surfaceContainer,
              dialHandColor: colors.primary,
              dialTextColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.onSurface;
                return colors.onSurface;
              }),
              entryModeIconColor: colors.onSurface,
              helpTextStyle: TextStyle(
                fontFamily: AppFont.font,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
              dayPeriodColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.primary;
                return colors.surfaceContainer;
              }),
              dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
                if (states.contains(WidgetState.selected))
                  return colors.onSurface;
                return colors.onSurface;
              }),
              dayPeriodBorderSide: BorderSide(
                color: colors.onSurface.withOpacity(0.2),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            textTheme: Theme.of(context).textTheme.copyWith(
              bodyLarge: TextStyle(
                fontFamily: AppFont.font,
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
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
      setState(() => _selectedTime = picked);
    }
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

  Future<void> _handleAddTransaction() async {
    final DateTime fullDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await _transactionsController.addTransaction(
      amount: double.parse(_amountController.text),
      description: _descriptionController.text,
      date: fullDateTime,
      categoryId: _selectedCategoryId!,
      accountId: _selectedAccountId!,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadModalData();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
      child: _isLoading
          ? const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16.0),

                Center(
                  child: Text(
                    "Add Transaction",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedType = "expense";
                          _selectedCategoryId = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == "expense"
                                ? colors.primary
                                : colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Expense",
                              style: TextStyle(
                                color: _selectedType == "expense"
                                    ? colors.onSurface
                                    : colors.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                                fontFamily: AppFont.font,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _selectedType = "income";
                          _selectedCategoryId = null;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _selectedType == "income"
                                ? colors.primary
                                : colors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              "Income",
                              style: TextStyle(
                                color: _selectedType == "income"
                                    ? colors.onSurface
                                    : colors.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                                fontFamily: AppFont.font,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
                          .where((c) => c["category_type"] == _selectedType)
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
                  "Description (optional)",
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
                    hintText: "Add a note...",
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
                  "Date & Time",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: AppFont.font,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6.0),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickDate,
                        child: Container(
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
                                "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickTime,
                        child: Container(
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
                                Icons.access_time,
                                size: 16,
                                color: colors.onSurface,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "${_selectedTime.hour}:${_selectedTime.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                MyButton(
                  text: "Save Transaction",
                  onTap: () async {
                    await _handleAddTransaction();

                    if (_selectedType == "expense") {
                      try {
                        // Instantiate your helper layer class containing the GET status methods
                        
                        // Fire the category alert math loop
                        await _budgetsController.getCategoryBudgetStatus(
                          categoryId: _selectedCategoryId!,
                          month: _selectedDate,
                        );

                        // Fire the overall global monthly limit loop
                        await _budgetsController.getMonthlyBudget(
                          month: _selectedDate,
                        );
  
                      } catch (e) {
                        debugPrint("⚠️ Budget limit check failed running in background: $e");
                        // Kept inside a try/catch block so a network timeout here 
                        // won't freeze the modal or stop the app from returning to the dashboard.
                      }
                    }

                    if (mounted) Navigator.pop(context);
                  },
                ),

                const SizedBox(height: 32.0),
              ],
            ),
    );
  }
}
