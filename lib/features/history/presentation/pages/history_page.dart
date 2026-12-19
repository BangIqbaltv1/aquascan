import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/history_cubit.dart';
import '../cubit/history_state.dart';
import 'detail_history_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Deteksi'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<HistoryCubit>().load(),
          )
        ],
      ),
      body: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.histories.isEmpty) {
            return const Center(child: Text('Belum ada riwayat deteksi.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: state.histories.length,
            itemBuilder: (context, index) {
              final item = state.histories[index];
              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              DetailHistoryPage(history: item)),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: item.label.contains('natural')
                        ? Colors.green
                        : Colors.orange,
                    child: const Icon(Icons.water_drop, color: Colors.white),
                  ),
                  title: Text(item.label,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'Akurasi: ${(item.confidence * 100).toStringAsFixed(2)}%\nWaktu: ${item.timestamp}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}