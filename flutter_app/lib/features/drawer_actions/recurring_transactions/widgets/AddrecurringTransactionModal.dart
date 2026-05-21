import 'package:app/core/app_converters.dart';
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
      final accounts =
          await _financialAccountsController.getFinancialAccounts();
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
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 15,
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Center(
                    child: Text(
                      "Add Recurring Transaction",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Category dropdown
                  Text(
                    "Category",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Select category"),
                        value: _selectedCategoryId,
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c["id"],
                                child: Row(
                                  children: [
                                    Icon(
                                      AppConverters.categoryIconFromString(
                                          c["icon"]),
                                      size: 18,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(c["name"]),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedCategoryId = value);
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Account dropdown
                  Text(
                    "Account",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Select account"),
                        value: _selectedAccountId,
                        items: _accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a["id"],
                                child: Row(
                                  children: [
                                    FaIcon(
                                      AppConverters.brandIconFromString(
                                          a["icon"]),
                                      size: 18,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(a["name"]),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          setState(() => _selectedAccountId = value);
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Amount field
                  Text(
                    "Amount",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "0.00",
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixText: "€ ",
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Description field
                  Text(
                    "Description",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      hintText: "e.g. Netflix subscription",
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Frequency selector
                  Text(
                    "Frequency",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ["daily", "weekly", "monthly"].map((f) {
                      final isSelected = _selectedFrequency == f;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedFrequency = f),
                          child: Container(
                            margin: EdgeInsets.only(
                                right: f != "monthly" ? 8 : 0),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                f[0].toUpperCase() + f.substring(1),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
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

                  // Start date picker
                  Text(
                    "Start Date",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickStartDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "${_selectedStartDate.day}/${_selectedStartDate.month}/${_selectedStartDate.year}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Save button
                  MyButton(
                    text: "Save",
                    onTap: () async {
                      await _handleAddRecurringTransaction();
                      if (mounted) Navigator.pop(context);
                    },
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }
}