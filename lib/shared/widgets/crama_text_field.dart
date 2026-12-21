import 'package:flutter/material.dart';
import '../../core/theme/crama_colors.dart';

class CramaTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final TextEditingController? controller;
  final bool isPassword;
  final ValueChanged<String>? onChanged;
  const CramaTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.controller,
    this.isPassword = false,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label.isNotEmpty) ...[
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 8),
      ],
      TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: keyboardType,
        obscureText: isPassword,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: prefixIcon == null
              ? null
              : Icon(prefixIcon, size: 18, color: CramaColors.onSurfaceVariant),
        ),
      ),
    ],
  );
}
