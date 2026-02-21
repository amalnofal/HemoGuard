import 'package:flutter/material.dart';
import '../models/cbc_features.dart';
import 'info_dialog.dart';

class InfoIcon extends StatelessWidget {
  final String elementKey;
  final Color color;

  const InfoIcon({
    super.key,
    required this.elementKey,
    this.color = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.info_outline, color: color, size: 20),
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => InfoDialog(
            title: CBCFeatures.displayNames[elementKey] ?? elementKey,
            description:
                CBCFeatures.medicalDescriptions[elementKey] ??
                "لا يوجد وصف متاح.",
            range: CBCFeatures.ranges[elementKey],
          ),
        );
      },
    );
  }
}
