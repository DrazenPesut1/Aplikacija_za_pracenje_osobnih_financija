// ignore_for_file: non_constant_identifier_names

import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/core/widgets/MyDateDetails.dart';
import 'package:app/core/widgets/my_action_button.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/features/drawer_actions/monthly_budgets/budgets_controller.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:app/features/transactions/widgets/CalendarModal.dart';
import 'package:app/features/transactions/widgets/MyTransaction.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

@RoutePage()
// ignore: must_be_immutable
class CategoryDetailsScreen extends StatefulWidget {
  Map<String, dynamic> data;

  CategoryDetailsScreen({super.key, required this.data});

  @override
  CategoryDetailsScreenState createState() => CategoryDetailsScreenState();
}

class CategoryDetailsScreenState extends State<CategoryDetailsScreen> {
  final _budgetsController = BudgetsController();
  final _categoriesController = CategoriesController();
  final _transactionsController = TransactionsController();

  final _budgetAmountController = TextEditingController();
  bool _isSaving = false; //SetBudget Button
  bool _isSyncing = true; //Fetching Categories

  TransactionPeriod _selectedPeriod = TransactionPeriod.month;
  List<DateTime> _selectedRange = [];

  List<Map<String, dynamic>> _transactions = [];
  double totalAmount = 0.0;
  bool _isLoading = false;
  bool didUpdate = false;

  Future<void> _handleSetMonthlyCategoryBudget({
    required String id,
    required double limit,
  }) async {
    await _budgetsController.addCategoryBudget(categoryId: id, limit: limit);
  }

