import 'package:excel/excel.dart' as xl;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/app_state.dart';
import '../models/produk.dart';
import 'owner_ekspor_view.dart';
import 'owner_menu_tab.dart';

class Pengeluaran {
  Pengeluaran(this.nama, this.nominal, this.kategori, this.tanggal, [this.nota]);
  String nama, kategori;
  int nominal;
  DateTime tanggal;
  Uint8List? nota;
}

final _now = DateTime.now();
final _ini = DateTime(_now.year, _now.month, _now.day);
DateTime _lalu(int n) => DateTime(_ini.year, _ini.month, _ini.day - n);
const _bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const _hr = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
String tgl(DateTime d) => '${d.day} ${_bln[d.month - 1]} ${d.year}';
String rp(int n) => n < 0 ? '-${formatRupiah(-n)}' : formatRupiah(n);
const _emoji = {'Bahan Baku': '🍗', 'Bumbu & Sayur': '🌶️', 'Gas/Minyak': '🔥', 'Lainnya': '📦'};

// Data contoh
final daftarKeluar = <Pengeluaran>[
  Pengeluaran('Belanja Ayam & Bumbu', 200000, 'Bahan Baku', _ini),
  Pengeluaran('Beli Gas LPG', 50000, 'Gas/Minyak', _ini),
  Pengeluaran('Belanja Sayur', 180000, 'Bumbu & Sayur', _lalu(1)),
];
final _masukLama = {_lalu(1): 490000, _lalu(2): 515000, _lalu(3): 460000};

List<Pesanan> get _selesai => AppState.daftarPesanan.where((p) => p.status == 'Selesai').toList();
int _total(Iterable<Pesanan> l) => l.fold(0, (s, p) => s + p.totalHarga);
int masuk(DateTime d) =>
    d == _ini ? AppState.baseOmzetSelesai + _total(_selesai) : _masukLama[d] ?? 0;
int keluar(DateTime d) =>
    daftarKeluar.where((e) => e.tanggal == d).fold(0, (s, e) => s + e.nominal);

int siklus = 2, tanggalTutup = 25;
TimeOfDay jamRekap = const TimeOfDay(hour: 22, minute: 0);

(DateTime, DateTime) periode() {
  final y = _ini.year, m = _ini.month, d = _ini.day;
  if (siklus == 0) return (_ini, _ini);
  if (siklus == 1) {
    final s = d - _ini.weekday + 1;
    return (DateTime(y, m, s), DateTime(y, m, s + 6));
  }
  if (siklus == 3) return (DateTime(y), DateTime(y, 12, 31));
  if (tanggalTutup == 0) return (DateTime(y, m), DateTime(y, m + 1, 0));
  final b = d > tanggalTutup ? m + 1 : m;
  return (DateTime(y, b - 1, tanggalTutup + 1), DateTime(y, b, tanggalTutup));
}

List<DateTime> hariPeriode() {
  final (a, b) = periode();
  final s = {_ini, ..._masukLama.keys, ...daftarKeluar.map((e) => e.tanggal)};
  return s.where((d) => !d.isBefore(a) && !d.isAfter(b)).toList()..sort((x, y) => y.compareTo(x));
}

Widget _kartu(Widget child, {Color warna = Colors.white, VoidCallback? tap}) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: kotak(warna),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: tap,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ),
    );

Widget _angka(String label, int n, Color warna, [String? ket]) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: warna.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          FittedBox(
            child: Text(rp(n),
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: warna)),
          ),
          if (ket != null) Text(ket, style: const TextStyle(fontSize: 11)),
        ]),
      ),
    );

Widget _judul(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)));

Widget _tombol(String t, IconData i, VoidCallback f) => FilledButton.icon(
    style: FilledButton.styleFrom(backgroundColor: hijau, minimumSize: const Size.fromHeight(50)),
    onPressed: f,
    icon: Icon(i),
    label: Text(t));

