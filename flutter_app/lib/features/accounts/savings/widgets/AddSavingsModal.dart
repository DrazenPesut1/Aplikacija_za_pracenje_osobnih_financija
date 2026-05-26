import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/savings/savings_account_controller.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app/core/app_converters.dart';
import 'package:flutter/material.dart';

class AddSavingsAccountModal extends StatefulWidget {
  final VoidCallback onSuccess;

  const AddSavingsAccountModal({super.key, required this.onSuccess});

  @override
  AddSavingsAccountModalState createState() => AddSavingsAccountModalState();
}

class AddSavingsAccountModalState extends State<AddSavingsAccountModal> {
  final _nameController = TextEditingController();
  final _goalController = TextEditingController();
  final _initialAmountController = TextEditingController();
  String? _selectedAccountId;

  final _savingsController = SavingsController();
  final _financialAccountsController = FinancialAccountController();

  List<Map<String, dynamic>> _accounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    _initialAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await _financialAccountsController.getFinancialAccounts();
      setState(() {
        _accounts = accounts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading accounts: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCreate() async {
    final initialAmount = double.tryParse(_initialAmountController.text) ?? 0.0;

    await _savingsController.createSavingsAccount(
      name: _nameController.text,
      goal: double.parse(_goalController.text),
      initialAmount: initialAmount,
      accountId: initialAmount > 0 ? _selectedAccountId : null,
    );

    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.edgePadding,
        right: AppSizes.edgePadding,
        top: AppSizes.edgePadding,
        bottom: MediaQuery.of(context).viewInsets.bottom + 15,
      ),
      child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "New Savings Goal",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text("Name", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: "e.g. New Laptop",
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text("Goal Amount", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _goalController,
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

                  Text("Initial Amount (optional)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _initialAmountController,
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

                  Text("Account (required if initial amount > 0)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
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
                        items: _accounts.map((a) => DropdownMenuItem<String>(
                          value: a["id"],
                          child: Row(
                            children: [
                              FaIcon(
                                AppConverters.brandIconFromString(a["icon"]),
                                size: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(a["name"]),
                            ],
                          ),
                        )).toList(),
                        onChanged: (value) => setState(() => _selectedAccountId = value),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  MyButton(
                    text: "Create",
                    onTap: () async {
                      await _handleCreate();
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