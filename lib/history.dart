import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'menu.dart'; // Pastikan file menu.dart sudah terhubung untuk navigasi bawah

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  // Warna Tema (Menyesuaikan Dashboard)
  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color lightBrown = const Color(0xFFA1887F);
  final Color backgroundGrey = const Color(0xFFF8F8F8);

  // Variabel penampung data dari SharedPreferences (Data Asli)
  List<Map<String, dynamic>> riwayatLokal = [];

  @override
  void initState() {
    super.initState();
    _loadRiwayatDariStorage();
  }

  // --- FUNGSI UPDATE: Read data dari proses Checkout (SharedPreferences) ---
  Future<void> _loadRiwayatDariStorage() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedData = prefs.getStringList('data_transaksi') ?? [];

    if (savedData.isNotEmpty) {
      List<Map<String, dynamic>> parsedData = savedData.map((e) {
        Map<String, dynamic> item = jsonDecode(e);
        
        return {
          'tanggal': item['tanggal'] ?? 'Baru Saja',
          'nominal': 'Rp ${item['total_harga'] ?? item['harga'] ?? '0'}',
          'title': item['nama_produk'] ?? item['nama'] ?? 'Pesanan Baru',
          'subtitle': item['alamat'] ?? 'Menunggu Pengiriman',
          'order_id': item['order_id'] ?? 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
          'status': item['status'] ?? 'Diproses',
          // Menyesuaikan icon jika ada kata kunci tertentu
          'icon': item['nama_produk'].toString().toLowerCase().contains('kopi') 
              ? Icons.coffee_maker 
              : item['nama_produk'].toString().toLowerCase().contains('tape')
                  ? Icons.bakery_dining
                  : Icons.shopping_bag,
        };
      }).toList();

      setState(() {
        // Balik urutan agar pesanan paling baru berada di paling atas
        riwayatLokal = parsedData.reversed.toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- LOGIKA FILTER TAB BULAN INI & BULAN LALU ---
    List<String> namaBulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    
    // Dapatkan index bulan saat ini (0-11)
    int currentMonthIndex = DateTime.now().month - 1;
    String stringBulanIni = namaBulan[currentMonthIndex];
    String stringBulanLalu = currentMonthIndex == 0 ? namaBulan[11] : namaBulan[currentMonthIndex - 1];

    // Filter list berdasarkan string bulan yang tersimpan di "tanggal"
    List<Map<String, dynamic>> riwayatBulanIni = riwayatLokal.where((item) {
      return item['tanggal'].toString().contains(stringBulanIni);
    }).toList();

    List<Map<String, dynamic>> riwayatBulanLalu = riwayatLokal.where((item) {
      return item['tanggal'].toString().contains(stringBulanLalu);
    }).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: backgroundGrey,
        appBar: AppBar(
          title: const Text('Riwayat Pesanan', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false, 
          bottom: TabBar(
            labelColor: primaryBrown,
            unselectedLabelColor: Colors.grey.shade400,
            indicatorColor: primaryBrown,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: 'Semua'),
              Tab(text: 'Bulan Ini'),
              Tab(text: 'Bulan Lalu'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Semua (Tampilkan semua data lokal)
            _buildListRiwayat(riwayatLokal),
            // Tab 2: Bulan Ini (Hasil filter bulan ini)
            _buildListRiwayat(riwayatBulanIni),
            // Tab 3: Bulan Lalu (Hasil filter bulan lalu)
            _buildListRiwayat(riwayatBulanLalu),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER: Merender UI Card Modern ---
  Widget _buildListRiwayat(List<Map<String, dynamic>> dataRiwayat) {
    if (dataRiwayat.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Belum ada pesanan.', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      itemCount: dataRiwayat.length,
      itemBuilder: (context, index) {
        final item = dataRiwayat[index];
        
        final String title = item['title'];
        final String subtitle = item['subtitle'];
        final String status = item['status'];
        final IconData iconData = item['icon'] ?? Icons.shopping_bag;

        // Logika warna status
        Color statusColor;
        Color statusBg;
        if (status.contains('Selesai')) {
          statusColor = Colors.green.shade700;
          statusBg = Colors.green.shade50;
        } else if (status.contains('Dikemas') || status.contains('Diproses')) {
          statusColor = Colors.orange.shade700;
          statusBg = Colors.orange.shade50;
        } else {
          statusColor = Colors.blue.shade700;
          statusBg = Colors.blue.shade50;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card: Tanggal & Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 6),
                        Text(item['tanggal'], style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status, 
                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
                ),
                
                // Body Card: Icon, Judul, Subtitle
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEFE3), // Cream pastel
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(iconData, color: primaryBrown, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title, 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87), 
                            maxLines: 2, 
                            overflow: TextOverflow.ellipsis
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle, 
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Footer Card: Total Harga & Tombol Beli Lagi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Belanja', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                        const SizedBox(height: 2),
                        Text(
                          item['nominal'].toString(), 
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: primaryBrown),
                        ),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {
                        // Tambahkan aksi ketika tombol dipencet (misal masuk keranjang lagi)
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Menambahkan ke keranjang...'),
                            backgroundColor: primaryBrown,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primaryBrown,
                        side: BorderSide(color: primaryBrown, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                      ),
                      child: const Text('Beli Lagi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}