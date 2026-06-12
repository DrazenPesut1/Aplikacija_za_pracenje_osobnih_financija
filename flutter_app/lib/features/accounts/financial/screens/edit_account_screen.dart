import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCard.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCash.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class EditAccountScreen extends StatefulWidget {
  final Map<String, dynamic> account;

  const EditAccountScreen({super.key, required this.account});

  @override
  EditAccountScreenState createState() => EditAccountScreenState();
}

class EditAccountScreenState extends State<EditAccountScreen> {
  String _selected = "card";
  final _accountNameController = TextEditingController();
  final _accountBalanceController = TextEditingController();
  final _lastFourDigitsController = TextEditingController();
  FaIconData _selectedIcon = FontAwesomeIcons.creditCard;
  Color _selectedColor = Colors.grey.shade900;
  final _formKey = GlobalKey<FormState>();
  final _financialAccountController = FinancialAccountController();

  Future<void> _handleEditFinancialAccount() async {
    await _financialAccountController.editFinancialAccount(
      id: widget.account["id"],
      accountName: _accountNameController.text.trim(),
      balance: double.parse(_accountBalanceController.text.trim()),
      icon: AppConverters.brandIconToString(_selectedIcon),
      color: AppConverters.colorToHex(_selectedColor),
      type: _selected,
      lastFourDigits: _selected == "card"
          ? _lastFourDigitsController.text.trim()
          : null,
    );
  }

