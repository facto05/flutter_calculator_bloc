class CalculationHistory {
  final String expression;
  final String result;
  final DateTime timestamp;

  CalculationHistory({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'expression': expression,
      'result': result,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CalculationHistory.fromMap(Map<String, dynamic> map) {
    return CalculationHistory(
      expression: map['expression'],
      result: map['result'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }

  CalculationHistory copyWith({
    String? expression,
    String? result,
    DateTime? timestamp,
    bool? isFavorite,
  }) {
    return CalculationHistory(
      expression: expression ?? this.expression,
      result: result ?? this.result,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return '$expression = $result';
  }
}