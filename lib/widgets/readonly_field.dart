import 'package:flutter/material.dart';

class CustomReadOnlyField extends StatelessWidget {
  final String label;
  final String currentValue;

  const CustomReadOnlyField({
    Key? key,
    required this.label,
    required this.currentValue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: currentValue,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(),
      ),
      readOnly: true,
    );
  }
}
