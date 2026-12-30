import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_state.dart';
import '../models/produk.dart';

const hijau = Color(0xFF2E7D32);
const hijauTua = Color(0xFF1B5E20);
const hijauBg = Color(0xFFF1F8E9);
const hijauMuda = Color(0xFFE8F5E9);

BoxDecoration kotak([Color warna = Colors.white]) => BoxDecoration(
      color: warna,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFC8E6C9)),
      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))],
    );

AppBar headerHijau(String judul, [List<Widget>? aksi]) => AppBar(
      toolbarHeight: 70,
      foregroundColor: Colors.white,
      actions: aksi,
      flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [hijauTua, hijau]))),
      title: Text(judul, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );

Future<Uint8List?> ambilFoto([ImageSource sumber = ImageSource.camera]) async {
  final f = await ImagePicker()
      .pickImage(source: sumber, maxWidth: 1000, imageQuality: 75);
  return f?.readAsBytes();
}

const _dir = 'assets/images';
const fotoBawaan = {
  'MNU-01': '$_dir/penyet_paha_bawah.jpeg',
  'MNU-02': '$_dir/penyet_paha_atas.jpeg',
  'MNU-03': '$_dir/penyet_dada.jpeg',
  'MNU-04': '$_dir/bakar_paha_bawah.jpeg',
  'MNU-05': '$_dir/bakar_paha_atas.jpeg',
  'MNU-06': '$_dir/bakar_dada.jpeg',
  'TOP-01': '$_dir/nasi.jpeg',
  'TOP-02': '$_dir/kol.jpeg',
  'TOP-03': '$_dir/sambal.jpeg',
  'TOP-04': '$_dir/telur.jpeg',
  'TOP-05': '$_dir/tempe.jpeg',
  'TOP-06': '$_dir/tahu.jpeg',
  'TOP-07': '$_dir/indomie_goreng.jpeg',
  'TOP-08': '$_dir/indomie_rebus.jpeg',
  'TOP-09': '$_dir/indomie_sambal_ijo.jpeg',
  'MNM-01': '$_dir/sanqua.jpeg',
  'MNM-02': '$_dir/le_minerale.jpeg',
};

String? asetFoto(MenuStokItem m) =>
    detailMenu.containsKey(m.id) ? m.imagePath : m.imagePath ?? fotoBawaan[m.id];

// Catatan: class Varian sudah ada di app_state.dart, jadi tidak perlu dibuat ulang di sini.
class DetailMenu {
  DetailMenu(this.harga, this.foto, this.varian);
  int harga;
  Uint8List? foto;
  List<Varian> varian;
}

final Map<String, DetailMenu> detailMenu = {};

Widget gambarMenu(Uint8List? bytes, String? aset, double ukuran) {
  const kosong = ColoredBox(color: hijauMuda, child: Icon(Icons.restaurant, color: hijau));
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SizedBox(
      width: ukuran,
      height: ukuran,
      child: bytes != null
          ? Image.memory(bytes, fit: BoxFit.cover)
          : aset != null
              ? Image.asset(aset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => kosong)
              : kosong,
    ),
  );
}

class OwnerMenuTab extends StatefulWidget {
  // ignore: prefer_const_constructors_in_immutables
  OwnerMenuTab({super.key});
  @override
  State<OwnerMenuTab> createState() => _OwnerMenuTabState();
}

class _OwnerMenuTabState extends State<OwnerMenuTab> {
  String _filter = 'Semua', _cari = '';

