import 'package:flutter/material.dart';

class DropdownInput extends StatelessWidget {
  final String label;
  final List<String> options;
  final Function(String?) onChanged;

  const DropdownInput({
    required this.label,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(labelText: label),
        items: options.map((e) {
          return DropdownMenuItem(value: e, child: Text(e));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}