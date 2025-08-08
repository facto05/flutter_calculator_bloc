import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter_calculator_bloc/bloc/history/history_event.dart';
import 'package:flutter_calculator_bloc/bloc/history/history_state.dart';
import 'package:flutter_calculator_bloc/models/calculation_history.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  static const String _historyKey = 'calculation_history';

  HistoryBloc() : super(HistoryState()) {
    on<LoadHistory>(_onLoadHistory);
    on<ClearHistory>(_onClearHistory);
  }

  void _onLoadHistory(LoadHistory event, Emitter<HistoryState> emit) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey);

      if (historyJson != null && historyJson.isNotEmpty) {
        final history = historyJson
            .map((json) => CalculationHistory.fromMap(jsonDecode(json)))
            .toList();
        emit(state.copyWith(history: history));
      } else {
        emit(state.copyWith(history: []));
      }
    } catch (e) {
      throw ('Error loading history: $e');
    }
  }

  void _onClearHistory(ClearHistory event, Emitter<HistoryState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
    emit(state.copyWith(history: []));
  }
}
