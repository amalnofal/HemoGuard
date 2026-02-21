class PredictionResult {
  final String diagnosis;
  final String riskLevel;
  final String medicalAdvice;
  final List<String> actionPlan;
  final double confidence;
  final List<String> redFlags;

  PredictionResult({
    required this.diagnosis,
    required this.riskLevel,
    required this.medicalAdvice,
    required this.actionPlan,
    this.confidence = 0.0,
    this.redFlags = const [],
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      diagnosis: json['diagnosis'] ?? 'Unknown',
      riskLevel: json['risk_level'] ?? 'N/A',
      medicalAdvice: json['medical_advice'] ?? '',
      actionPlan: List<String>.from(json['action_plan'] ?? []),
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      redFlags: List<String>.from(json['red_flags'] ?? []),
    );
  }
}
