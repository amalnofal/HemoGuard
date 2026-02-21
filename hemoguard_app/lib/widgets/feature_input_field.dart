import 'package:flutter/material.dart';
import 'package:hemoguard_app/widgets/info_icon.dart';
import '../models/cbc_features.dart';

class FeatureInputField extends StatelessWidget {
  final String feature;
  final TextEditingController controller;
  final FocusNode focusNode;
  final double currentValue;
  final Function(String) onChanged;
  final VoidCallback onSubmitted;

  const FeatureInputField({
    super.key,
    required this.feature,
    required this.controller,
    required this.focusNode,
    required this.currentValue,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final range = CBCFeatures.ranges[feature];
    Widget feedbackIcon = const SizedBox.shrink();
    String displayName = CBCFeatures.displayNames[feature] ?? feature;

    if (controller.text.isNotEmpty && range != null) {
      if (currentValue < range[0]) {
        feedbackIcon = const Icon(
          Icons.arrow_downward,
          color: Colors.orange,
          size: 20,
        );
      } else if (currentValue > range[1]) {
        feedbackIcon = const Icon(
          Icons.arrow_upward,
          color: Colors.red,
          size: 20,
        );
      } else {
        feedbackIcon = const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 20,
        );
      }
    }

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      onFieldSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: displayName,
        labelStyle: const TextStyle(fontSize: 14),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        prefixIcon: InfoIcon(elementKey: feature, color: Colors.blueGrey),
        suffixIcon: feedbackIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}
