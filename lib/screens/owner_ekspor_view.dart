import 'package:flutter/material.dart';
import '../models/produk.dart';
import 'owner_menu_tab.dart';

class PratinjauEkspor extends StatefulWidget {
  const PratinjauEkspor(
      {super.key, required this.judul, required this.baris, required this.onPdf, required this.onExcel});
  final String judul;
  final List<List<Object>> baris;
  final VoidCallback onPdf, onExcel;
  @override
  State<PratinjauEkspor> createState() => _PratinjauEksporState();
}

class _PratinjauEksporState extends State<PratinjauEkspor> {
  bool _pdf = true;

  String _angka(Object v) => v is int ? formatRupiah(v).replaceFirst('Rp ', '') : '$v';

  Widget _ringkas(String label, Object nilai, Color warna, [double ukuran = 15]) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label),
          Text(formatRupiah(nilai as int),
              style: TextStyle(fontSize: ukuran, fontWeight: FontWeight.bold, color: warna)),
        ]),
      );

  Widget _tabel() => Table(
        border: TableBorder.all(color: const Color(0xFFC8E6C9)),
        children: [
          if (!_pdf)
            TableRow(
              decoration: const BoxDecoration(color: Color(0xFFE5E7EB)),
              children: [for (final h in ['A', 'B', 'C', 'D']) Center(child: Text(h))],
            ),
          for (var i = 0; i < widget.baris.length; i++)
            TableRow(
              decoration: BoxDecoration(
                color: i == 0 || i == widget.baris.length - 1
                    ? hijauMuda
                    : (i.isEven ? hijauBg : Colors.white),
              ),
              children: [
                for (var j = 0; j < 4; j++)
                  Padding(
                    padding: const EdgeInsets.all(7),
                    child: Text(
                      _angka(widget.baris[i][j]),
                      textAlign: j == 0 ? TextAlign.left : TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            i == 0 || i == widget.baris.length - 1 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final total = widget.baris.last;
    return Scaffold(
      backgroundColor: hijauBg,
      appBar: headerHijau('Pratinjau Ekspor Laporan'),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, icon: Icon(Icons.picture_as_pdf), label: Text('PDF Report')),
            ButtonSegment(value: false, icon: Icon(Icons.table_view), label: Text('Excel Sheet')),
          ],
          selected: {_pdf},
          onSelectionChanged: (s) => setState(() => _pdf = s.first),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Container(
            key: ValueKey(_pdf),
            padding: const EdgeInsets.all(16),
            decoration: kotak(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.restaurant_menu, color: hijau, size: 34),
              Text(widget.judul,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Divider(height: 28, thickness: 2, color: hijau),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: kotak(hijauBg),
                child: Column(children: [
                  _ringkas('Total Pemasukan', total[1], Colors.black87),
                  _ringkas('Total Pengeluaran', total[2], Colors.red.shade700),
                  const Divider(),
                  _ringkas('Laba Bersih', total[3], hijau, 20),
                ]),
              ),
              const SizedBox(height: 16),
              const Text('Tabel Rekapitulasi Harian', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _tabel(),
              const SizedBox(height: 12),
              const Text('Dibuat otomatis oleh Sistem Warung Pojok',
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: _pdf ? hijauTua : hijau, minimumSize: const Size.fromHeight(52)),
          onPressed: _pdf ? widget.onPdf : widget.onExcel,
          icon: const Icon(Icons.download),
          label: Text(_pdf ? 'Download File PDF' : 'Download File Excel'),
        ),
      ]),
    );
  }
}