class Prediction {
  final String id;
  final String userId;
  final int fixtureId;
  final String? prediction; // '1', 'X', '2'
  final bool? isCorrect;
  final DateTime createdAt;

  Prediction({
    required this.id,
    required this.userId,
    required this.fixtureId,
    this.prediction,
    this.isCorrect,
    required this.createdAt,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      id: json['id'],
      userId: json['user_id'],
      fixtureId: json['fixture_id'],
      prediction: json['prediction'],
      isCorrect: json['is_correct'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