Widget _halaman(String judul, List<Widget> isi, [List<Widget>? aksi]) => Scaffold(
      backgroundColor: hijauBg,
      appBar: headerHijau(judul, aksi),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(14), children: isi)),
    );

class OwnerLaporanTab extends StatefulWidget {
  // ignore: prefer_const_constructors_in_immutables
  OwnerLaporanTab({super.key});
  @override
  State<OwnerLaporanTab> createState() => _UtamaState();
}

class _UtamaState extends State<OwnerLaporanTab> {
  Future<void> _buka(Widget w) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    setState(() {});
  }

  Widget _menu(String emoji, String judul, String ket, Widget tujuan) => _kartu(
        Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(ket, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: hijau),
        ]),
        tap: () => _buka(tujuan),
      );

  @override
  Widget build(BuildContext context) {
    final (a, b) = periode();
    final qris = _selesai.where((p) => p.metodeBayar.toUpperCase().contains('QRIS'));
    final lain = _selesai.where((p) => !p.metodeBayar.toUpperCase().contains('QRIS'));
    // saldo contoh: 13 transaksi QRIS dan 6 tunai
    final nQris = 13 + qris.length, nLain = 6 + lain.length;
    return _halaman('Laporan & Keuangan', [
      _kartu(
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('📅 ${tgl(a)} – ${tgl(b)}'),
          const Divider(),
          const Text('💰 Total Omzet Masuk Hari Ini'),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: masuk(_ini)),
            duration: const Duration(milliseconds: 900),
            builder: (_, v, _) => Text(rp(v),
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: hijau)),
          ),
          Text('${nQris + nLain} transaksi sukses'),
          const SizedBox(height: 10),
          Row(children: [
            _angka('💳 QRIS Lunas', 360500 + _total(qris), hijauTua, '$nQris transaksi'),
            const SizedBox(width: 10),
            _angka('💵 Tunai / Transfer', 135000 + _total(lain), Colors.orange.shade900,
                '$nLain transaksi'),
          ]),
        ]),
      ),
      _menu('📊', 'Rekap Keuangan', 'Laba bersih dan rincian per hari', const _Rekap()),
      _menu('📗', 'Buku Kas & Laba Bersih',
          '+${rp(masuk(_ini))} masuk • -${rp(keluar(_ini))} keluar', _Harian(_ini)),
      _menu('🧾', 'Riwayat Transaksi & Cetak Struk', '${_selesai.length} order terbaru',
          const _Riwayat()),
      _menu('📥', 'Unduh Rekap (Excel / PDF)', 'Pratinjau lalu unduh', const _Ekspor()),
    ], [
      IconButton(
          tooltip: 'Atur siklus rekap',
          icon: const Icon(Icons.settings),
          onPressed: () => _buka(const _Siklus())),
    ]);
  }
}

class _Rekap extends StatefulWidget {
  const _Rekap();
  @override
  State<_Rekap> createState() => _RekapState();
}

class _RekapState extends State<_Rekap> {
  @override
  Widget build(BuildContext context) {
    final hari = hariPeriode();
    final (a, b) = periode();
    final m = hari.fold(0, (s, d) => s + masuk(d));
    final k = hari.fold(0, (s, d) => s + keluar(d));
    return _halaman('Laporan Keuangan & Rekap', [
      SegmentedButton<int>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
            selectedBackgroundColor: hijau, selectedForegroundColor: Colors.white),
        segments: [
          for (final (i, t) in ['Harian', 'Mingguan', 'Bulanan', 'Tahunan'].indexed)
            ButtonSegment(value: i, label: FittedBox(child: Text(t))),
        ],
        selected: {siklus},
        onSelectionChanged: (s) => setState(() => siklus = s.first),
      ),
      const SizedBox(height: 12),
      _kartu(Text('📅 Siklus Aktif: ${tgl(a)} – ${tgl(b)}'), warna: hijauMuda),
      _kartu(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('📈 Laba Bersih Periode Ini'),
        Text(rp(m - k),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: hijau)),
        const SizedBox(height: 8),
        Row(children: [
          _angka('Total Masuk', m, hijau),
          const SizedBox(width: 10),
          _angka('Total Keluar', k, Colors.red.shade700),
        ]),
      ])),
      _judul('Rekap per hari (ketuk untuk detail)'),
      for (final d in hari)
        _kartu(
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${_hr[d.weekday - 1]}, ${tgl(d)}${d == _ini ? " (Hari Ini)" : ""}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Masuk +${rp(masuk(d))}', style: const TextStyle(color: hijau)),
                Text('Keluar -${rp(keluar(d))}', style: const TextStyle(color: Colors.red)),
                Text('Laba ${rp(masuk(d) - keluar(d))}'),
              ]),
            ),
            const Icon(Icons.chevron_right, color: hijau),
          ]),
          tap: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => _Harian(d)));
            setState(() {});
          },
        ),
      _tombol('Preview & Unduh (PDF / Excel)', Icons.download,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _Ekspor()))),
    ]);
  }
}

