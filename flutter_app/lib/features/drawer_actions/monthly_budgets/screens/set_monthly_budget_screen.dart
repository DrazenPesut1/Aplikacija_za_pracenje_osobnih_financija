import 'package:app/core/app_font.dart';
import 'package:app/features/drawer_actions/monthly_budgets/budgets_controller.dart';
import 'package:app/features/drawer_actions/widgets/MyDrawerButton.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class SetMonthlyBudgetScreen extends StatefulWidget {
  final VoidCallback onBudgetChanged;

  const SetMonthlyBudgetScreen({super.key, required this.onBudgetChanged});

  @override
  SetMonthlyBudgetScreenState createState() => SetMonthlyBudgetScreenState();
}

class SetMonthlyBudgetScreenState extends State<SetMonthlyBudgetScreen> {
  final _budgetsController = BudgetsController();
  final _budgetAmountController = TextEditingController();
  bool _isSaving = false;

  Future<bool?> _showSetBudgetDialog(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final currentMonth = monthNames[now.month - 1];
    final currentYear = now.year;

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surfaceContainer,
        title: Center(
          child: Text(
            "$currentMonth $currentYear",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Set your monthly budget",
              style: TextStyle(
                fontFamily: AppFont.font,
                fontSize: 14.0,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budgetAmountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "0.00",
                prefixText: "€ ",
                filled: true,
                fillColor: colors.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancel", style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 16.0,
              color: colors.onSurface
            ),),
          ),
          ElevatedButton(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll<Color>(colors.primary),
            ),
            onPressed: _isSaving
                ? null
                : () async {
                    var budget = double.tryParse(_budgetAmountController.text);

                    budget ??= 0.0;

                    setState(() => _isSaving = true);

                    try {
                      await _handleSetMonthlyBudget(limit: budget, month: now);

                      if (context.mounted) {
                        Navigator.pop(context, true);
                      }
                    } catch (e) {
                      setState(() => _isSaving = false);
                    }
                  },
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text("Set Budget", style: TextStyle(
              fontFamily: AppFont.font,
              fontSize: 16.0,
              color: colors.onSurface
            ),)
          ),
        ],
      ),
    );
  }

  Future<void> _handleSetMonthlyBudget({
    required double limit,
    required DateTime month,
  }) async {
    await _budgetsController.addMonthlyBudget(limit: limit, month: month);
  }

  @override
  Widget build(BuildContext context) {
    return MyDrawerButton(
      label: "Set Monthly Budget",
      icon: Iconsax.wallet_3,
      onTap: () async {
        final bool? didUpdate = await _showSetBudgetDialog(context);

        if (didUpdate == true) {
          widget.onBudgetChanged();
        }
      },
    );
  }
}
