import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/core/widgets/my_button.dart';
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
  @override
  Widget build(BuildContext context) {
    DateTime rawDate = DateTime.parse(widget.data["date"]);

    DateTime localDate = rawDate.toLocal();

    String formattedDate = DateFormat('MMMM dd yyyy').format(localDate);
    String formattedTime = DateFormat(
      'hh:mm a',
    ).format(localDate); // e.g., 02:30

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.router.pop();
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 24,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          "Details",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(25.0, 12.0, 25.0, 0.0),
        child: Container(
          height: 350, // Increased slightly for breathing room
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surface, // Use a solid surface color
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.2), // Softer border
              width: 2,
            ),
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
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Date & Time Section (Small and subtle)
                  Text(
                    formattedDate,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  // Time Section (Now below the date)
                  Text(
                    formattedTime,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),
        
                  // Category & Account
                  Row(
                    children: [
                      // Left side: Category
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              AppConverters.categoryIconFromString(
                                widget.data["category_icon"],
                              ),
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "${widget.data["category_name"]}", // Aligns text TO the dot
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
        
                      // The Center: The Dot
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                        ),
                        child: Text(
                          "•",
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
        
                      // Right side: Account
                      Expanded(
                        child: Text(
                          "${widget.data["account_name"]}",
                          textAlign: TextAlign
                              .start, // Aligns text AWAY from the dot
                          overflow: TextOverflow
                              .ellipsis, // Prevents long names from breaking the layout
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
        
                  const Spacer(),
        
                  // Amount
                  Text(
                    widget.data["category_type"] == "expense"
                        ? "- ${AppFormatters.currency(widget.data["amount"])}"
                        : "+ ${AppFormatters.currency(widget.data["amount"])}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: widget.data["category_type"] == "expense"
                          ? IndicatorColors.negativeFlowColor
                          : IndicatorColors.positiveFlowColor,
                    ),
                  ),
        
                  const Spacer(),
        
                  // Description
                  (widget.data["description"] != null &&
                          widget.data["description"].isNotEmpty)
                      ? Container(
                          width: double.maxFinite,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${widget.data["description"]}",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontFamily: AppFont.font,
                            ),
                          ),
                        )
                      : Container(
                          width: double.maxFinite,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "No transaction description",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontFamily: AppFont.font,
                            ),
                          ),
                        ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    color: Colors.blue.shade300,
                  ),
                  child: Center(
                    child: Icon(
                      Iconsax.edit,
                      size: 24,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
