import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/core/widgets/my_action_button.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:app/features/transactions/widgets/AddTransactionModal.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

@RoutePage()
class TransactionDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const TransactionDetailsScreen({super.key, required this.data});

  @override
  TransactionDetailsScreenState createState() =>
      TransactionDetailsScreenState();
}

class TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  final _transactionsController = TransactionsController();

  Future<void> _handleDuplicateTransaction() async {
    await _transactionsController.addTransaction(
      amount: widget.data["amount"],
      description: "blabla",
      date: DateTime.now(),
      categoryId: widget.data["category_id"],
      accountId: widget.data["account_id"],
    );

    if (mounted) {
      context.router.maybePop(true);
    }
  }

  Future<void> _handleDeleteTransaction() async {
    await _transactionsController.deleteTransaction(id: widget.data["id"]);

    if (context.mounted) {
      context.router.maybePop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    DateTime rawDate = DateTime.parse(widget.data["date"]);

    DateTime localDate = rawDate.toLocal();

    String formattedDate = DateFormat('MMMM dd yyyy').format(localDate);
    String formattedTime = DateFormat('hh:mm a').format(localDate);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          onPressed: () {
            context.router.pop();
          },
          icon: Icon(Icons.arrow_back, size: 24.0, color: colors.onSurface),
        ),
        title: Text(
          "Details",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
            child: Column(
              children: [
                const SizedBox(height: 16.0),
                Container(
                  height: 350,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        formattedDate,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        formattedTime,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Category & Account
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(
                                  AppConverters.categoryIconFromString(
                                    widget.data["category_icon"],
                                  ),
                                  size: 20.0,
                                ),
                                const SizedBox(width: 6.0),
                                Text(
                                  "${widget.data["category_name"]}", // Aligns text TO the dot
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.bold,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
          
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              "•",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
          
                          // Right side: Account
                          Expanded(
                            child: Text(
                              "${widget.data["account_name"]}",
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
          
                      const Spacer(),
          
                      Text(
                        widget.data["category_type"] == "expense"
                            ? "- ${AppFormatters.currency(widget.data["amount"])}"
                            : "+ ${AppFormatters.currency(widget.data["amount"])}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: widget.data["category_type"] == "expense"
                              ? IndicatorColors.negativeFlowColor
                              : IndicatorColors.positiveFlowColor,
                        ),
                      ),
          
                      const Spacer(),
          
                      //* Transaction description (Optional)
                      (widget.data["description"] != null &&
                              widget.data["description"].isNotEmpty)
                          ? Container(
                              width: double.maxFinite,
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(16.0),
                              ),
                              child: Text(
                                "${widget.data["description"]}",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontFamily: AppFont.font,
                                  fontSize: 14.0,
                                  color: colors.onSurface,
                                ),
                              ),
                            )
                          : Container(
                              width: double.maxFinite,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "No transaction description",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontStyle: FontStyle.italic,
                                  fontFamily: AppFont.font,
                                  fontSize: 14.0,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
          
                const SizedBox(height: 16.0),
          
                //* Action Buttons
                Container(
                  height: 130,
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(
                      24.0,
                    ), // More modern rounded corners
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MyActionButton(
                        onTap: () => {},
                        icon: Iconsax.attach_square,
                        label: "Attach",
                        color: Colors.blue.shade600,
                      ),
                      MyActionButton(
                        onTap: () async {
                          await _handleDuplicateTransaction();
                        },
                        icon: Iconsax.copy,
                        label: "Duplicate",
                        color: Colors.amber.shade600,
                      ),
                      MyActionButton(
                        onTap: () async {
                          await _handleDeleteTransaction();
                        },
                        icon: Iconsax.trash,
                        label: "Delete",
                        color: Colors.red.shade600,
                      ),
                    ],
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
