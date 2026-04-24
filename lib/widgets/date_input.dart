import 'package:flutter/material.dart';

class DateInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(DateTime) onDateSelected;

  const DateInput({
    required this.label,
    required this.controller,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(Icons.calendar_today),
        ),
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );

          if (picked != null) {
            controller.text = picked.toString().split(" ")[0];
            onDateSelected(picked);
          }
        },
      ),
    );
  }
}