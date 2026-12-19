import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../domain/entities/history.dart';

class DetailHistoryPage extends StatefulWidget {
  final History history;
  const DetailHistoryPage({super.key, required this.history});

  @override
  State<DetailHistoryPage> createState() => _DetailHistoryPageState();
}

class _DetailHistoryPageState extends State<DetailHistoryPage> {
  int _selectedTab = 0;

  String getAnalisis(String label) {
    if (label.contains('plastic') || label.contains('polythene')) {
      return "Terdeteksi dominasi sampah plastik. Permukaan air terlihat dipenuhi material anorganik yang sulit terurai. Saran: Lakukan pembersihan mekanis menggunakan jaring sampah di area ini.";
    } else if (label.contains('chemical')) {
      return "Terdeteksi indikasi pencemaran kimia. Warna air mungkin berubah akibat limbah. Saran: Hindari kontak langsung dan laporkan ke dinas lingkungan untuk uji lab.";
    } else if (label.contains('natural')) {
      return "Kondisi air terpantau relatif alami/organik. Dominasi vegetasi atau ganggang. Saran: Pemantauan rutin tetap diperlukan agar ekosistem seimbang.";
    } else {
      return "Terdeteksi campuran sampah (mixed). Saran: Diperlukan penanganan menyeluruh (organik dan anorganik).";
    }
  }

  Color getColorForClass(String className) {
    switch (className) {
      case 'Algae_Pollution':
        return Colors.green;
      case 'chemical_pollution':
        return Colors.purple;
      case 'mixed_pollution':
        return Colors.orange;
      case 'natural_polution':
        return Colors.blue;
      case 'plastic_pollution':
        return Colors.red;
      case 'polythene_pollution':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> probs = jsonDecode(widget.history.probabilities);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Analisis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.black12,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: _selectedTab == 0
                    ? Image.file(File(widget.history.imagePath),
                        fit: BoxFit.cover)
                    : _selectedTab == 1
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              -1, 0, 0, 0, 255,
                              0, -1, 0, 0, 255,
                              0, 0, -1, 0, 255,
                              0, 0, 0, 1, 0,
                            ]),
                            child: Image.file(File(widget.history.imagePath),
                                fit: BoxFit.cover),
                          )
                        : ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.33, 0.33, 0.33, 0, 0,
                              0.33, 0.33, 0.33, 0, 0,
                              0.33, 0.33, 0.33, 0, 0,
                              0, 0, 0, 1, 0,
                            ]),
                            child: Image.file(File(widget.history.imagePath),
                                fit: BoxFit.cover),
                          ),
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 4)
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildClickableTab("Asli", 0),
                  _buildClickableTab("Edge", 1),
                  _buildClickableTab("Threshold", 2),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.history.label,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(
                      '${(widget.history.confidence * 100).toStringAsFixed(2)}%',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const Divider(height: 30),
            const Text("Distribusi Probabilitas (Stacked Bar):",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: probs.entries.map((e) {
                double val = (e.value as num).toDouble();
                if (val < 0.01) return const SizedBox();
                return Expanded(
                  flex: (val * 1000).toInt(),
                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      color: getColorForClass(e.key),
                      borderRadius: BorderRadius.horizontal(
                        left: e.key == probs.keys.first
                            ? const Radius.circular(5)
                            : Radius.zero,
                        right: e.key == probs.keys.last
                            ? const Radius.circular(5)
                            : Radius.zero,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 5,
              children: probs.entries.map((e) {
                final val = (e.value as num).toDouble();
                if (val < 0.01) return const SizedBox();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        width: 12,
                        height: 12,
                        color: getColorForClass(e.key)),
                    const SizedBox(width: 4),
                    Text(
                        '${e.key} (${(val * 100).toStringAsFixed(1)}%)',
                        style: const TextStyle(fontSize: 10)),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text("Detail Persentase:",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...probs.entries.map((e) {
              final val = (e.value as num).toDouble();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.key, style: const TextStyle(fontSize: 12)),
                          Text('${(val * 100).toStringAsFixed(2)}%',
                              style: const TextStyle(fontSize: 12)),
                        ]),
                    LinearProgressIndicator(
                        value: val,
                        minHeight: 5,
                        backgroundColor: Colors.grey[300],
                        color: getColorForClass(e.key)),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Analisis Gambar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(getAnalisis(widget.history.label),
                        style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text("Waktu: ${widget.history.timestamp}",
                style: const TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildClickableTab(String text, int index) {
    bool isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.cyan : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(text,
            style: TextStyle(
                color: isActive ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}