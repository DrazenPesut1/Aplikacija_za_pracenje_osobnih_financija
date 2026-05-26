import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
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

    final Color optimalTextColor = _selectedColor.computeLuminance() < 0.5 
      ? Colors.white 
      : Colors.black;
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: IconButton(
            onPressed: () {
              context.router.pop();
            },
            icon: Icon(Icons.arrow_back_ios_new_rounded),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Add financial account",
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontFamily: AppFont.font,
            fontSize: 20,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15.0, 20.0, 15.0, 0),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {}),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Refresh preview",
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 15.0),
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
                    SizedBox(height: 40.0),
                  ],
                ),
              ),
            ),
          ],
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15.0, 10.0, 15.0, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = "card"),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _selected == "card"
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.card,
                                  color: _selected == "card"
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Card",
                                  style: TextStyle(
                                    color: _selected == "card"
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selected = "cash"),
                          child: AnimatedContainer(
                            duration: Duration(milliseconds: 200),
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _selected == "cash"
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.wallet_3,
                                  color: _selected == "cash"
                                      ? Colors.white
                                      : Theme.of(context).colorScheme.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Cash",
                                  style: TextStyle(
                                    color: _selected == "cash"
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.0),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Account Name",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),

                  SizedBox(height: 10.0),

                  TextFormField(
                    controller: _accountNameController,
                    keyboardType: TextInputType.text,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade300,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide(width: 1),
                      ),
                    ),
                  ),

                  SizedBox(height: 20.0),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Balance",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),

                  SizedBox(height: 10.0),

                  TextFormField(
                    controller: _accountBalanceController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey.shade300,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide(width: 1),
                      ),
                      prefixText: "€ ",
                    ),
                  ),

                  if (_selected == "card") ...[
                    SizedBox(height: 20.0),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Last 4 digits",
                        style: TextStyle(
                          fontFamily: AppFont.font,
                          fontSize: 14.0,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),

                    SizedBox(height: 10.0),

                    TextFormField(
                      controller: _lastFourDigitsController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Required'
                          : null,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.grey.shade300,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide: BorderSide(width: 1),
                        ),
                        counterText: "",
                      ),
                    ),
                  ],

                  SizedBox(height: 20.0),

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
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            SizedBox(height: 10.0),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text("Pick an icon"),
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
                                                    duration: Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    width: 48,
                                                    height: 48,
                                                    decoration: BoxDecoration(
                                                      color:
                                                          _selectedIcon == icon
                                                          ? Theme.of(context)
                                                                .colorScheme
                                                                .primary
                                                          : Colors
                                                                .grey
                                                                .shade300,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    child: Center(
                                                      child: FaIcon(
                                                        icon,
                                                        size: 20,
                                                        color:
                                                            _selectedIcon ==
                                                                icon
                                                            ? Colors.white
                                                            : Theme.of(context)
                                                                  .colorScheme
                                                                  .primary,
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
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: FaIcon(
                                    _selectedIcon,
                                    size: 20,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Card Color",
                              style: TextStyle(
                                fontFamily: AppFont.font,
                                fontSize: 14.0,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            SizedBox(height: 10.0),
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text("Pick a color"),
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
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.0),

                  MyButton(
                    text: "Save",
                    onTap: () async {
                      if (!_formKey.currentState!.validate()) return;
                      await _handleEditFinancialAccount();
                      context.router.pop();
                    },
                  ),

                  SizedBox(height: 20.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
