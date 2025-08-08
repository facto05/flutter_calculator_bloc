import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_calculator_bloc/bloc/calculator/calculator_event.dart';
import 'package:flutter_calculator_bloc/pages/history_page.dart';

import '../bloc/calculator/calculator_bloc.dart';
import '../bloc/calculator/calculator_state.dart';

class CalculatorBlocPage extends StatelessWidget {
  const CalculatorBlocPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (context) => CalculatorBloc(),
    child: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.bottomRight,
              child: BlocBuilder<CalculatorBloc, CalculatorState>(
                builder: (context, state) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        state.expression,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                         state.display,
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 4,
            children: [
              _buildButton('C', Colors.red, context),
              _buildButton('±', Colors.blue, context),
              _buildButton('⌫', Colors.blue, context),
              _buildButton('÷', Colors.blue, context),
              _buildButton('7', Colors.black, context),
              _buildButton('8', Colors.black, context),
              _buildButton('9', Colors.black, context),
              _buildButton('×', Colors.blue, context),
              _buildButton('4', Colors.black, context),
              _buildButton('5', Colors.black, context),
              _buildButton('6', Colors.black, context),
              _buildButton('-', Colors.blue, context),
              _buildButton('1', Colors.black, context),
              _buildButton('2', Colors.black, context),
              _buildButton('3', Colors.black, context),
              _buildButton('+', Colors.blue, context),
              _buildButton('00', Colors.black, context),
              _buildButton('0', Colors.black, context),
              _buildButton('.', Colors.black, context),
              _buildButton('=', Colors.green, context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, Color color, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: const CircleBorder(),
          padding: const EdgeInsets.all(20),
        ),
        onPressed: () {
          final calculatorBloc = context.read<CalculatorBloc>();
          switch (text) {
            case 'C':
              calculatorBloc.add(ClearPressed());
              break;
            case '⌫':
              calculatorBloc.add(DeletePressed());
              break;
            case '±':
              calculatorBloc.add(ToggleSignPressed());
              break;
            case '=':
              calculatorBloc.add(EqualsPressed());
              break;
            case '.':
              calculatorBloc.add(DecimalPressed());
              break;
            case '+':
            case '-':
            case '×':
            case '÷':
              calculatorBloc.add(OperatorPressed(text));
              break;
            default:
              calculatorBloc.add(NumberPressed(text));
          }
        },
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}