  Future<void> _handleGetCategory({required String id}) async {
    setState(() => _isSyncing = true);
    try {
      final newData = await _categoriesController.getCategory(id);
      setState(() {
        widget.data = newData;
        _isSyncing = false;
      });
    } catch (e) {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _handleUpdateCategory({
    required String id,
    required String name,
    required String icon,
  }) async {
    await _categoriesController.updateCategory(id: id, name: name, icon: icon);
  }

  Future<void> _handleDeleteCategory({required String id}) async {
    await _categoriesController.deleteCategory(id: id);

    if (context.mounted) {
      context.router.maybePop(true);
    }
  }

  Future<void> _showEditCategoryDialog(BuildContext context) async {
    final nameController = TextEditingController();
    IconData selectedIcon = AppConverters.categoryIconFromString(
      widget.data["icon"],
    );
    final colors = Theme.of(context).colorScheme;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: colors.surfaceContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                "Edit ${widget.data["name"]}",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Name",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: widget.data["name"],
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontFamily: AppFont.font,
                        color: colors.onSurfaceVariant,
                      ),
                      filled: true,
                      fillColor: colors.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    "Icon",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: AppFont.font,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                          Iconsax.coffee,
                          Iconsax.car,
                          Iconsax.health,
                          Iconsax.bill,
                          Iconsax.shopping_cart,
                          Iconsax.game,
                          Iconsax.bag,
                          Iconsax.people,
                          Iconsax.pet,
                        ].map((icon) {
                          final isSelected = selectedIcon == icon;
                          return GestureDetector(
                            onTap: () =>
                                setDialogState(() => selectedIcon = icon),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.primary
                                    : colors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Icon(
                                  icon,
                                  size: 20,
                                  color: isSelected
                                      ? colors.onSurface
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => context.router.pop(context),
                  child: Text(
                    "Cancel",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await _handleUpdateCategory(
                      id: widget.data["id"],
                      name: nameController.text.trim(),
                      icon: AppConverters.categoryIconToString(selectedIcon),
                    );

                    setState(() => didUpdate = true);

                    if (context.mounted) {
                      context.router.pop(context);
                      await _handleGetCategory(id: widget.data["id"]);
                    }
                  },
                  child: Text(
                    "Save",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleGetTransactions({
    required DateTime start_date,
    required DateTime end_date,
    String? category_id,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _transactionsController.getTransactionsByCategory(
        startDate: start_date,
        endDate: end_date,
        categoryId: category_id,
      );

      if (mounted) {
        setState(() {
          _transactions = response;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteTransaction({required String id}) async {
    await _transactionsController.deleteTransaction(id: id);
  }

  Future<void> _showCalendarModal(BuildContext context) async {
    final Map<String, dynamic>?
    result = await showGeneralDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      barrierLabel: "DateFilterModal",
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: const Offset(0, 0),
          ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              elevation: 8,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
              clipBehavior: Clip.antiAlias,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + kToolbarHeight,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: CalendarModal(
                  initialPeriod: _selectedPeriod,
                  initialRange: _selectedRange,
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedPeriod = result['period'];
        _selectedRange = result['range'];
      });

      await _handleGetTransactions(
        start_date: _selectedRange[0],
        end_date: _selectedRange[1],
        category_id: widget.data["id"],
      );

      _handleGetCategoryAmountSummary(
        start_date: _selectedRange[0],
        end_date: _selectedRange[1],
        categoryId: widget.data["id"],
      );
    }
  }

  String _getFormattedRange() {
    String start = AppFormatters.date(_selectedRange[0]);

    if (_selectedRange.length > 1) {
      String end = AppFormatters.date(_selectedRange[1]);
      return "$start - $end";
    }

    return "$start - $start";
  }

  //* Filter Previous Date
  Future<void> _filterRangePrevious() async {
    if (_isLoading) return;

    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.yesterday;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 8)),
          _selectedRange[1].subtract(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month - 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year - 1, 1, 1),
          DateTime(_selectedRange[0].year - 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan =
            _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);

        _selectedRange = [
          _selectedRange[0].subtract(offset),
          _selectedRange[1].subtract(offset),
        ];
      }
    });

    await _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      category_id: widget.data["id"],
    );

    _handleGetCategoryAmountSummary(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      categoryId: widget.data["id"],
    );
  }

  //* Filter Next Date
  Future<void> _filterRangeNext() async {
    if (_isLoading) return;

    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.today;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 8)),
          _selectedRange[1].add(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 2, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year + 1, 1, 1),
          DateTime(_selectedRange[0].year + 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan =
            _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);

        _selectedRange = [
          _selectedRange[0].add(offset),
          _selectedRange[1].add(offset),
        ];
      }
    });

    await _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      category_id: widget.data["id"],
    );

    _handleGetCategoryAmountSummary(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      categoryId: widget.data["id"],
    );
  }

  Future<void> _handleGetCategoryAmountSummary({
    required String categoryId,
    required DateTime start_date,
    required DateTime end_date,
  }) async {
    final data = await _categoriesController.getCategoryAmountSummary(
      startDate: _selectedRange[0],
      endDate: _selectedRange[1],
      categoryId: categoryId,
    );

    setState(() {
      totalAmount = data["total_amount"].toDouble();
    });
  }

  bool _isDifferentDay(DateTime current, String otherDateStr) {
    final other = DateTime.parse(otherDateStr).toLocal();
    return current.year != other.year ||
        current.month != other.month ||
        current.day != other.day;
  }

  Future<bool?> _showSetBudgetDialog(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "${widget.data["name"]} Budget",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFont.font,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: colors.onSurface,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Set your monthly ${widget.data["name"]} budget",
              style: TextStyle(
                fontFamily: AppFont.font,
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budgetAmountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "0.00",
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontFamily: AppFont.font,
                  color: colors.onSurfaceVariant,
                ),
                prefixText: "€ ",
                filled: true,
                fillColor: colors.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(
                fontFamily: AppFont.font,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _isSaving
                ? null
                : () async {
                    var budget = double.tryParse(_budgetAmountController.text);
                    budget ??= 0.0;
                    setState(() => _isSaving = true);
                    try {
                      await _handleSetMonthlyCategoryBudget(
                        id: widget.data["id"],
                        limit: budget,
                      );
                      if (context.mounted) Navigator.pop(context);
                    } catch (e) {
                      setState(() => _isSaving = false);
                    }
                  },
            child: _isSaving
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onSurface,
                    ),
                  )
                : Text(
                    "Set Budget",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedRange = [DateTime(now.year, now.month, 1), now];

    _handleGetCategory(id: widget.data["id"]);
    _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      category_id: widget.data["id"],
    );
    _handleGetCategoryAmountSummary(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
      categoryId: widget.data["id"],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double budget = (widget.data["budget"] ?? 0.0).toDouble();
    final double spent = (widget.data["total_spent"] ?? 0.0).toDouble();

    double percentage = 0.0;

    if (budget > 0.0) {
      percentage = (spent / budget).clamp(0.0, 1.0);
    }

    int textPercentage = (percentage * 100).round();

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.router.maybePop(didUpdate);
          },
          icon: Icon(
            Icons.arrow_back,
            size: 24,
            color: Theme.of(context).colorScheme.onSurface,
          ),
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
        actions: [
          IconButton(
            onPressed: () => _showCalendarModal(context),
            icon: Icon(
              Iconsax.calendar,
              color: Theme.of(context).colorScheme.onSurface,
              size: 24,
            ),
            padding: const EdgeInsets.only(right: 15.0),
          ),
        ],

        //* Time Filter
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.edgePadding,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _filterRangePrevious,
                  icon: Icon(Iconsax.arrow_left_3),
                  iconSize: 20,
                ),
                Text(
                  _getFormattedRange(),
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _filterRangeNext,
                  icon: Icon(Iconsax.arrow_right_2),
                  iconSize: 20,
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomScrollView(
            slivers: [
              //* Sliver 1 - Header and Budget
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(25.0, 12.0, 25.0, 0.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Container(
                        height: 300,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(24.0),
                        ),
                        child: Column(
                          children: [
                            Container(
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(50.0),
                                color: colors.surfaceContainerHigh,
                              ),
                              child: Center(
                                child: Icon(
                                  AppConverters.categoryIconFromString(
                                    widget.data["icon"],
                                  ),
                                  size: 24,
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5.0),
                            Text(
                              widget.data["name"],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppFont.font,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const Spacer(),
          
                            //* Amount
                            Text(
                              widget.data["category_type"] == "expense"
                                  ? "- ${AppFormatters.currency(totalAmount)}"
                                  : "+ ${AppFormatters.currency(totalAmount)}",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                color: widget.data["category_type"] == "expense"
                                    ? IndicatorColors.negativeFlowColor
                                    : IndicatorColors.positiveFlowColor,
                              ),
                            ),
          
                            Spacer(),
          
                            //* Category Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                MyActionButton(
                                  onTap: () async {
                                    await _showEditCategoryDialog(context);
                                  },
                                  icon: Iconsax.edit,
                                  label: "Edit",
                                  color: Colors.blue.shade600,
                                ),
                                MyActionButton(
                                  onTap: () async {
                                    await _handleDeleteCategory(
                                      id: widget.data["id"],
                                    );
                                  },
                                  icon: Iconsax.trash,
                                  label: "Delete",
                                  color: Colors.red.shade600,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
          
                      const SizedBox(height: 16.0),
          
                      //* Category Budget Container
                      if (widget.data["category_type"] == "expense")
                        Container(
                          height: 100,
                          padding: const EdgeInsets.all(15.0),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainer,
                            borderRadius: BorderRadius.circular(24.0),
                          ),
                          child: _isSyncing
                              ? const Center(child: CircularProgressIndicator())
                              : widget.data["budget"] == 0 ||
                                    widget.data["budget"] == null
                              ? MyButton(
                                  text: "Set Budget",
                                  onTap: () async {
                                    await _showSetBudgetDialog(context);
                                    await _handleGetCategory(id: widget.data["id"]);
                                  },
                                )
                              : Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${widget.data["name"]} Budget",
                                          style: TextStyle(
                                            fontFamily: AppFont.font,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: colors.onSurface,
                                          ),
                                        ),
                                        Text(
                                          "${widget.data["total_spent"]} / ${widget.data["budget"]}",
                                          style: TextStyle(
                                            fontFamily: AppFont.font,
                                            fontSize: 14,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12.0),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: LinearPercentIndicator(
                                            animation: true,
                                            lineHeight: 30.0,
                                            animationDuration: 800,
                                            percent: percentage,
                                            barRadius: const Radius.circular(10.0),
                                            progressColor: Colors.blue.shade600,
                                            backgroundColor:
                                                colors.surfaceContainerHigh,
                                            padding: EdgeInsets.zero,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 10.0,
                                          ),
                                          child: Text(
                                            "$textPercentage%",
                                            style: TextStyle(
                                              fontFamily: AppFont.font,
                                              fontSize: 14,
                                              color: colors.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                        ),
          
                      const SizedBox(height: 16.0),
                    ],
                  ),
                ),
              ),
          
              //* Sliver 2 - Transactions Header
              SliverPadding(
                padding: EdgeInsetsGeometry.symmetric(
                  horizontal: AppSizes.edgePadding,
                ),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverHeaderDelegate(
                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: Column(
                        children: [
                          SizedBox(height: 10.0),
          
                          //* Category Transaction History
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Transaction History",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "View All",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          
              _isLoading
                  ? const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _transactions.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          "No transactions",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 14.0,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSizes.edgePadding,
                      ),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final transaction = _transactions[index];
                          final currentDateTime = DateTime.parse(
                            transaction["date"],
                          ).toLocal();
          
                          //* MyDateDetails header logic
                          bool showDateHeader = false;
                          int transactionsCount = 0;
          
                          if (index == 0 ||
                              _isDifferentDay(
                                currentDateTime,
                                _transactions[index - 1]["date"],
                              )) {
                            showDateHeader = true;
          
                            for (int i = index; i < _transactions.length; i++) {
                              DateTime.parse(_transactions[i]["date"]).toLocal();
                              if (!_isDifferentDay(
                                currentDateTime,
                                _transactions[i]["date"],
                              )) {
                                transactionsCount++;
                              } else {
                                break;
                              }
                            }
                          }
          
                          return Column(
                            children: [
                              if (showDateHeader) ...[
                                const SizedBox(height: 10),
                                MyDateDetails(
                                  date: currentDateTime,
                                  transactionCount: transactionsCount,
                                ),
                                const SizedBox(height: 15),
                              ],
          
                              Slidable(
                                endActionPane: ActionPane(
                                  motion: const ScrollMotion(),
                                  children: [
                                    SlidableAction(
                                      onPressed: (_) {
                                        context.router.push(
                                          TransactionDetailsRoute(
                                            data: transaction,
                                          ),
                                        );
                                      },
                                      backgroundColor: Colors.green.shade600,
                                      foregroundColor: Colors.white,
                                      icon: Iconsax.more,
                                      label: 'Details',
                                      borderRadius: BorderRadius.circular(16.0),
                                    ),
                                    SlidableAction(
                                      onPressed: (_) async {
                                        await _handleDeleteTransaction(
                                          id: transaction["id"],
                                        );
                                        setState(() {
                                          _transactions.removeAt(index);
                                        });
                                      },
                                      backgroundColor: Colors.red.shade600,
                                      foregroundColor: Colors.white,
                                      icon: Iconsax.trash,
                                      label: 'Delete',
                                      borderRadius: BorderRadius.circular(16.0),
                                    ),
                                  ],
                                ),
                                child: MyTransaction(
                                  amount: transaction["amount"],
                                  date: transaction["date"].split("T")[0],
                                  time: transaction["date"]
                                      .split("T")[1]
                                      .substring(0, 5),
                                  categoryName: transaction["category_name"],
                                  categoryType: transaction["category_type"],
                                  categoryIcon:
                                      AppConverters.categoryIconFromString(
                                        transaction["category_icon"],
                                      ),
                                  accountName: transaction["account_name"],
                                ),
                              ),
          
                              //* Spacing between items
                              if (index != _transactions.length - 1)
                                const SizedBox(height: 12),
                            ],
                          );
                        }, childCount: _transactions.length),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverHeaderDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  double get maxExtent => 40.0;

  @override
  double get minExtent => 40.0;

  @override
  bool shouldRebuild(covariant _SliverHeaderDelegate oldDelegate) {
    return false;
  }
}
