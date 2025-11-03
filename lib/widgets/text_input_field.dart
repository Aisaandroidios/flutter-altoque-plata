import 'package:flutter/material.dart';

class CustomTextInputField extends StatelessWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final Function(String) onChanged;

  const CustomTextInputField({
    Key? key,
    required this.fieldKey,
    required this.label,
    required this.currentValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: currentValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }
}
