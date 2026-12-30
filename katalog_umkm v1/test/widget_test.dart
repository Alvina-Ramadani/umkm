import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_umkm/models/produk.dart';

void main() {
  test('format rupiah', () {
    expect(formatRupiah(13000), 'Rp 13.000');
  });
}