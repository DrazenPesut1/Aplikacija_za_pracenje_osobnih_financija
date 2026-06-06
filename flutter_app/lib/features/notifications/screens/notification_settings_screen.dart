import 'package:app/features/notifications/widgets/MyNotificationCard.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';

@RoutePage()
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _globalAlertsEnabled = true;
  bool _categoryAlertsEnabled = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // 👇 READ INDEPENDENT PERSISTED KEYS FROM DISK
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        // 'budget_alerts_enabled' maps to the macro-layer global monthly budget
        _globalAlertsEnabled = prefs.getBool('budget_alerts_enabled') ?? true;
        // 'category_alerts_enabled' maps to the micro-layer category budgets
        _categoryAlertsEnabled =
            prefs.getBool('category_alerts_enabled') ?? true;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("⚠️ Failed to load notification preferences: $e");
      setState(() => _isLoading = false);
    }
  }

  // 👇 SAVE GLOBAL LIMIT PREFERENCE CHANGES
  Future<void> _updateGlobalPreference(bool newValue) async {
    setState(() => _globalAlertsEnabled = newValue);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('budget_alerts_enabled', newValue);
    } catch (e) {
      debugPrint("⚠️ Failed to save global budget preference: $e");
    }
  }

  // 👇 SAVE CATEGORY LIMIT PREFERENCE CHANGES
  Future<void> _updateCategoryPreference(bool newValue) async {
    setState(() => _categoryAlertsEnabled = newValue);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('category_alerts_enabled', newValue);
    } catch (e) {
      debugPrint("⚠️ Failed to save category budget preference: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          onPressed: () {
            context.router.pop();
          },
          icon: Icon(Icons.arrow_back, size: 24, color: colors.onSurface),
        ),
        title: Text(
          "Notification Settings",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
                  children: [
                    const SizedBox(height: 16.0),
              
                    MyNotificationCard(
                      title: "Total Monthly Budget",
                      body:
                          "Receive a high-priority system alert when your combined monthly spending crosses 90% of your total budget ceiling.",
                      value: _globalAlertsEnabled,
                      onChanged: _updateGlobalPreference,
                    ),
              
                    const SizedBox(height: 16.0),
              
                    MyNotificationCard(
                      title: "Individual Categories",
                      body: "Receive a target alert when an explicit lifestyle category (ex. Groceries, Transport...) runs through 90% of its budget limit.",
                      value: _categoryAlertsEnabled,
                      onChanged: _updateCategoryPreference,
                    ),
                  ],
                ),
            ),
          ),
    );
  }
}
