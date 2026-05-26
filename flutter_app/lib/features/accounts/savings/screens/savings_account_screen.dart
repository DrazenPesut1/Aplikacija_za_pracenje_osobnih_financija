import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/savings/savings_account_controller.dart';
import 'package:app/features/accounts/savings/widgets/AddSavingsModal.dart';
import 'package:app/features/accounts/savings/widgets/DepositSavingsModal.dart';
import 'package:app/features/accounts/savings/widgets/MySavingsAccount.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class SavingsAccountScreen extends StatefulWidget {
  const SavingsAccountScreen({super.key});

  @override
  State<SavingsAccountScreen> createState() => _SavingsAccountScreenState();
}

class _SavingsAccountScreenState extends State<SavingsAccountScreen> {
  final _controller = SavingsController();
  final _financialAccountsController = FinancialAccountController();
  List<Map<String, dynamic>> _savingsAccounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavingsAccounts();
  }

  Future<void> _loadSavingsAccounts() async {
    try {
      final data = await _controller.getSavingsAccounts();
      if (!mounted) return;
      setState(() {
        _savingsAccounts = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading savings accounts: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _openAddModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AddSavingsAccountModal(
        onSuccess: () async {
          await _loadSavingsAccounts();
        },
      ),
    );
  }

  void _openDepositModal(String savingsId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DepositSavingsModal(
        savingsId: savingsId,
        onSuccess: () async {
          await _loadSavingsAccounts();
        },
      ),
    );
  }

  void _openDeletePicker(String savingsId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _DeleteSavingsModal(
        onConfirm: (accountId) async {
          Navigator.pop(context);
          try {
            await _controller.deleteSavingsAccount(
              savingsId: savingsId,
              accountId: accountId,
            );
            await _loadSavingsAccounts();
          } catch (e) {
            print('Error deleting savings account: $e');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddModal,
        backgroundColor: colors.surfaceContainer,
        child: Icon(Iconsax.money_add_copy, color: colors.onSurface),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _savingsAccounts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.wallet_money,
                    color: colors.onSurfaceVariant,
                    size: 48,
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    "No savings goals yet.",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 16.0,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(25, 20, 25, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final s = _savingsAccounts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: MySavingsAccount(
                          id: s["id"],
                          name: s["name"],
                          amountSaved: (s["amount_saved"] as num).toDouble(),
                          goalAmount: (s["goal"] as num).toDouble(),
                          onDeposit: () => _openDepositModal(s["id"]),
                          onDelete: () => _openDeletePicker(s["id"]),
                        ),
                      );
                    }, childCount: _savingsAccounts.length),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DeleteSavingsModal extends StatefulWidget {
  final Function(String accountId) onConfirm;

  const _DeleteSavingsModal({required this.onConfirm});

  @override
  State<_DeleteSavingsModal> createState() => _DeleteSavingsModalState();
}

class _DeleteSavingsModalState extends State<_DeleteSavingsModal> {
  final _financialAccountsController = FinancialAccountController();
  List<Map<String, dynamic>> _accounts = [];
  String? _selectedAccountId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await _financialAccountsController
          .getFinancialAccounts();
      setState(() {
        _accounts = accounts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading accounts: $e');
      setState(() => _isLoading = false);
    }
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
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "Return Balance To",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    "Your saved amount will be returned to the selected account.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 20),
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
                                      a["icon"],
                                    ),
                                    size: 18,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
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
                const SizedBox(height: 24),
                MyButton(
                  text: "Confirm Delete",
                  onTap: () async {
                    if (_selectedAccountId != null) {
                      await widget.onConfirm(_selectedAccountId!);
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
    );
  }
}
