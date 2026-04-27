import 'package:flutter/material.dart';

class TextInput extends StatelessWidget {
  final String label;
  final String? initialValue;//Added for the store value On UI cross verifiy 
  final Function(String) onChanged;
  final TextInputType? keyboardType;
  const TextInput({super.key,required this.label, required this.onChanged, this.keyboardType,});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: TextField(
          decoration: InputDecoration(labelText: label, border: InputBorder.none),
          onChanged: onChanged,
        ),
      ),
    );
  }
}