class _Harian extends StatefulWidget {
  const _Harian(this.hari);
  final DateTime hari;
  @override
  State<_Harian> createState() => _HarianState();
}

class _HarianState extends State<_Harian> {
  Future<void> _form([Pengeluaran? p]) async {
    await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        clipBehavior: Clip.antiAlias,
        builder: (_) => _FormKeluar(p, widget.hari));
    setState(() {});
  }

  Widget _baris(IconData i, Color c, String judul, String ket, String nilai, [VoidCallback? tap]) =>
      _kartu(
        Row(children: [
          CircleAvatar(backgroundColor: c.withValues(alpha: .12), child: Icon(i, color: c)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(ket, style: const TextStyle(fontSize: 12)),
            ]),
          ),
          Text(nilai, style: TextStyle(color: c, fontWeight: FontWeight.bold)),
          if (tap != null) const Icon(Icons.edit, size: 16),
        ]),
        tap: tap,
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.hari;
    final belanja = daftarKeluar.where((e) => e.tanggal == d).toList();
    return _halaman('Rincian ${tgl(d)}', [
      _kartu(Row(spacing: 6, children: [
        _angka('Masuk', masuk(d), hijau),
        _angka('Keluar', keluar(d), Colors.red.shade700),
        _angka('Laba', masuk(d) - keluar(d), hijauTua),
      ])),
      _judul('Pemasukan Penjualan'),
      if (d == _ini) ...[
        for (final p in _selesai)
          _baris(Icons.north_east, hijau, '${p.id} • ${p.namaPelanggan}',
              '${p.waktu} • ${p.metodeBayar}', '+${rp(p.totalHarga)}'),
        _baris(Icons.receipt, hijau, 'Transaksi lainnya', '19 order',
            '+${rp(AppState.baseOmzetSelesai)}'),
      ] else
        _baris(Icons.north_east, hijau, 'Total penjualan', tgl(d), '+${rp(masuk(d))}'),
      _judul('Pengeluaran Belanja (${belanja.length} catatan)'),
      for (final e in belanja)
        _baris(Icons.south_west, Colors.red.shade700, '${_emoji[e.kategori]} ${e.nama}',
            '${e.kategori}${e.nota == null ? "" : " • ada nota"}', '-${rp(e.nominal)}',
            () => _form(e)),
      _tombol('Catat Pengeluaran', Icons.add, _form),
    ]);
  }
}

class _FormKeluar extends StatefulWidget {
  const _FormKeluar(this.lama, this.hari);
  final Pengeluaran? lama;
  final DateTime hari;
  @override
  State<_FormKeluar> createState() => _FormKeluarState();
}

