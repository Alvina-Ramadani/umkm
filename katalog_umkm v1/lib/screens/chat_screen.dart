import 'package:flutter/material.dart';

class PesanChat {
  final String pengirim; // 'pelanggan' atau 'penjual'
  final String teks;
  final String waktu;

  PesanChat({
    required this.pengirim,
    required this.teks,
    required this.waktu,
  });
}

// Disimpan di memori sementara agar riwayat chat tidak hilang saat pindah halaman
final List<PesanChat> _riwayatChatGlobal = [
  PesanChat(
    pengirim: 'penjual',
    teks: 'Halo! Ada yang bisa Warung Pojok bantu? 😊',
    waktu: 'Sekarang',
  ),
];

class ChatScreen extends StatefulWidget {
  final String namaUser;
  final String role; // 'pelanggan' atau 'penjual'

  const ChatScreen({
    super.key,
    this.namaUser = 'Pelanggan',
    this.role = 'pelanggan',
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const Color _hijau = Color(0xFF2E7D32);
  static const Color _hijauBg = Color(0xFFF1F8E9);

  final _pesanController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _pesanController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _kirimPesan() {
    final teks = _pesanController.text.trim();
    if (teks.isEmpty) return;

    final now = TimeOfDay.now();
    final jam = now.hour.toString().padLeft(2, '0');
    final menit = now.minute.toString().padLeft(2, '0');

    setState(() {
      _riwayatChatGlobal.add(
        PesanChat(
          pengirim: widget.role,
          teks: teks,
          waktu: '$jam:$menit',
        ),
      );
      _pesanController.clear();
    });

    // Auto-scroll ke pesan paling bawah
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isPenjual = widget.role == 'penjual';

    return Scaffold(
      backgroundColor: _hijauBg,
      appBar: AppBar(
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPenjual ? 'Chat Pelanggan' : 'Warung Pojok',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              isPenjual ? widget.namaUser : 'Penjual / Kurir',
              style: const TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Daftar balon chat
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: _riwayatChatGlobal.length,
              itemBuilder: (context, index) {
                final chat = _riwayatChatGlobal[index];
                final bool pesanSaya = chat.pengirim == widget.role;

                return Align(
                  alignment:
                      pesanSaya ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    decoration: BoxDecoration(
                      color: pesanSaya ? _hijau : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(14),
                        topRight: const Radius.circular(14),
                        bottomLeft: Radius.circular(pesanSaya ? 14 : 2),
                        bottomRight: Radius.circular(pesanSaya ? 2 : 14),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: pesanSaya
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          chat.teks,
                          style: TextStyle(
                            color: pesanSaya ? Colors.white : Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          chat.waktu,
                          style: TextStyle(
                            color:
                                pesanSaya ? Colors.white70 : Colors.black45,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Kolom ketik pesan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -1),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pesanController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _kirimPesan(),
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan untuk penjual/kurir...',
                        filled: true,
                        fillColor: _hijauBg,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: _hijau,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _kirimPesan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}