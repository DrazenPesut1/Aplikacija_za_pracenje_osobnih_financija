import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_themes.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class CategoryDetails extends StatefulWidget {
  final Map<String, dynamic> data;

  const CategoryDetails({super.key, required this.data});

  @override
  CategoryDetailsState createState() => CategoryDetailsState();
}

class CategoryDetailsState extends State<CategoryDetails> {
  @override
  Widget build(BuildContext context) {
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
        child: Column(
          children: [
            Container(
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
                    
                    children: [
                      Container(
                        height: 55,
                        width: 55,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          color: Colors.grey.shade300
                        ),
                        child: Center(
                          child: Icon(
                            AppConverters.categoryIconFromString(
                              widget.data["icon"],
                            ),
                            size: 28,
                            color: Theme.of(context).colorScheme.primary,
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
                        ),
                      ),
                      const Spacer(),

                      // Amount

                      // Description
                      if (widget.data["name"] != null &&
                          widget.data["name"].isNotEmpty)
                        Container(
                          width: double.maxFinite,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "${widget.data["name"]}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontStyle: FontStyle.italic),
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
            SizedBox(height: 20),
            Container(
              height: 100, // Increased slightly for breathing room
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
            ),
          ],
        ),
      ),
    );
  }
}
