class Guideline {
  final String id;
  final String tips;

  Guideline({required this.id, required this.tips});

  factory Guideline.fromJson(Map<String, dynamic> json) {
    return Guideline(
      id: json['_id'],
      tips: json['tips'],
    );
  }
}
