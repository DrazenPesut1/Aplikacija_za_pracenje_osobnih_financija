// ignore_for_file: non_constant_identifier_names
import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

@RoutePage()
class TransferFundsScreen extends StatefulWidget {
  final Map<String, dynamic> fromAccount;
  final List<dynamic> allAccounts;

  const TransferFundsScreen({
    super.key,
    required this.fromAccount,
    required this.allAccounts,
  });

  @override
  State<TransferFundsScreen> createState() => _TransferFundsScreenState();
}

class _TransferFundsScreenState extends State<TransferFundsScreen> {
  String? _toAccountId;
  final _amountController = TextEditingController();
  final _financialAccountController = FinancialAccountController();
  bool _isLoading = false;

  Future<void> _handleTransferFunds({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
  }) async {
    await _financialAccountController.transferFunds(
      fromAccountId: widget.fromAccount["id"],
      toAccountId: _toAccountId!,
      amount: amount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final destinationAccounts = widget.allAccounts
        .where((account) => account["id"] != widget.fromAccount["id"])
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Transfer Funds",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.edgePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //* From Account (Read Only Display)
                Text(
                  "From Account",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: AppFont.font,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      FaIcon(
                        AppConverters.brandIconFromString(
                          widget.fromAccount["icon"],
                        ),
                        size: 18,
                        color: colors.onSurface,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.fromAccount["name"],
                        style: TextStyle(
                          fontFamily: AppFont.font,
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
          
                //* To Account Dropdown Selection
                Text(
                  "To Account",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: AppFont.font,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _toAccountId,
                  hint: Text(
                    "Select destination account",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                      fontSize: 14,
                    ),
                  ),
                  dropdownColor: colors.surfaceContainerHigh,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colors.surfaceContainerHigh,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colors.primary, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                  items: destinationAccounts.map<DropdownMenuItem<String>>((a) {
                    return DropdownMenuItem<String>(
                      value: a["id"],
                      child: Row(
                        children: [
                          FaIcon(
                            AppConverters.brandIconFromString(a["icon"]),
                            size: 18,
                            color: colors.onSurface,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            a["name"],
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _toAccountId = val),
                ),
                const SizedBox(height: 20),
          
                //* Amount Input Field
                Text(
                  "Amount",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: AppFont.font,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(color: colors.onSurface),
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
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: colors.primary, width: 2),
                    ),
                    prefixText: "€ ",
                    prefixStyle: TextStyle(color: colors.onSurface),
                  ),
                ),
                const SizedBox(height: 40),
          
                //* Execution Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () async {
                            if (_toAccountId == null) return;
                            final amount =
                                double.tryParse(_amountController.text) ?? 0.0;
                            if (amount <= 0) return;
          
                            setState(() => _isLoading = true);
          
                            try {
                              await _handleTransferFunds(fromAccountId: widget.fromAccount["id"], toAccountId: _toAccountId!, amount: amount);
          
                              if (context.mounted) {
                                context.router.pop(true);
                              }
                            } catch (e) {
                              debugPrint(e.toString());
                            } finally {
                              if (mounted) {
                                setState(() => _isLoading = false);
                              }
                            }
                          },
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            "Confirm Transfer",
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: colors.onSurface,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