  Future<void> _form([MenuStokItem? item]) async {
    await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        clipBehavior: Clip.antiAlias,
        builder: (_) => _FormMenu(item));
    setState(() {});
  }

  Future<void> _hapus(MenuStokItem m) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus ${m.nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ya == true) {
      setState(() {
        AppState.daftarStok.remove(m);
        detailMenu.remove(m.id);
      });
      await AppState.simpanMenuKeLokal(); // Simpan permanen ke HP
    }
  }

  @override
  Widget build(BuildContext context) {
    final tampil = AppState.daftarStok.where((m) =>
        (_filter == 'Semua' || m.kategori == _filter) &&
        m.nama.toLowerCase().contains(_cari.toLowerCase()));
    return Scaffold(
      backgroundColor: hijauBg,
      appBar: headerHijau('Kelola Menu & Harga'),
      floatingActionButton: FloatingActionButton.extended(
          backgroundColor: hijau,
          foregroundColor: Colors.white,
          onPressed: _form,
          icon: const Icon(Icons.add),
          label: const Text('Tambah Menu')),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 14, 14, 90), children: [
        TextField(
          onChanged: (v) => setState(() => _cari = v),
          decoration: InputDecoration(
              hintText: 'Cari menu',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30))),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final k in ['Semua', 'Menu Utama', 'Topping Tambahan'])
            ChoiceChip(
                label: Text(k),
                selected: _filter == k,
                selectedColor: const Color(0xFFC8E6C9),
                onSelected: (_) => setState(() => _filter = k)),
        ]),
        for (final m in tampil) _kartu(m),
      ]),
    );
  }

  Widget _kartu(MenuStokItem m) {
    final d = detailMenu[m.id];
    final foto = gambarMenu(d?.foto, asetFoto(m), 86);
    final daftarVarian = (d != null && d.varian.isNotEmpty) ? d.varian : m.varian;
    final hargaTampil = d?.harga ?? m.harga;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(10),
      decoration: kotak(m.tersedia ? Colors.white : const Color(0xFFF3F4F6)),
      child: Row(children: [
        m.tersedia
            ? foto
            : ColorFiltered(
                colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation), child: foto),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            if (daftarVarian.isNotEmpty)
              Text(daftarVarian.map((v) => v.nama).join(', '),
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            Text(formatRupiah(hargaTampil), style: const TextStyle(color: hijau, fontWeight: FontWeight.w600)),
            Row(children: [
              IconButton.filledTonal(onPressed: () => _form(m), icon: const Icon(Icons.edit, size: 18)),
              IconButton(
                  onPressed: () => _hapus(m),
                  icon: const Icon(Icons.delete_outline, color: Colors.red)),
            ]),
          ]),
        ),
        Column(children: [
          Switch(
              value: m.tersedia,
              activeTrackColor: hijau,
              onChanged: (v) async {
                setState(() => m.tersedia = v);
                await AppState.simpanMenuKeLokal(); // Simpan permanen ke HP
              }),
          Text(m.tersedia ? 'Tersedia' : 'Habis',
              style: TextStyle(fontSize: 12, color: m.tersedia ? hijau : Colors.red)),
        ]),
      ]),
    );
  }
}

class _FormMenu extends StatefulWidget {
  const _FormMenu(this.item);
  final MenuStokItem? item;
  @override
  State<_FormMenu> createState() => _FormMenuState();
}

class _FormMenuState extends State<_FormMenu> {
  final _key = GlobalKey<FormState>();
  late final _lama = detailMenu[widget.item?.id];
  late final _nama = TextEditingController(text: widget.item?.nama);
  late final _harga = TextEditingController(
      text: (_lama?.harga ?? widget.item?.harga ?? 0) > 0
          ? (_lama?.harga ?? widget.item?.harga).toString()
          : '');
  late String _kategori = widget.item?.kategori ?? 'Menu Utama';
  late bool _tersedia = widget.item?.tersedia ?? true;
  late Uint8List? _foto = _lama?.foto;
  late String? _aset = widget.item == null ? null : asetFoto(widget.item!);
  late final List<Varian> _sub = [
    for (final v in (_lama?.varian ?? widget.item?.varian ?? <Varian>[]))
      Varian(v.nama, v.foto)
  ];

