import 'package:material_ui/material_ui.dart';
import '../theme/colors.dart';

class InputField extends StatelessWidget {
  final String hint;
  final IconData? icon;
  final TextEditingController? controller;

  const InputField({
    super.key,
    required this.hint,
    this.icon,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}