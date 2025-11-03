
import 'package:flutter/material.dart';

class CustomNumberInputField extends StatelessWidget {
  final String fieldKey;
  final String label;
  final String currentValue;
  final Function(String) onChanged;

  const CustomNumberInputField({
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
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      onChanged: onChanged,
    );
  }
}