  InputDecoration _hias(String label, IconData ikon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(ikon, color: hijau),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Widget _pilihFoto(Uint8List? bytes, String? aset, ValueChanged<Uint8List> ambil, VoidCallback hapus) =>
      Row(children: [
        gambarMenu(bytes, aset, 64),
        const SizedBox(width: 8),
        TextButton.icon(
          icon: const Icon(Icons.camera_alt),
          label: Text(bytes == null && aset == null ? 'Tambah Foto' : 'Ganti'),
          onPressed: () async {
          final sumber = await showModalBottomSheet<ImageSource>(
            context: context,
            builder: (c) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: hijau),
                  title: const Text('Kamera'),
                  onTap: () => Navigator.pop(c, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library, color: hijau),
                  title: const Text('Galeri'),
                  onTap: () => Navigator.pop(c, ImageSource.gallery),
                ),
              ]),
            ),
          );
          if (sumber == null) return;
          final b = await ambilFoto(sumber);
          if (b != null && mounted) setState(() => ambil(b));
        },
        ),
        if (bytes != null || aset != null)
          TextButton(
              onPressed: () => setState(hapus),
              child: const Text('Hapus Foto', style: TextStyle(color: Colors.red))),
      ]);

  Future<void> _simpan() async {
    if (!_key.currentState!.validate()) return;
    final id = widget.item?.id ?? 'MNU-${DateTime.now().millisecondsSinceEpoch}';
    final hargaBaru = int.parse(_harga.text);
    final varianBersih = _sub.where((v) => v.nama.trim().isNotEmpty).toList();

    final baru = MenuStokItem(
      id: id,
      nama: _nama.text.trim(),
      deskripsi: widget.item?.deskripsi ?? '',
      kategori: _kategori,
      imagePath: _aset,
      tersedia: _tersedia,
      harga: hargaBaru,
      varian: varianBersih,
    );

    final i = AppState.daftarStok.indexWhere((e) => e.id == id);
    i < 0 ? AppState.daftarStok.add(baru) : AppState.daftarStok[i] = baru;
    detailMenu[id] = DetailMenu(hargaBaru, _foto, varianBersih);

    await AppState.simpanMenuKeLokal(); // Simpan permanen ke HP
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _key,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              color: hijau,
              padding: const EdgeInsets.all(18),
              child: Text(widget.item == null ? 'Tambah Menu Baru' : 'Edit Menu',
                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
                Wrap(spacing: 8, children: [
                  for (final k in ['Menu Utama', 'Topping Tambahan'])
                    ChoiceChip(
                        label: Text(k),
                        selected: _kategori == k,
                        selectedColor: const Color(0xFFC8E6C9),
                        onSelected: (_) => setState(() => _kategori = k)),
                ]),
                _pilihFoto(_foto, _aset, (b) => _foto = b, () {
                  _foto = null;
                  _aset = null;
                }),
                TextFormField(
                    controller: _nama,
                    decoration: _hias('Nama Menu', Icons.restaurant_menu),
                    validator: (v) => v!.trim().isEmpty ? 'Nama wajib diisi' : null),
                TextFormField(
                    controller: _harga,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _hias('Harga (Rp)', Icons.payments),
                    validator: (v) => (int.tryParse(v!) ?? 0) <= 0 ? 'Harga wajib diisi' : null),
                const Text('Sub Menu / Varian (contoh: Pedas, Dingin, Panas)',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final v in _sub)
                  Container(
                    key: ObjectKey(v),
                    padding: const EdgeInsets.all(10),
                    decoration: kotak(hijauBg),
                    child: Column(children: [
                      Row(children: [
                        Expanded(
                            child: TextFormField(
                                initialValue: v.nama,
                                decoration: _hias('Nama Sub Menu / Varian', Icons.label),
                                onChanged: (t) => v.nama = t)),
                        IconButton(
                            onPressed: () => setState(() => _sub.remove(v)),
                            icon: const Icon(Icons.close, color: Colors.red)),
                      ]),
                      _pilihFoto(v.foto, null, (b) => v.foto = b, () => v.foto = null),
                    ]),
                  ),
                OutlinedButton.icon(
                    onPressed: () => setState(() => _sub.add(Varian('', null))),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Sub Menu / Varian')),
                SwitchListTile(
                    title: Text(_tersedia ? 'Tersedia' : 'Habis'),
                    value: _tersedia,
                    activeTrackColor: hijau,
                    onChanged: (v) => setState(() => _tersedia = v)),
                FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: hijau, minimumSize: const Size.fromHeight(50)),
                    onPressed: _simpan,
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Menu')),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}