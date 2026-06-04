import 'package:flutter/material.dart';

class DetailProdukPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  final dynamic onAddToCart; 
  
  // DUA BARIS INI YANG BIKIN ERROR KALAU NGGAK ADA
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  const DetailProdukPage({
    Key? key,
    required this.produk,
    required this.onAddToCart,
    this.isFavorite = false, // Harus ada ini
    this.onToggleFavorite,   // Harus ada ini
  }) : super(key: key);

  @override
  State<DetailProdukPage> createState() => _DetailProdukPageState();
}

class _DetailProdukPageState extends State<DetailProdukPage> {
  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color creamColor = const Color(0xFFFCEFE3);
  
  int _qty = 1; // Jumlah awal barang yang ingin dibeli

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Produk', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- BAGIAN GAMBAR PRODUK ---
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                    ),
                    child: Image.asset(
                      widget.produk['image'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 100, color: Colors.grey),
                    ),
                  ),
                  
                  // --- INFORMASI PRODUK ---
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                widget.produk['title'],
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ),
                            const Icon(Icons.favorite_border, color: Colors.red),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.produk['price'],
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryBrown),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 10),
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 10),
                        // Menampilkan deskripsi unik dari masing-masing produk
                        Text(
                          widget.produk['deskripsi'] ?? 'Deskripsi tidak tersedia.',
                          style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- BOTTOM BAR: PENGATUR JUMLAH & TOMBOL KERANJANG ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Pengatur Qty
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove, color: _qty > 1 ? primaryBrown : Colors.grey),
                          onPressed: () {
                            if (_qty > 1) setState(() => _qty--);
                          },
                        ),
                        Text('$_qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: Icon(Icons.add, color: primaryBrown),
                          onPressed: () => setState(() => _qty++),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 15),
                  // Tombol Masukkan Keranjang
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBrown,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        // Tutup halaman detail terlebih dahulu
                        Navigator.pop(context);
                        // Panggil fungsi tambah ke keranjang yang ada di ChartPage
                        widget.onAddToCart(widget.produk, _qty);
                      },
                      child: const Text('Masukkan Keranjang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}