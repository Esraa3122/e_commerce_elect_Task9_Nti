import 'package:e_commerce_elect/my_app.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Cash.init();
  runApp(const MyApp());
}
