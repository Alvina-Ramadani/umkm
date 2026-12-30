import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/warjok_icon.jpg',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) => const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFFC8E6C9),
                  child: Icon(Icons.fastfood_rounded, size: 50, color: Color(0xFF2E7D32)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Warung Pojok',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Kuliner Pedas & Minuman Kekinian',
              style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoBox(Icons.calendar_today, '2019', 'Berdiri Sejak'),
                _buildInfoBox(Icons.restaurant, 'Food', 'Aneka Makanan'),
                _buildInfoBox(Icons.local_cafe, 'Drink', 'Aneka Minuman'),
              ],
            ),
            const SizedBox(height: 20),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mengenal Warung Pojok',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Hadir sejak 2019, Warung Pojok menjadi salah satu pilihan kuliner yang menghadirkan beragam makanan dan minuman dengan pilihan rasa yang menarik.\n\n'
                      'Warung Pojok merupakan usaha kuliner yang berdiri sejak tahun 2019 dan berlokasi di Komplek Garuda, Teluknaga, Tangerang. Usaha ini dibangun dan dikelola bersama dengan semangat untuk mengembangkan usaha kuliner yang dapat dinikmati oleh berbagai kalangan.\n\n'
                      'Kami menyediakan berbagai pilihan menu, mulai dari makanan ringan, makanan berat, hingga aneka minuman dengan beragam varian rasa. Beberapa menu unggulan yang menjadi rekomendasi kami antara lain Sayap Mercon, Ceker Mercon, Onion Rings, Caramel Latte, Chocolate Oreo, dan Vanilla Latte.\n\n'
                      'Seiring berjalannya waktu, Warung Pojok terus menghadirkan pilihan menu yang beragam untuk memenuhi selera pelanggan.',
                      style: TextStyle(height: 1.4, fontSize: 13, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Komitmen Kami',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Kami ingin memberikan kemudahan kepada pelanggan dalam mengenal dan menemukan berbagai pilihan menu Warung Pojok. Melalui aplikasi ini, pelanggan dapat melihat katalog makanan dan minuman, mengetahui harga, serta menemukan menu favorit dengan lebih praktis.\n\n'
                      'Temukan Menu Favoritmu di Warung Pojok!',
                      style: TextStyle(height: 1.4, fontSize: 13, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identitas Mahasiswa',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                    SizedBox(height: 8),
                    Text('Nama: Amelia Reisiska Tiara Putri'),
                    Text('NIM: 2404060014'),
                    Text('Kelas: SI-5A'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(IconData icon, String value, String label) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFF2E7D32).withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF2E7D32), size: 22),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