class _FormKeluarState extends State<_FormKeluar> {
  final _key = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.lama?.nama);
  late final _nominal = TextEditingController(text: widget.lama?.nominal.toString());
  late String _kat = widget.lama?.kategori ?? 'Bahan Baku';
  late DateTime _tgl = widget.lama?.tanggal ?? widget.hari;
  late Uint8List? _nota = widget.lama?.nota;

  @override
  void dispose() {
    _nama.dispose();
    _nominal.dispose();
    super.dispose();
  }

  InputDecoration _hias(String l, IconData i) => InputDecoration(
      labelText: l,
      prefixIcon: Icon(i, color: hijau),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Future<void> _foto(ImageSource s) async {
    final b = await ambilFoto(s);
    if (b != null && mounted) setState(() => _nota = b);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                color: hijau,
                padding: const EdgeInsets.all(18),
                child: const Text('Catat Pengeluaran Belanja',
                    style: TextStyle(
                        color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                  Wrap(spacing: 8, children: [
                    for (final k in _emoji.entries)
                      ChoiceChip(
                          label: Text('${k.value} ${k.key}'),
                          selected: _kat == k.key,
                          selectedColor: const Color(0xFFC8E6C9),
                          onSelected: (_) => setState(() => _kat = k.key)),
                  ]),
                  TextFormField(
                      controller: _nama,
                      decoration: _hias('Nama Pengeluaran', Icons.shopping_bag),
                      validator: (v) => v!.trim().isEmpty ? 'Wajib diisi' : null),
                  TextFormField(
                      controller: _nominal,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _hias('Nominal (Rp)', Icons.payments),
                      validator: (v) => (int.tryParse(v!) ?? 0) <= 0 ? 'Isi nominal' : null),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event),
                    label: Text(tgl(_tgl)),
                    onPressed: () async {
                      final t = await showDatePicker(
                          context: context,
                          initialDate: _tgl,
                          firstDate: DateTime(2025),
                          lastDate: _ini);
                      if (t != null && mounted) setState(() => _tgl = t);
                    },
                  ),
                  const Text('Foto Nota (opsional)'),
                  if (_nota != null) ...[
                    ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(_nota!, height: 150, fit: BoxFit.cover)),
                    TextButton(
                        onPressed: () => setState(() => _nota = null),
                        child: const Text('Hapus Foto', style: TextStyle(color: Colors.red))),
                  ],
                  Row(spacing: 10, children: [
                    Expanded(
                        child: OutlinedButton.icon(
                            onPressed: () => _foto(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Kamera'))),
                    Expanded(
                        child: OutlinedButton.icon(
                            onPressed: () => _foto(ImageSource.gallery),
                            icon: const Icon(Icons.photo),
                            label: const Text('Galeri'))),
                  ]),
                  _tombol('Simpan Pengeluaran', Icons.save, () {
                    if (!_key.currentState!.validate()) return;
                    daftarKeluar.remove(widget.lama);
                    daftarKeluar.add(Pengeluaran(
                        _nama.text.trim(), int.parse(_nominal.text), _kat, _tgl, _nota));
                    Navigator.pop(context);
                  }),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _Siklus extends StatefulWidget {
  const _Siklus();
  @override
  State<_Siklus> createState() => _SiklusState();
}

class _SiklusState extends State<_Siklus> {
  int _s = siklus, _t = tanggalTutup;
  TimeOfDay _jam = jamRekap;

  @override
  Widget build(BuildContext context) => _halaman('Atur Siklus Rekap', [
        _judul('Pilih Frekuensi Rekap Otomatis'),
        for (final (i, x) in [
          ('☀️ Per Hari', 'Setiap tutup warung'),
          ('🗓️ Per Minggu', 'Setiap hari Minggu'),
          ('📅 Per Bulan', 'Sesuai tanggal tutup buku'),
          ('💼 Per Tahun', 'Setiap 31 Desember'),
        ].indexed)
          _kartu(
            Row(children: [
              Icon(_s == i ? Icons.radio_button_checked : Icons.radio_button_off, color: hijau),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(x.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(x.$2, style: const TextStyle(fontSize: 12)),
                ]),
              ),
              if (_s == i) const Chip(label: Text('Dipilih')),
            ]),
            warna: _s == i ? hijauMuda : Colors.white,
            tap: () => setState(() => _s = i),
          ),
        if (_s == 2) ...[
          _judul('Tanggal Tutup Buku'),
          Wrap(spacing: 8, children: [
            for (final t in [1, 15, 25, 0])
              ChoiceChip(
                  label: Text(t == 0 ? 'Akhir Bulan' : 'Tanggal $t'),
                  selected: _t == t,
                  onSelected: (_) => setState(() => _t = t)),
          ]),
          const SizedBox(height: 12),
        ],
        _kartu(Text('⏰ Jam Rekap: ${_jam.format(context)}'), tap: () async {
          final t = await showTimePicker(context: context, initialTime: _jam);
          if (t != null && mounted) setState(() => _jam = t);
        }),
        _tombol('Simpan Pengaturan Siklus', Icons.check_circle, () {
          siklus = _s;
          tanggalTutup = _t;
          jamRekap = _jam;
          Navigator.pop(context);
        }),
      ]);
}

class _Riwayat extends StatelessWidget {
  const _Riwayat();

  Future<void> _cetak(Pesanan p) async {
    final doc = pw.Document()
      ..addPage(pw.Page(
        pageFormat: PdfPageFormat.roll80,
        build: (_) => pw.Column(children: [
          pw.Text('WARUNG POJOK'),
          pw.Text('${p.id} - ${p.namaPelanggan} - ${p.waktu}'),
          pw.Divider(),
          for (final i in p.items)
            pw.Text('${i.jumlah}x ${i.namaProduk}  ${rp(i.jumlah * i.hargaSatuan)}'),
          pw.Divider(),
          pw.Text('TOTAL ${rp(p.totalHarga)} (${p.metodeBayar})'),
        ]),
      ));
    await Printing.layoutPdf(onLayout: (_) => doc.save());
  }

  @override
  Widget build(BuildContext context) => _halaman('Riwayat & Cetak Struk', [
        if (_selesai.isEmpty) const Center(child: Text('Belum ada order selesai')),
        for (final p in _selesai)
          _kartu(Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p.id} • ${p.namaPelanggan}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${p.waktu} • ${p.metodeBayar} • ${rp(p.totalHarga)}'),
              ]),
            ),
            IconButton.filledTonal(onPressed: () => _cetak(p), icon: const Icon(Icons.print)),
          ])),
      ]);
}

