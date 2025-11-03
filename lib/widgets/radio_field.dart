import 'package:flutter/material.dart';

class CustomRadioField extends StatelessWidget {
  final String fieldKey;
  final List selectList;
  final String groupValue;
  final Function(String) onChanged;

  const CustomRadioField({
    Key? key,
    required this.fieldKey,
    required this.selectList,
    required this.groupValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: selectList.map<Widget>((item) {
        return Row(
          children: [
            // Radio<String>(
            //   value: item['value'].toString(),
            //   groupValue: groupValue,
            //   onChanged: onChanged,
            // ),
            Text(item['value'].toString()),
          ],
        );
      }).toList(),
    );
  }
}
