import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_calculator_bloc/bloc/history/history_bloc.dart';
import 'package:flutter_calculator_bloc/bloc/history/history_event.dart';
import 'package:flutter_calculator_bloc/bloc/history/history_state.dart';
import '../models/calculation_history.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (context) => HistoryBloc()..add(LoadHistory()),
        child: const History(),
      ),
    );
  }
}

class History extends StatelessWidget {
  const History({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
          state.history;
          if (state.history.isEmpty) {
            return Scaffold(
              appBar: AppBar(title: const Text('Calculation History')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.history, size: 48, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('No history available'),
                  ],
                ),
              ),
            );
          }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Calculation History'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_sweep),
                tooltip: 'Clear all history',
                onPressed: () {
                  final historyBloc = BlocProvider.of<HistoryBloc>(context);
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear History'),
                      content: const Text(
                        'Are you sure you want to clear all history?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            historyBloc.add(ClearHistory());
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Clear',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: state.history.length,
            separatorBuilder: (context, index) => const Divider(height: 5),
            itemBuilder: (context, index) => _buildHistoryItem(
              state.history.reversed.toList()[index],
              index,
              context,
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(
    CalculationHistory history,
    int index,
    BuildContext context,
  ) {
    return Dismissible(
      key: Key('${history.timestamp.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await _showDeleteConfirmationDialog(context);
      },
      onDismissed: (direction) {
      },
      child: Card(
        elevation: 2,
        child: ListTile(
          title: Text(
            history.expression,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text('= ${history.result}'),
          trailing: Text(
            _formatTime(history.timestamp),
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