class _Ekspor extends StatelessWidget {
  const _Ekspor();

  List<List<Object>> get _data {
    final h = hariPeriode();
    final m = h.fold(0, (s, d) => s + masuk(d)), k = h.fold(0, (s, d) => s + keluar(d));
    return [
      ['Tanggal', 'Masuk (Rp)', 'Keluar (Rp)', 'Laba (Rp)'],
      for (final d in h) [tgl(d), masuk(d), keluar(d), masuk(d) - keluar(d)],
      ['Total', m, k, m - k],
    ];
  }

  String get _nama {
    final (a, b) = periode();
    return 'Laporan Keuangan Warung Pojok ${tgl(a)} - ${tgl(b)}';
  }

  Future<void> _pdf() async {
    final doc = pw.Document()
      ..addPage(pw.MultiPage(
          build: (_) =>
              [pw.Header(text: _nama), pw.TableHelper.fromTextArray(data: _data)]));
    await Printing.sharePdf(bytes: await doc.save(), filename: 'laporan.pdf');
  }

  Future<void> _excel() async {
    final buku = xl.Excel.createExcel();
    for (final r in _data) {
      buku['Sheet1'].appendRow(
          [for (final v in r) v is int ? xl.IntCellValue(v) : xl.TextCellValue('$v')]);
    }
    final file = XFile.fromData(Uint8List.fromList(buku.encode()!),
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    await SharePlus.instance
        .share(ShareParams(files: [file], fileNameOverrides: ['laporan.xlsx']));
  }

  @override
  Widget build(BuildContext context) =>
      PratinjauEkspor(judul: _nama, baris: _data, onPdf: _pdf, onExcel: _excel);
}