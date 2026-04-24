import 'package:flutter/material.dart';

class YesNoField extends StatelessWidget {
  final String label;
  final String? value;
  final Function(String) onChanged;

  const YesNoField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: Text("Yes"),
                  value: "Yes",
                  groupValue: value,
                  onChanged: (v) {
                    if (v != null) onChanged(v);
                  },
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: Text("No"),
                  value: "No",
                  groupValue: value,
                  onChanged: (v) {
                    if (v != null) onChanged(v);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}