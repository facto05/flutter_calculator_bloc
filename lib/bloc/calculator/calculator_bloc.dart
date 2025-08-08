import 'dart:convert';

import 'package:flutter_calculator_bloc/bloc/calculator/calculator_event.dart';
import 'package:flutter_calculator_bloc/bloc/calculator/calculator_state.dart';
import 'package:flutter_calculator_bloc/models/calculation_history.dart';
import 'package:intl/intl.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:bloc/bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  static const String _historyKey = 'calculation_history';

  CalculatorBloc() : super(const CalculatorState()) {
    on<NumberPressed>(_onNumberPressed);
    on<OperatorPressed>(_onOperatorPressed);
    on<DecimalPressed>(_onDecimalPressed);
    on<EqualsPressed>(_onEqualsPressed);
    on<ClearPressed>(_onClearPressed);
    on<DeletePressed>(_onDeletePressed);
    on<ToggleSignPressed>(_onToggleSignPressed);
    on<LoadHistory>(_loadHistory);
  }

  void _loadHistory(LoadHistory event, Emitter<CalculatorState> emit) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey);

      if (historyJson != null && historyJson.isNotEmpty) {
        final history = historyJson
            .map((json) => CalculationHistory.fromMap(jsonDecode(json)))
            .toList();
        emit(state.copyWith(history: history));
      }
    } catch (e) {
      throw ('Error loading history: $e');
    }
  }

  Future<void> _saveHistory(List<CalculationHistory> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = history
          .map((item) => jsonEncode(item.toMap()))
          .toList();
      await prefs.setStringList(_historyKey, historyJson);
    } catch (e) {
      throw ('Error saving history: $e');
    }
  }

  static const int _maxDisplayLength = 15;
  static const int _maxHistoryLength = 50;
  static const int _maxDigitLength = 10;

  void _onNumberPressed(NumberPressed event, Emitter<CalculatorState> emit) {
    if (state.hasError) {
      emit(CalculatorState(display: event.number));
      return;
    }
    var cleanDisplay = state.display.replaceAll(",", "");

    bool hasDecimal = cleanDisplay.contains('.');
    var parts = cleanDisplay.split('.');
    String integerPart = parts[0];
    String decimalPart = hasDecimal ? parts[1] : '';

    if (hasDecimal) {
      if (decimalPart.length < _maxDigitLength) {
        decimalPart += event.number;
      }
    } else {
      if (integerPart == '0') {
        integerPart = event.number;
      } else if (integerPart.length < _maxDisplayLength) {
        integerPart += event.number;
      }
    }

    cleanDisplay = integerPart + (hasDecimal ? '.$decimalPart' : '');

    final parsedNumber = double.tryParse(cleanDisplay);
    if (parsedNumber == null) {
      emit(state.copyWith(display: "Error", error: 'Invalid number'));
      return;
    }

    final formattedNumber = NumberFormat(
        '#,##0.${'#' * _maxDigitLength}',
        'en_US',
      ).format(parsedNumber);

    emit(state.copyWith(display: formattedNumber));
  }

  void _onOperatorPressed(
    OperatorPressed event,
    Emitter<CalculatorState> emit,
  ) {
    if (state.hasError) return;

    if (event.operator == '-' &&
        (state.display.isEmpty || _isOperator(state.display))) {
      emit(state.copyWith(display: '-'));
      return;
    }

    if (state.display.isEmpty) return;

    if (_isOperator(state.display)) {
      emit(state.copyWith(display: event.operator));
      return;
    }

    emit(
      state.copyWith(
        expression: '${state.expression}${state.display}${event.operator}',
        display: '',
      ),
    );
  }

  void _onDecimalPressed(DecimalPressed event, Emitter<CalculatorState> emit) {
    if (state.hasError) return;

    if (!state.display.contains('.')) {
      if (state.display.isEmpty || state.display == '-') {
        emit(state.copyWith(display: '${state.display}0.'));
      } else {
        emit(state.copyWith(display: '${state.display}.'));
      }
    }
  }

  void _onEqualsPressed(
    EqualsPressed event,
    Emitter<CalculatorState> emit,
  ) async {
    if (state.hasError || state.display.isEmpty) return;

    try {
      if (_isOperator(state.display)) {
        emit(state.copyWith(display: 'Error', error: 'Incomplete expression'));
        return;
      }

      final fullExpression = state.expression.isEmpty
          ? state.display.replaceAll(",", "")
          : '${state.expression.replaceAll(",", "")}${state.display.replaceAll(",", "")}';

      if (!_isValidExpression(fullExpression)) {
        emit(state.copyWith(display: 'Error', error: 'Invalid expression'));
        return;
      }
      var result = _evaluateExpression(fullExpression);
      var parsedNumber = double.tryParse(result);
      result = NumberFormat(
        '#,##0.${'#' * _maxDigitLength}',
        'en_US',
      ).format(parsedNumber);

      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(_historyKey);
      List<CalculationHistory> history = [];

      if (historyJson != null && historyJson.isNotEmpty) {
        history = historyJson
            .map((json) => CalculationHistory.fromMap(jsonDecode(json)))
            .toList();
      }

      history.add(
        CalculationHistory(
          expression: state.expression + state.display,
          result: result,
          timestamp: DateTime.now(),
        ),
      );

      if (history.length > _maxHistoryLength) {
        history.removeAt(0);
      }

      await _saveHistory(history);

      emit(
        state.copyWith(
          display: result,
          expression: '',
          history: history,
          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(display: "Error", error: e.toString()));
    }
  }

  bool _isValidExpression(String expression) {
    if (expression.isEmpty) return false;

    final firstChar = expression[0];
    if (_isOperator(firstChar) && firstChar != '-') return false;

    final lastChar = expression[expression.length - 1];
    if (_isOperator(lastChar)) return false;

    return true;
  }

  String _evaluateExpression(String expression) {
    try {
      final parsedExpression = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/');

      final parser = GrammarParser();
      final expr = parser.parse(parsedExpression);
      final context = ContextModel();
      final evalResult = expr.evaluate(EvaluationType.REAL, context);

      if (evalResult.isInfinite || evalResult.isNaN) {
        throw Exception('Division by zero');
      }

      return _formatResult(evalResult);
    } on FormatException catch (e) {
      throw Exception('Invalid expression: ${e.message}');
    } catch (e) {
      throw Exception('Calculation error: ${e.toString()}');
    }
  }

  String _formatResult(double result) {
    if (result % 1 == 0) {
      return result.toInt().toString();
    } else {
      final resultStr = result.toStringAsFixed(10);
      return resultStr
          .replaceAll(RegExp(r'0*$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
  }

  bool _isOperator(String value) {
    return value == '+' || value == '-' || value == '×' || value == '÷';
  }

  void _onClearPressed(
    ClearPressed event,
    Emitter<CalculatorState> emit,
  ) async {
    emit(state.copyWith(display: "0", expression: ""));
  }

  void _onDeletePressed(DeletePressed event, Emitter<CalculatorState> emit) {
    if (state.hasError) {
      emit(state.copyWith(display: "0", expression: ""));
      return;
    }

    if (state.display.isNotEmpty) {
      if (state.display.length == 1 ||
          (state.display.length == 2 && state.display.startsWith('-'))) {
        emit(state.copyWith(display: '0'));
      } else {
        emit(
          state.copyWith(
            display: state.display.substring(0, state.display.length - 1),
          ),
        );
      }
    }
  }

  void _onToggleSignPressed(
    ToggleSignPressed event,
    Emitter<CalculatorState> emit,
  ) {
    if (state.hasError || state.display.isEmpty || state.display == '0') return;

    if (state.display.startsWith('-')) {
      emit(state.copyWith(display: state.display.substring(1)));
    } else {
      emit(state.copyWith(display: '-${state.display}'));
    }
  }
}
