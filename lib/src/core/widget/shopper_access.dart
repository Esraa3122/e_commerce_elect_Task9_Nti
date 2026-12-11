import 'package:flutter/material.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';
import 'package:e_commerce_elect/src/feature/auth/view/screen/log_in_screen.dart';

Future<bool> ensureShopper(BuildContext context) async {
  if ((Cash.nationalId ?? '').isNotEmpty && (Cash.token ?? '').isNotEmpty) {
    return true;
  }
  return await Navigator.of(
        context,
      ).push<bool>(MaterialPageRoute(builder: (_) => const LogInScreen())) ??
      false;
}
