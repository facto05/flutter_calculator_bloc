import 'package:equatable/equatable.dart';
import 'package:flutter_calculator_bloc/models/calculation_history.dart';

class HistoryState extends Equatable {
  final List<CalculationHistory> history;


  const HistoryState({this.history = const []});

  HistoryState copyWith({List<CalculationHistory>? history}) {
    return HistoryState(history: history ?? this.history);
  }
  
  @override
  List<Object?> get props => [history];
}