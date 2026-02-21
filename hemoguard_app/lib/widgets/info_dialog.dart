import 'package:flutter/material.dart';

class InfoDialog extends StatelessWidget {
  final String title;
  final String description;
  final List<double>? range;

  const InfoDialog({
    super.key,
    required this.title,
    required this.description,
    this.range,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color.fromARGB(255, 43, 30, 26),
            ),
          ),
          if (range != null) ...[
            const SizedBox(height: 15),
            const Divider(),
            Text(
              "المعدل الطبيعي: ${range![0]} - ${range![1]}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "فهمت",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
