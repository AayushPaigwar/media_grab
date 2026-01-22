import 'package:flutter/material.dart';

class UrlInputField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmitted;

  const UrlInputField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: 'Paste YouTube or Instagram URL',
        hintText: 'https://...',
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.link),
        suffixIcon: IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: onSubmitted,
        ),
      ),
      onSubmitted: (_) => onSubmitted(),
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.go,
    );
  }
}
