import 'package:flutter/material.dart';
import 'package:hemoguard_app/screens/history_screen.dart';
import 'package:hemoguard_app/widgets/feature_input_field.dart';
import 'package:hemoguard_app/widgets/image_scanner_box.dart';
import 'package:image_picker/image_picker.dart';
import '../models/cbc_features.dart';
import '../screens/result_screen.dart';
import '../services/api_service.dart';
import '../services/ocr_service.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final ApiService _apiService = ApiService();
  final OCRService _ocrService = OCRService();
  final _formKey = GlobalKey<FormState>();

  double _absNeut = 0.0;
  double _absLym = 0.0;

  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, double> _formData = {};
  bool _isLoading = false;

  bool _isImageProcessed = false;

  @override
  void initState() {
    super.initState();

    for (var f in CBCFeatures.list) {
      _controllers[f] = TextEditingController();
      _focusNodes[f] = FocusNode();
      _formData[f] = 0.0;
    }
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    for (var n in _focusNodes.values) {
      n.dispose();
    }
    _ocrService.dispose();
    super.dispose();
  }

  Future<void> _scanImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() => _isLoading = true);
      try {
        final extractedData = await _ocrService.extractData(pickedFile.path);

        setState(() {
          _isImageProcessed = true;

          // نقوم بالمرور على كل العناصر المطلوبة في التطبيق
          for (var feature in CBCFeatures.list) {
            if (extractedData.containsKey(feature)) {
              // إذا وجد الـ OCR القيمة، نضعها
              _controllers[feature]!.text = extractedData[feature].toString();
              _formData[feature] = extractedData[feature]!;
            } else {
              // إذا لم يجدها (مثل حالة Basophils)، نضع 0.0 كقيمة افتراضية
              _controllers[feature]!.text = "0.0";
              _formData[feature] = 0.0;
            }
          }
          _absNeut = _calculateAbsolute(
            _formData['WBC'],
            _formData['NEUT%'],
            4.75,
          );
          _absLym = _calculateAbsolute(
            _formData['WBC'],
            _formData['LYM%'],
            2.9,
          );
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "تم استخراج البيانات بنجاح! راجع الخانات قبل التحليل.",
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("حدث خطأ أثناء القراءة: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  // دالة مساعدة لحساب القيم المطلقة (Absolute Values) لو مش موجودة
  double _calculateAbsolute(
    double? wbc,
    double? percentage,
    double defaultValue,
  ) {
    if (wbc != null && wbc > 0 && percentage != null && percentage >= 0) {
      // حساب الرقم المطلق: (نسبة مئوية / 100) * إجمالي كرات الدم البيضاء
      return double.parse(((percentage / 100) * wbc).toStringAsFixed(2));
    }
    return defaultValue;
  }

  // 🧠 دالة إرسال البيانات (المترجم: من واجهة المختبر إلى متطلبات الموديل)
  void _submitData() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // هنا بنجهز الـ 12 قيمة اللي الموديل محتاجهم
      Map<String, double> modelDataToSend = {
        'WBC': _formData['WBC'] ?? 0.0,
        'LYMp': _formData['LYM%'] ?? 0.0,
        'NEUTp': _formData['NEUT%'] ?? 0.0,
        'LYMn': _calculateAbsolute(_formData['WBC'], _formData['LYM%'], 2.9),
        'NEUTn': _calculateAbsolute(_formData['WBC'], _formData['NEUT%'], 4.75),
        'RBC': _formData['RBC'] ?? 0.0,
        'HGB': _formData['HGB'] ?? 0.0,
        'HCT': _formData['HCT'] ?? 0.0,
        'MCV': _formData['MCV'] ?? 0.0,
        'MCH': _formData['MCH'] ?? 0.0,
        'MCHC': _formData['MCHC'] ?? 0.0,
        'PLT': _formData['PLT'] ?? 0.0,
      };

      // إرسال البيانات "المترجمة" للموديل
      final result = await _apiService.predictAnemia(modelDataToSend);

      setState(() => _isLoading = false);

      if (result != null) {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResultScreen(result: result, cbcData: _formData),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تعذر الاتصال بالخادم. تأكد من تشغيل الـ API."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // UI تصميم الواجهة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HemoGuard Analyzer',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            ),
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ImageScannerBox(
                      isImageSelected: _isImageProcessed,
                      onScanTriggered: (source) => _scanImage(source),
                      onClear: () {
                        setState(() {
                          _isImageProcessed = false;
                          _controllers.forEach(
                            (key, controller) => controller.clear(),
                          );
                          _formData.clear();
                          _absNeut = 0.0;
                          _absLym = 0.0;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "أو قم بإدخال/تعديل البيانات يدوياً:",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),

                    Wrap(
                      spacing: 10, // المسافة الأفقية بين العمودين
                      runSpacing: 12, // المسافة الرأسية بين الصفوف
                      children: CBCFeatures.list.asMap().entries.map((entry) {
                        int index = entry.key;
                        String feature = entry.value;

                        double width =
                            (MediaQuery.of(context).size.width - 42) / 2;

                        return SizedBox(
                          width: width,
                          child: FeatureInputField(
                            feature: feature,
                            controller: _controllers[feature]!,
                            focusNode: _focusNodes[feature]!,
                            currentValue: _formData[feature] ?? 0.0,
                            onChanged: (value) {
                              setState(() {
                                _formData[feature] =
                                    double.tryParse(value) ?? 0.0;
                                // تحديث القيم المحسوبة فورياً
                                _absNeut = _calculateAbsolute(
                                  _formData['WBC'],
                                  _formData['NEUT%'],
                                  4.75,
                                );
                                _absLym = _calculateAbsolute(
                                  _formData['WBC'],
                                  _formData['LYM%'],
                                  2.9,
                                );
                              });
                            },
                            onSubmitted: () {
                              if (index < CBCFeatures.list.length - 1) {
                                FocusScope.of(context).requestFocus(
                                  _focusNodes[CBCFeatures.list[index + 1]],
                                );
                              }
                            },
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildCalculatedBox("Abs. Neutrophils", _absNeut),
                        const SizedBox(width: 10),
                        _buildCalculatedBox("Abs. Lymphocytes", _absLym),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _submitData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'تحليل النتائج',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCalculatedBox(String title, double value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.blueGrey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.blueGrey.shade100),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
