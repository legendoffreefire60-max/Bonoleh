import 'package:flutter/material.dart';
import 'menu.dart'; // Buka komentar ini untuk menyambungkan ke file navigasi bawah kamu (MenuPage/Dashboard)
import 'checkout.dart'; // Buka komentar ini untuk menyambungkan ke halaman keranjang/checkout

class CheckoutSuksesPage extends StatefulWidget {
  final Map<String, dynamic> pesananData;
  final String metodePembayaran;

  const CheckoutSuksesPage({
    super.key,
    required this.pesananData,
    required this.metodePembayaran,
  });

  @override
  State<CheckoutSuksesPage> createState() => _CheckoutSuksesPageState();
}

class _CheckoutSuksesPageState extends State<CheckoutSuksesPage> {
  // Warna Tema BONOLEH
  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color creamColor = const Color(0xFFFCEFE3);

  // --- VARIABEL UNTUK RATING & KOMENTAR ---
  int _rating = 0;
  final TextEditingController _komentarController = TextEditingController();

  @override
  void dispose() {
    _komentarController.dispose(); // Jangan lupa dispose controller untuk mencegah memory leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Menggunakan GestureDetector agar keyboard tertutup jika area kosong di layar disentuh
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          // Menggunakan SingleChildScrollView agar layar tidak error ketika keyboard muncul
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                
                // --- ANIMASI POP-UP IKON SUKSES ---
                TweenAnimationBuilder(
                  duration: const Duration(milliseconds: 800),
                  tween: Tween<double>(begin: 0, end: 1),
                  curve: Curves.elasticOut, // Efek memantul (bouncing)
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: creamColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check_circle, color: primaryBrown, size: 100),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Teks Sukses
                Text(
                  'Pesanan Berhasil!',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryBrown),
                ),
                const SizedBox(height: 15),
                
                // Deskripsi Rincian
                Text(
                  'Terima kasih! Pesanan oleh-oleh kamu sedang diproses dan akan segera dikirimkan ke alamat tujuan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 30),

                // Card Rincian Singkat
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F8F8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      _buildRincianRow('Produk', widget.pesananData['nama_produk'] ?? 'Oleh-oleh'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1),
                      ),
                      _buildRincianRow('Metode', widget.metodePembayaran),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1),
                      ),
                      _buildRincianRow('Total Bayar', 'Rp ${widget.pesananData['total_harga']}', isTotal: true),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),

                // --- FITUR RATING & KOMENTAR ---
                Text(
                  'Nilai Pengalaman Kamu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryBrown),
                ),
                const SizedBox(height: 10),
                
                // Bintang 1 - 5
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 40,
                      ),
                      onPressed: () {
                        setState(() {
                          _rating = index + 1; // Set rating sesuai index bintang yang diklik
                        });
                      },
                    );
                  }),
                ),
                
                const SizedBox(height: 10),

                // Kolom Komentar Masukan
                TextField(
                  controller: _komentarController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Berikan masukan agar usaha ini makin berkembang...',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    filled: true,
                    fillColor: const Color(0xFFF8F8F8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: primaryBrown),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),

                // Tombol Kembali ke Riwayat / Beranda
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBrown,
                      elevation: 5,
                      shadowColor: primaryBrown.withOpacity(0.3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () {
                      // --- (OPSIONAL) LOGIC KIRIM DATA RATING ---
                      // Kamu bisa menghubungkan variabel _rating dan _komentarController.text 
                      // ke API atau Database Firebase kamu di sini sebelum navigasi.
                      // Contoh:
                      // print("Bintang: $_rating");
                      // print("Masukan: ${_komentarController.text}");

                      // Navigasi kembali ke halaman utama
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text(
                      'Kirim Masukan & Selesai', 
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget helper untuk merapikan text di dalam card
  Widget _buildRincianRow(String title, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        Expanded(
          child: Text(
            value, 
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600, 
              fontSize: isTotal ? 18 : 14, 
              color: isTotal ? primaryBrown : Colors.black87
            ),
          ),
        ),
      ],
    );
  }
}