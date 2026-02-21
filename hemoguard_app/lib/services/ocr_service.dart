import 'dart:ui';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/cbc_features.dart';

class _FeatureItem {
  final String name;
  final Rect rect;
  _FeatureItem(this.name, this.rect);
}

class _NumberItem {
  final double value;
  final Rect rect;
  _NumberItem(this.value, this.rect);
}

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<Map<String, double>> extractData(String filePath) async {
    final Map<String, double> extractedData = {};
    final inputImage = InputImage.fromFilePath(filePath);
    final RecognizedText recognizedText = await _textRecognizer.processImage(
      inputImage,
    );

    List<_FeatureItem> foundFeatures = [];
    List<_NumberItem> foundNumbers = [];

    // 1. الخطوة الأولى: استخراج كل الأرقام من الورقة وتخزين أماكنها
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        for (TextElement element in line.elements) {
          String text = element.text.toUpperCase();

          // حماية 1: لو العنصر فيه علامة (-) غالباً ده الـ Reference Range، فنتجاهله
          if (text.contains('-')) continue;

          // حماية 2: تنظيف النص من الوحدات الطبية الشائعة
          text = text.replaceAll(RegExp(r'(10\^3|10\^6|10\*3|10\*6)'), '');
          text = text.replaceAll(
            RegExp(r'(X10|/UL|/CU|MM|/L|FL|PG|G/DL|%)'),
            '',
          );

          // حماية 3: تحويل الفاصلة العادية لفاصلة عشرية
          text = text.replaceAll(',', '.');

          // الإبقاء على الأرقام والنقطة فقط
          text = text.replaceAll(RegExp(r'[^\d.]'), '');

          if (text.isNotEmpty && text != '.') {
            double? val = double.tryParse(text);
            if (val != null && val >= 0) {
              foundNumbers.add(_NumberItem(val, element.boundingBox));
            }
          }
        }
      }
    }

    // 2. الخطوة الثانية: البحث عن أسماء التحاليل
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        String lineText = line.text.toUpperCase();

        for (var feature in CBCFeatures.list) {
          if (foundFeatures.any((f) => f.name == feature)) continue;

          List<String> synonyms = CBCFeatures.aliases[feature] ?? [feature];
          bool isMatch = false;

          for (var s in synonyms) {
            String upperS = s.toUpperCase();
            RegExp regExp = RegExp(
              r'(?:^|[^A-Z])' + RegExp.escape(upperS) + r'(?:[^A-Z]|$)',
            );
            if (regExp.hasMatch(lineText)) {
              isMatch = true;
              break;
            }
          }

          if (isMatch) {
            foundFeatures.add(_FeatureItem(feature, line.boundingBox));
            break;
          }
        }
      }
    }

    // 3. الخطوة الثالثة: مطابقة الاسم بالرقم المجاور له
    for (var f in foundFeatures) {
      _NumberItem? closestNumber;
      double minXDistance = double.infinity;

      for (var n in foundNumbers) {
        double yDiff = (f.rect.center.dy - n.rect.center.dy).abs();

        if (yDiff < f.rect.height) {
          double xDistance = n.rect.center.dx - f.rect.left;

          if (xDistance > 0 && xDistance < minXDistance) {
            minXDistance = xDistance;
            closestNumber = n;
          }
        }
      }

      if (closestNumber != null && closestNumber.value >= 0) {
        double value = closestNumber.value;

        // FIX: تحويل WBC و PLT لو جايين بالـ cumm (مثلاً 4800 بدل 4.8)
        if (f.name == 'WBC' && value > 1000) value = value / 1000;
        if (f.name == 'PLT' && value > 10000) value = value / 1000;

        extractedData[f.name] = value;
      }
    }

    return extractedData;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
