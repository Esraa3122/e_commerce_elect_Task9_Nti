import 'package:flutter/material.dart';

class TextFormFildAuth extends StatelessWidget {
  const TextFormFildAuth({
    super.key,
    required this.controller,
    required this.lable,
    required this.hint,
    required this.prefix,
    this.validator,
    this.obscureText = false,
  });
  final TextEditingController controller;
  final String lable, hint;
  final IconData prefix;
  final bool obscureText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        validator: validator,
        obscureText: obscureText,
        autocorrect: !obscureText,
        enableSuggestions: !obscureText,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: lable,
          hintText: hint,
          prefixIcon: Icon(prefix),
        ),
      ),
    );
  }
}