  @override
  void initState() {
    super.initState();
    _selected = widget.account["account_type"];
    _accountNameController.text = widget.account["name"];
    _accountBalanceController.text = widget.account["balance"].toString();
    _lastFourDigitsController.text = widget.account["last_four_digits"] ?? "";
    _selectedColor = AppConverters.hexToColor(widget.account["color"]);
    _selectedIcon = AppConverters.brandIconFromString(widget.account["icon"]);

    _accountNameController.addListener(() => setState(() {}));
    _accountBalanceController.addListener(() => setState(() {}));
    _lastFourDigitsController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _accountNameController.dispose();
    _accountBalanceController.dispose();
    _lastFourDigitsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Color optimalTextColor = _selectedColor.computeLuminance() < 0.5
        ? Colors.white
        : Colors.black;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          child: IconButton(
            onPressed: () => context.router.pop(),
            icon: Icon(Icons.arrow_back, size: 24.0, color: colors.onSurface),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Edit Account",
          style: TextStyle(
            color: colors.onSurface,
            fontFamily: AppFont.font,
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.edgePadding,
                      20.0,
                      AppSizes.edgePadding,
                      0,
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() {}),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.refresh_rounded,
                                  size: 14,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Refresh preview",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.primary,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: AppFont.font,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15.0),
                        _selected == "card"
                            ? MyAccountCard(
                                accountName: _accountNameController.text.isEmpty
                                    ? "Account Name"
                                    : _accountNameController.text,
                                accountBalance:
                                    _accountBalanceController.text.isEmpty
                                    ? 0.0
                                    : double.tryParse(
                                            _accountBalanceController.text,
                                          ) ??
                                          0.0,
                                accountIcon: _selectedIcon,
                                lastFourDigits:
                                    _lastFourDigitsController.text.isEmpty
                                    ? "0000"
                                    : _lastFourDigitsController.text,
                                accountColor: _selectedColor,
                                textColor: optimalTextColor,
                              )
                            : MyAccountCash(
                                accountName: _accountNameController.text.isEmpty
                                    ? "Account Name"
                                    : _accountNameController.text,
                                accountBalance:
                                    _accountBalanceController.text.isEmpty
                                    ? 0.0
                                    : double.tryParse(
                                            _accountBalanceController.text,
                                          ) ??
                                          0.0,
                                accountColor: _selectedColor,
                                accountIcon: _selectedIcon,
                                textColor: optimalTextColor,
                              ),
                        const SizedBox(height: 40.0),
                      ],
                    ),
                  ),
                ),
              ],
              body: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.edgePadding,
                    10.0,
                    AppSizes.edgePadding,
                    0,
                  ),
                  child: Column(
                    children: [
                      // Card / Cash toggle
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selected = "card"),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _selected == "card"
                                      ? colors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(
                                    color: colors.primary,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Iconsax.card,
                                      color: _selected == "card"
                                          ? colors.onSurface
                                          : colors.primary,
                                      size: 20.0,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Card",
                                      style: TextStyle(
                                        color: _selected == "card"
                                            ? colors.onSurface
                                            : colors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.0,
                                        fontFamily: AppFont.font,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selected = "cash"),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: 12.0),
                                decoration: BoxDecoration(
                                  color: _selected == "cash"
                                      ? colors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(
                                    color: colors.primary,
                                    width: 2.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Iconsax.wallet_3,
                                      color: _selected == "cash"
                                          ? colors.onSurface
                                          : colors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Cash",
                                      style: TextStyle(
                                        color: _selected == "cash"
                                            ? colors.onSurface
                                            : colors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.0,
                                        fontFamily: AppFont.font,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
          
                      const SizedBox(height: 12.0),
          
                      // Account Name
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Account Name",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 14.0,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      TextFormField(
                        controller: _accountNameController,
                        keyboardType: TextInputType.text,
                        style: TextStyle(color: colors.onSurface),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Required'
                            : null,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colors.surfaceContainer,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.0),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.0),
                            borderSide: BorderSide(color: colors.primary, width: 2),
                          ),
                        ),
                      ),
          
                      const SizedBox(height: 12.0),
          
                      // Balance
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Balance",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 14.0,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      TextFormField(
                        controller: _accountBalanceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: TextStyle(color: colors.onSurface),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Required'
                            : null,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colors.surfaceContainer,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.0),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.0),
                            borderSide: BorderSide(color: colors.primary, width: 2),
                          ),
                          prefixText: "€ ",
                          prefixStyle: TextStyle(color: colors.onSurface),
                        ),
                      ),
          
                      // Last 4 digits
                      if (_selected == "card") ...[
                        const SizedBox(height: 12.0),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Last 4 digits",
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontSize: 14.0,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        TextFormField(
                          controller: _lastFourDigitsController,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          style: TextStyle(color: colors.onSurface),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Required'
                              : null,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.surfaceContainer,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.0),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.0),
                              borderSide: BorderSide(
                                color: colors.primary,
                                width: 2,
                              ),
                            ),
                            counterText: "",
                          ),
                        ),
                      ],
          
                      const SizedBox(height: 12.0),
          
                      // Icon & Color pickers
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Icon",
                                  style: TextStyle(
                                    fontFamily: AppFont.font,
                                    fontSize: 14.0,
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                InkWell(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: colors.surfaceContainer,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        title: Text(
                                          "Pick an icon",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: AppFont.font,
                                            fontSize: 18.0,
                                            fontWeight: FontWeight.bold,
                                            color: colors.onSurface,
                                          ),
                                        ),
                                        content: Wrap(
                                          spacing: 10,
                                          runSpacing: 10,
                                          children:
                                              [
                                                FontAwesomeIcons.creditCard,
                                                FontAwesomeIcons.wallet,
                                                FontAwesomeIcons.ccVisa,
                                                FontAwesomeIcons.ccMastercard,
                                                FontAwesomeIcons.ccPaypal,
                                                FontAwesomeIcons.ccDinersClub,
                                                FontAwesomeIcons.ccAmex,
                                                FontAwesomeIcons.ccDiscover,
                                                FontAwesomeIcons.googlePay,
                                                FontAwesomeIcons.applePay,
                                                FontAwesomeIcons.amazonPay,
                                                FontAwesomeIcons.ccStripe,
                                                FontAwesomeIcons.ccJcb
                                              ]
                                                  .map(
                                                    (icon) => GestureDetector(
                                                      onTap: () {
                                                        setState(
                                                          () =>
                                                              _selectedIcon = icon,
                                                        );
                                                        Navigator.pop(context);
                                                      },
                                                      child: AnimatedContainer(
                                                        duration: const Duration(
                                                          milliseconds: 200,
                                                        ),
                                                        width: 48,
                                                        height: 48,
                                                        decoration: BoxDecoration(
                                                          color:
                                                              _selectedIcon == icon
                                                              ? colors.primary
                                                              : colors
                                                                    .surfaceContainerHigh,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16,
                                                              ),
                                                        ),
                                                        child: Center(
                                                          child: FaIcon(
                                                            icon,
                                                            size: 20,
                                                            color: colors.onSurface,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: FaIcon(
                                        _selectedIcon,
                                        size: 20,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Card Color",
                                  style: TextStyle(
                                    fontFamily: AppFont.font,
                                    fontSize: 14.0,
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: colors.surfaceContainer,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        title: Text(
                                          "Pick a color",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: AppFont.font,
                                            fontSize: 18.0,
                                            fontWeight: FontWeight.bold,
                                            color: colors.onSurface,
                                          ),
                                        ),
                                        content: BlockPicker(
                                          pickerColor: _selectedColor,
                                          onColorChanged: (color) {
                                            setState(() => _selectedColor = color);
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: _selectedColor,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
          
                      const SizedBox(height: 20.0),
          
                      MyButton(
                        text: "Save",
                        onTap: () async {
                          if (!_formKey.currentState!.validate()) return;
                          await _handleEditFinancialAccount();
                          if (context.mounted) context.router.pop();
                        },
                      ),
          
                      const SizedBox(height: 36.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
