import 'package:flutter/material.dart';
import 'package:signature/signature.dart';
import 'dart:typed_data';
class SignatureField extends StatefulWidget {
  final String label;
  final Function(Uint8List?) onSaved;

  const SignatureField({
    super.key,
    required this.label,
    required this.onSaved,
  });

  @override
  State<SignatureField> createState() => _SignatureFieldState();
}

class _SignatureFieldState extends State<SignatureField> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label),

        Container(
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
          ),
          child: Signature(
            controller: _controller,
            backgroundColor: Colors.white,
          ),
        ),

        Row(
          children: [
            TextButton(
              onPressed: () {
                _controller.clear();
              },
              child: const Text("Clear"),
            ),
            TextButton(
              onPressed: () async {
                final data = await _controller.toPngBytes();
                widget.onSaved(data);
              },
              child: const Text("Save Signature"),
            ),
          ],
        ),
      ],
    );
  }
}