import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/features/drawer_actions/recurring_transactions/recurring_transactions_controller.dart';
import 'package:app/features/drawer_actions/recurring_transactions/widgets/AddRecurringTransactionModal.dart';
import 'package:app/features/drawer_actions/recurring_transactions/widgets/MyRecurringTransaction.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class RecurringTransactionsScreen extends StatefulWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  State<RecurringTransactionsScreen> createState() =>
      RecurringTransactionsScreenState();
}

class RecurringTransactionsScreenState
    extends State<RecurringTransactionsScreen> {
  final _recurring_transactions_controller = RecurringTransactionsController();
  List<Map<String, dynamic>> _recurringTransactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecurringTransactions();
  }

  Future<void> _loadRecurringTransactions() async {
    try {
      await _recurring_transactions_controller.processRecurringTransactions();
      final data = await _recurring_transactions_controller
          .getRecurringTransactions();
      setState(() {
        _recurringTransactions = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading recurring transactions: $e');
      setState(() => _isLoading = false);
    }
  }

  void _openAddModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddRecurringTransactionModal(),
    ).then((_) => _loadRecurringTransactions());
  }

  Future<void> _handleToggle(String id) async {
    try {
      await _recurring_transactions_controller.toggleRecurringTransaction(id);
      await _loadRecurringTransactions();
    } catch (e) {
      print('Error toggling recurring transaction: $e');
    }
  }

  // add delete method
  Future<void> _handleDeleteRecurringTransaction(String id) async {
    try {
      await _recurring_transactions_controller.deleteRecurringTransaction(id);
      await _loadRecurringTransactions();
    } catch (e) {
      print('Error deleting recurring transaction: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          onPressed: () => context.router.pop(),
          icon: Icon(
            Icons.arrow_back,
            size: 24,
            color: colors.onSurface,
          ),
        ),
        title: Text("Recurring Transactions", style: 
        TextStyle(
          fontFamily: AppFont.font,
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
          color: colors.onSurface
        ),),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddModal,
        backgroundColor: colors.surfaceContainer,
        child: Icon(Iconsax.add_square_copy, color: colors.onSurface),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recurringTransactions.isEmpty
          ? Center(child: Text("No recurring transactions yet.", style: 
          TextStyle(
            fontFamily: AppFont.font,
            fontSize: 14.0,
            color: colors.onSurfaceVariant
        ),),)
          : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(30.0, 20.0, 30.0, 100.0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final rt = _recurringTransactions[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15.0),
                            child: Slidable(
                              endActionPane: ActionPane(
                                motion: const DrawerMotion(),
                                extentRatio: 0.25,
                                children: [
                                  SlidableAction(
                                    onPressed: (_) => _handleDeleteRecurringTransaction(rt["id"]),
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    icon: Icons.delete,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ],
                              ),
                              child: MyRecurringTransaction(
                                id: rt["id"],
                                description: rt["description"],
                                frequency: rt["frequency"],
                                categoryName: rt["category_name"],
                                categoryType: rt["category_type"],
                                accountName: rt["account_name"],
                                amount: rt["amount"],
                                lastPayment: rt["last_processed"] != null
                                    ? DateTime.parse(rt["last_processed"])
                                    : null,
                                nextPayment: DateTime.parse(rt["next_due_date"]),
                                isActive: rt["is_active"],
                                onToggle: () => _handleToggle(rt["id"]),
                              ),
                            ),
                          );
                        }, childCount: _recurringTransactions.length),
                      ),
                    ),
                  ],
                ),
            ),
          ),
    );
  }
}
