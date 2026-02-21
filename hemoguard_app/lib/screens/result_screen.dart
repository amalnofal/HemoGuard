import 'package:flutter/material.dart';
import 'package:hemoguard_app/models/cbc_features.dart';
import 'package:hemoguard_app/widgets/info_icon.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import '../models/prediction_model.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;

  const ResultScreen({super.key, required this.result});

  double _getGaugeValue(String riskLevel) {
    switch (riskLevel) {
      case 'Low Risk':
        return 15;
      case 'Moderate Risk':
        return 55;
      case 'High Risk':
        return 80;
      case 'Critical Risk':
        return 95;
      default:
        return 50;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color mainColor = Colors.red.shade400;
    final double gaugeValue = _getGaugeValue(result.riskLevel);

    return Scaffold(
      appBar: AppBar(
        title: const Text("نتائج التحليل الذكي"),
        centerTitle: true,
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Red Flags — تظهر أولاً للتحذير
            if (result.redFlags.isNotEmpty) _buildRedFlagsSection(),

            // الكارت المدمج الذي يحتوي على الـ Gauge والتشخيص
            _buildDiagnosisCardWithGauge(gaugeValue, mainColor),

            const SizedBox(height: 24),
            _buildActionPlanSection(),
          ],
        ),
      ),
    );
  }

  // === الكارت المدمج الجديد ===
  Widget _buildDiagnosisCardWithGauge(double gaugeValue, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        width: double.infinity,
        child: Column(
          children: [
            const Text(
              "مستوى الخطورة",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),

            SizedBox(
              height: 130,
              child: SfRadialGauge(
                axes: <RadialAxis>[
                  RadialAxis(
                    minimum: 0,
                    maximum: 100,
                    showLabels: false,
                    showTicks: false,
                    startAngle: 180,
                    endAngle: 0,

                    canScaleToFit: true,

                    axisLineStyle: const AxisLineStyle(
                      thickness: 0.25,
                      cornerStyle: CornerStyle.bothCurve,
                      thicknessUnit: GaugeSizeUnit.factor,
                    ),
                    ranges: <GaugeRange>[
                      GaugeRange(
                        startValue: 0,
                        endValue: 25,
                        color: Colors.green,
                        startWidth: 22,
                        endWidth: 22,
                      ),
                      GaugeRange(
                        startValue: 25,
                        endValue: 50,
                        color: Colors.yellow.shade600,
                        startWidth: 22,
                        endWidth: 22,
                      ),
                      GaugeRange(
                        startValue: 50,
                        endValue: 75,
                        color: Colors.orange,
                        startWidth: 22,
                        endWidth: 22,
                      ),
                      GaugeRange(
                        startValue: 75,
                        endValue: 100,
                        color: Colors.red,
                        startWidth: 22,
                        endWidth: 22,
                      ),
                    ],
                    pointers: <GaugePointer>[
                      NeedlePointer(
                        value: gaugeValue,
                        needleLength: 0.68,
                        needleStartWidth: 1,
                        needleEndWidth: 4,
                        knobStyle: KnobStyle(
                          knobRadius: 0.08,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Text(
              result.riskLevel,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),

            const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),

            // 2. التشخيص المتوقع
            const Text(
              "التشخيص المتوقع",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              result.diagnosis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              result.medicalAdvice,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.4),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRedFlagsSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300, width: 1.5),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red),
              const SizedBox(width: 8),
              const Text(
                "تحذيرات قيم خطيرة !",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...result.redFlags.map((flag) {
            String elementKey = CBCFeatures.getKeyFromText(flag);

            return Row(
              children: [
                if (elementKey.isNotEmpty)
                  InfoIcon(elementKey: elementKey, color: Colors.red),
                Text(
                  flag,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionPlanSection() {
    return Column(
      children: [
        const Row(
          children: [
            Icon(Icons.lightbulb_outline, color: Colors.amber),
            SizedBox(width: 8),
            Text(
              "خطة العمل المقترحة (Smart Plan):",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 15),
        ...result.actionPlan.map(
          (step) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                radius: 14,
                backgroundColor: Colors.blue,
                child: Icon(Icons.check, color: Colors.white, size: 16),
              ),
              title: Text(step, style: const TextStyle(fontSize: 14)),
            ),
          ),
        ),
      ],
    );
  }
}
