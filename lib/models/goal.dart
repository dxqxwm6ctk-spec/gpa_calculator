class Goal {
  final double targetGpa;
  final bool isActive;

  Goal({required this.targetGpa, this.isActive = true});

  Map<String, dynamic> toMap() => {
    'targetGpa': targetGpa,
    'isActive': isActive,
  };

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      targetGpa: map['targetGpa']?.toDouble() ?? 0.0,
      isActive: map['isActive'] ?? true,
    );
  }
}
