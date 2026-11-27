import 'package:flutter/material.dart';

import '../../widgets/ui_helpers.dart';
import '../../pages.dart';

const faqs = [
  ('Bagaimana cara memesan?', 'Pilih sandal di Beranda lalu tambahkan ke keranjang. Buka tab Keranjang, pilih barang, tekan Checkout, pilih alamat dan metode pembayaran, lalu tekan Bayar Sekarang.'),
  ('Metode pembayaran apa saja yang tersedia?', 'GoPay, OVO, DANA, QRIS, dan Transfer Virtual Account ke rekening Admin. Kamu bisa mengatur metode utama di Profil > Metode Pembayaran.'),
  ('Berapa lama batas waktu pembayaran?', 'Setelah pesanan dibuat, kamu punya waktu 30 menit untuk membayar. Jika lewat, pesanan otomatis dibatalkan. Di halaman Checkout juga ada batas waktu 15 menit.'),
  ('Apakah uang saya aman?', 'Ya. Pembayaranmu ditahan dulu oleh Admin (escrow) dan baru diteruskan ke penjual setelah kamu menerima pesanan.'),
  ('Bagaimana cara menerima pesanan?', 'Saat paket sampai, buka Pesanan Saya lalu tekan Terima Pesanan + Foto dan foto paketnya. Setelah itu kamu bisa memberi rating.'),
  ('Barang bermasalah, bagaimana komplen atau refund?', 'Di Pesanan Saya, tekan Ajukan Komplen dan jelaskan masalahnya. Admin akan memeriksa; jika disetujui, uangmu dikembalikan (refund).'),
  ('Di mana memasukkan kode voucher?', 'Di halaman Checkout, pada kolom kode promo. Contoh kode: DISKONSUMMER (sekali pakai per akun).'),
  ('Bagaimana mengubah alamat pengiriman?', 'Buka Profil > Alamat Saya untuk menambah, mengubah, menghapus, atau menjadikan alamat sebagai utama. Saat checkout kamu juga bisa memilih alamat lain.'),
  ('Saya lupa kata sandi.', 'Di halaman masuk, tekan "Lupa sandi?" lalu masukkan emailmu. Tautan reset akan dikirim ke email tersebut. Akun Google tidak memakai sandi aplikasi.'),
  ('Bagaimana menghubungi penjual atau Admin?', 'Tekan tombol Chat di bawah, lalu pilih ruang Penjual atau Admin. Kami siap membantu 24 jam.'),
];

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});
  @override
  State<HelpPage> createState() => _HelpState();
}

class _HelpState extends State<HelpPage> {
  String q = '';
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final l = faqs.where((f) => q.isEmpty || f.$1.toLowerCase().contains(q) || f.$2.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: subBar('Pusat Bantuan'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          field(search, hint: 'Cari pertanyaan...', onChanged: (v) => setState(() => q = v.trim().toLowerCase())),
          const SizedBox(height: 14),
          if (l.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Tidak ada hasil. Coba kata lain atau hubungi kami lewat chat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            ),
          for (final f in l)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: card(),
              child: Theme(
                data: Theme.of(c).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedAlignment: Alignment.centerLeft,
                  title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  children: [Text(f.$2, style: const TextStyle(color: Colors.black54))],
                ),
              ),
            ),
          const SizedBox(height: 10),
          box(
            c: yel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Masih butuh bantuan?', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Chat langsung dengan Penjual atau Admin.', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 12),
                PButton('Chat Sekarang', () => open(c, const ChatPage()), icon: Icons.chat_bubble_outline),
              ],
            ),
          ),
        ],
      ),
    );
  }
}