import 'package:flutter/material.dart';

class IncomeCategoriesScreen extends StatefulWidget {
  const IncomeCategoriesScreen({ super.key });

  @override
  IncomeCategoriesScreenState createState() => IncomeCategoriesScreenState();
}

class IncomeCategoriesScreenState extends State<IncomeCategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text("Income"),),
    );
  }
}