import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageScannerBox extends StatelessWidget {
  final Function(ImageSource) onScanTriggered;
  final bool isImageSelected;
  final VoidCallback onClear;

  const ImageScannerBox({
    super.key,
    required this.onScanTriggered,
    this.isImageSelected = false,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isImageSelected ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isImageSelected ? Colors.green.shade300 : Colors.red.shade200,
          width: 1.5,
          style: BorderStyle.solid,
        ),
      ),
      child: isImageSelected
          ? _buildSuccessState()
          : _buildUploadState(context),
    );
  }

  // حالة "تم الرفع بنجاح"
  Widget _buildSuccessState() {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 30),
        const SizedBox(width: 12),
        const Text(
          "تم التقاط صورة التحليل",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onClear, // يمسح ويرجع يصور تاني
        ),
      ],
    );
  }

  // حالة "انتظار الرفع"
  Widget _buildUploadState(BuildContext context) {
    return InkWell(
      onTap: () => _showPicker(context),
      child: Column(
        children: [
          Icon(
            Icons.document_scanner_outlined,
            size: 45,
            color: Colors.red.shade700,
          ),
          const SizedBox(height: 10),
          const Text(
            "اضغط لتصوير أو اختيار التحليل",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('الكاميرا'),
              onTap: () {
                Navigator.pop(ctx);
                onScanTriggered(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('المعرض'),
              onTap: () {
                Navigator.pop(ctx);
                onScanTriggered(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
