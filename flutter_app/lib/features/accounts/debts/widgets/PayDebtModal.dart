import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/debts/debts_account_controller.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class PayDebtModal extends StatefulWidget {
  final String debtId;
  final VoidCallback onSuccess;

  const PayDebtModal({super.key, required this.debtId, required this.onSuccess});

  @override
  PayDebtModalState createState() => PayDebtModalState();
}

class PayDebtModalState extends State<PayDebtModal> {
  final _amountController = TextEditingController();
  String? _selectedAccountId;

  final _debtController = DebtController();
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

  Future<void> _handlePay() async {
    await _debtController.payDebt(
      debtId: widget.debtId,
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
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      "Make a Payment",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: AppFont.font, color: colors.onSurface),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text("Amount", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: AppFont.font, color: colors.onSurface)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "0.00",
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
                  Text("From Account", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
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
                    text: "Pay",
                    onTap: () async {
                      await _handlePay();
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