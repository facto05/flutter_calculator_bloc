
import 'package:equatable/equatable.dart';
import 'package:flutter_calculator_bloc/models/calculation_history.dart';

class CalculatorState extends Equatable {
  final String display;
  final String expression;
  final List<CalculationHistory> history;
  final String? error;

  const CalculatorState({
    this.display = '0',
    this.expression = '',
    this.history = const [],
    this.error,
  });

  bool get hasError => error != null;

  CalculatorState copyWith({
    String? display,
    String? expression,
    List<CalculationHistory>? history,
    String? error,
  }) {
    return CalculatorState(
      display: display ?? this.display,
      expression: expression ?? this.expression,
      history: history ?? this.history,
      error: error,
    );
  }

  @override
  List<Object?> get props => [display, expression, history, error];
}