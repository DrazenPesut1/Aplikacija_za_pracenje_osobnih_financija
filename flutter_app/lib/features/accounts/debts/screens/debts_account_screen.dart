import 'package:app/core/app_font.dart';
import 'package:app/features/accounts/debts/debts_account_controller.dart';
import 'package:app/features/accounts/debts/widgets/AddDebtModal.dart';
import 'package:app/features/accounts/debts/widgets/MyDebtAccount.dart';
import 'package:app/features/accounts/debts/widgets/PayDebtModal.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class DebtsAccountScreen extends StatefulWidget {
  const DebtsAccountScreen({super.key});

  @override
  State<DebtsAccountScreen> createState() => _DebtsAccountScreenState();
}

class _DebtsAccountScreenState extends State<DebtsAccountScreen> {
  final _controller = DebtController();
  List<Map<String, dynamic>> _debts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDebts();
  }

  Future<void> _loadDebts() async {
    try {
      final data = await _controller.getDebts();
      if (!mounted) return;
      setState(() {
        _debts = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading debts: $e');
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
      builder: (context) => AddDebtModal(
        onSuccess: () {
          _loadDebts();
        },
      ),
    );
  }

  void _openPayModal(String debtId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => PayDebtModal(
        debtId: debtId,
        onSuccess: () {
          _loadDebts();
        },
      ),
    );
  }

  Future<void> _handleDelete(String debtId) async {
    try {
      await _controller.deleteDebt(debtId);
      await _loadDebts();
    } catch (e) {
      print('Error deleting debt: $e');
    }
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
          : _debts.isEmpty
          ? Center(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.wallet_money,
                    color: colors.onSurfaceVariant,
                    size: 48,
                  ),
                  const SizedBox(height: 5.0),
                  Text(
                    "No debts added yet.",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 16.0,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),)
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(25, 20, 25, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final d = _debts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: MyDebtAccount(
                          id: d["id"],
                          name: d["name"],
                          paidOff: (d["paid_off"] as num).toDouble(),
                          amount: (d["amount"] as num).toDouble(),
                          onPay: () => _openPayModal(d["id"]),
                          onDelete: () => _handleDelete(d["id"]),
                        ),
                      );
                    }, childCount: _debts.length),
                  ),
                ),
              ],
            ),
    );
  }
}
