import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/savings/savings_account_controller.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app/core/app_converters.dart';
import 'package:flutter/material.dart';

class DepositSavingsModal extends StatefulWidget {
  final String savingsId;
  final VoidCallback onSuccess;

  const DepositSavingsModal({
    super.key,
    required this.savingsId,
    required this.onSuccess,
  });

  @override
  DepositSavingsModalState createState() => DepositSavingsModalState();
}

class DepositSavingsModalState extends State<DepositSavingsModal> {
  final _amountController = TextEditingController();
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
    _amountController.dispose();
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
      debugPrint('Error loading accounts: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDeposit() async {
    await _savingsController.depositToSavings(
      savingsId: widget.savingsId,
      accountId: _selectedAccountId!,
      amount: double.parse(_amountController.text),
    );
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 15,
      ),
      child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "Deposit to Savings",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppFont.font,
                        color: colors.onSurface
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text("Amount", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: AppFont.font,
                        color: colors.onSurface)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "0.00",
                      hintStyle: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, fontFamily: AppFont.font,
                        color: colors.onSurface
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

                  Text("From Account", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: AppFont.font,
                        color: colors.onSurface)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: colors.surfaceContainer,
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
                                color: Theme.of(context).colorScheme.onSurface,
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
                    text: "Deposit",
                    onTap: () async {
                      await _handleDeposit();
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
    );
  }
}