import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io'; // Tambahan untuk membaca file gambar
import 'package:image_picker/image_picker.dart'; // Tambahan untuk buka galeri
import 'chart.dart';
import 'detail_produk.dart';
import 'menu.dart';

// =========================================================
// 1. HALAMAN KERANJANG BELANJA (SINKRON DARI CHART PAGE)
// =========================================================
class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> isiKeranjang;

  const CheckoutPage({super.key, required this.isiKeranjang});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color backgroundGrey = const Color(0xFFF5F5F5);

  List<Map<String, dynamic>> cartItems = [];
  int poinDimiliki = 1250;
  bool _pakaiPoin = false;

  @override
  void initState() {
    super.initState();
    cartItems = List.from(widget.isiKeranjang).map((item) {
      String varianAwal = 'Default';
      String namaProduk = item['nama_produk'].toString().toLowerCase();

      if (namaProduk.contains('tape')) {
        varianAwal = 'Matang Besok';
      } else if (namaProduk.contains('kopi')) {
        varianAwal = 'Bubuk Halus';
      } else {
        varianAwal = 'Standar';
      }

      return {
        'id': item['id'],
        'nama': item['nama_produk'],
        'varian': varianAwal,
        'harga': item['harga'],
        'qty': item['qty'],
        'image': item['image'],
        'selected': true,
      };
    }).toList();

    _loadPoin();
  }

  Future<void> _loadPoin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      poinDimiliki = prefs.getInt('user_points') ?? 1250;
    });
  }

  int get totalHargaProduk {
    int total = 0;
    for (var item in cartItems) {
      if (item['selected'] == true) {
        total += (item['harga'] as int) * (item['qty'] as int);
      }
    }
    return total;
  }

  int get totalAkhir {
    int total = totalHargaProduk;
    if (_pakaiPoin) {
      total -= poinDimiliki;
    }
    return total < 0 ? 0 : total;
  }

  bool get isAllSelected {
    if (cartItems.isEmpty) return false;
    return cartItems.every((item) => item['selected'] == true);
  }

  void toggleSelectAll(bool? value) {
    setState(() {
      for (var item in cartItems) {
        item['selected'] = value ?? false;
      }
      if (totalHargaProduk == 0) _pakaiPoin = false;
    });
  }

  void _lanjutKePembayaran() {
    List<Map<String, dynamic>> pesananDipilih = cartItems
        .where((i) => i['selected'] == true)
        .toList();

    if (pesananDipilih.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal 1 produk untuk dicheckout!'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanPembayaran(
          pesananTerpilih: pesananDipilih,
          totalProduk: totalHargaProduk,
          diskonPoin: _pakaiPoin ? poinDimiliki : 0,
        ),
      ),
    );
  }

  void _ubahVarianBottomSheet(BuildContext context, int index, String namaProduk) {
    List<String> opsiVarian = [];
    String namaLower = namaProduk.toLowerCase();

    if (namaLower.contains('tape')) {
      opsiVarian = ['Matang Hari Ini', 'Matang Besok', 'Matang Lusa'];
    } else if (namaLower.contains('kopi')) {
      opsiVarian = ['Bubuk Halus', 'Bubuk Kasar', 'Biji Kopi Utuh'];
    } else {
      opsiVarian = ['Standar'];
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Pilih Variasi Produk',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              ...opsiVarian.map(
                (opsi) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 25),
                  title: Text(opsi, style: const TextStyle(fontSize: 15)),
                  trailing: cartItems[index]['varian'] == opsi
                      ? Icon(Icons.check_circle, color: primaryBrown)
                      : const Icon(Icons.circle_outlined, color: Colors.grey),
                  onTap: () {
                    setState(() {
                      cartItems[index]['varian'] = opsi;
                    });
                    Navigator.pop(context);
                  },
                ),
              ).toList(),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'Keranjang Saya',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
        elevation: 1,
        centerTitle: true,
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('Keranjang belanja kosong'))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _buildCartItem(item, index);
                    },
                  ),
                  const SizedBox(height: 10),
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.stars, color: Colors.amber, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tukarkan Poin BONOLEH',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              Text(
                                'Saldo: $poinDimiliki Poin (Hemat Rp $poinDimiliki)',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _pakaiPoin,
                          activeColor: primaryBrown,
                          onChanged: totalHargaProduk > 0
                              ? (val) => setState(() => _pakaiPoin = val)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
      bottomNavigationBar: Container(
        height: 65,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Row(
              children: [
                Checkbox(
                  value: isAllSelected,
                  activeColor: primaryBrown,
                  onChanged: toggleSelectAll,
                ),
                const Text('Semua', style: TextStyle(fontSize: 14)),
              ],
            ),
            const Spacer(),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text('Total Pembayaran', style: TextStyle(fontSize: 12)),
                Text(
                  'Rp $totalAkhir',
                  style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(width: 15),
            InkWell(
              onTap: _lanjutKePembayaran,
              child: Container(
                height: 65,
                padding: const EdgeInsets.symmetric(horizontal: 25),
                color: primaryBrown,
                alignment: Alignment.center,
                child: Text(
                  'Checkout (${cartItems.where((i) => i['selected'] == true).length})',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: item['selected'],
            activeColor: primaryBrown,
            onChanged: (bool? value) {
              setState(() {
                item['selected'] = value ?? false;
                if (totalHargaProduk == 0) _pakaiPoin = false;
              });
            },
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              item['image'],
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 80,
                height: 80,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama'],
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: () => _ubahVarianBottomSheet(context, index, item['nama']),
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Variasi: ${item['varian']}',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.grey.shade700),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rp ${item['harga']}',
                        style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                if (item['qty'] > 1) {
                                  setState(() => item['qty']--);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                child: Icon(
                                  Icons.remove,
                                  size: 16,
                                  color: item['qty'] > 1 ? Colors.black87 : Colors.grey,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                              decoration: BoxDecoration(
                                border: Border.symmetric(
                                  vertical: BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                              child: Text('${item['qty']}', style: const TextStyle(fontSize: 14)),
                            ),
                            InkWell(
                              onTap: () => setState(() => item['qty']++),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                child: const Icon(Icons.add, size: 16, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

// =========================================================
// 2. HALAMAN PEMBAYARAN (TRANSFER BANK & COD)
// =========================================================
class HalamanPembayaran extends StatefulWidget {
  final List<Map<String, dynamic>> pesananTerpilih;
  final int totalProduk;
  final int diskonPoin;

  const HalamanPembayaran({
    super.key,
    required this.pesananTerpilih,
    required this.totalProduk,
    required this.diskonPoin,
  });

  @override
  State<HalamanPembayaran> createState() => _HalamanPembayaranState();
}

class _HalamanPembayaranState extends State<HalamanPembayaran> {
  final Color primaryBrown = const Color(0xFF7E4A28);
  final int ongkir = 15000;
  final int biayaLayanan = 2000;

  String _metodeDipilih = 'Bank BCA';
  bool _isVerifying = false;
  
  // FITUR BARU: Variabel untuk menyimpan gambar bukti transfer
  File? _buktiTransfer;
  final ImagePicker _picker = ImagePicker();

  // FITUR BARU: Fungsi untuk memilih gambar dari galeri
  Future<void> _pilihBuktiTransfer() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Kompres gambar sedikit agar tidak berat
      );
      
      if (image != null) {
        setState(() {
          _buktiTransfer = File(image.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka galeri: $e')),
      );
    }
  }

  void _prosesPembayaran(BuildContext context, int totalBayar) async {
    // Validasi Jika Metode Bank dan Belum Upload Bukti
    if (_metodeDipilih.contains('Bank') && _buktiTransfer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text('Harap upload bukti transfer terlebih dahulu!')),
            ],
          ),
          backgroundColor: Colors.redAccent.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return; // Batalkan proses jika belum upload
    }

    if (_metodeDipilih.contains('Bank')) {
      setState(() {
        _isVerifying = true;
      });

      // Menunggu 5 detik untuk verifikasi pesanan
      await Future.delayed(const Duration(seconds: 5));

      setState(() {
        _isVerifying = false;
      });
    }

    if (!mounted) return;

    int poinDidapat = (totalBayar * 0.05).toInt();
    _showSuccessAndRatingDialog(context, totalBayar, poinDidapat);
  }

  void _showSuccessAndRatingDialog(BuildContext context, int totalBayar, int poinDidapat) {
    int dialogRating = 0;
    final TextEditingController dialogKomentarController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: StatefulBuilder(
            builder: (context, setStateDialog) {
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 70),
                      const SizedBox(height: 15),
                      Text(
                        'Pesanan Berhasil!',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryBrown),
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.stars, color: Colors.orange, size: 18),
                            const SizedBox(width: 5),
                            Text(
                              '+ $poinDidapat Poin BONOLEH',
                              style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),

                      Text(
                        _metodeDipilih == 'COD'
                            ? 'Pesanan COD Anda segera dikirim. Siapkan uang pas ya!'
                            : 'Bukti pembayaran $_metodeDipilih berhasil diverifikasi. Pesanan sedang diproses.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54, height: 1.4, fontSize: 13),
                      ),
                      const SizedBox(height: 20),
                      Divider(color: Colors.grey.shade200, thickness: 1.5),
                      const SizedBox(height: 15),
                      Text(
                        'Beri Nilai Pengalamanmu',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryBrown),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Icon(
                              index < dialogRating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 40,
                            ),
                            onPressed: () => setStateDialog(() => dialogRating = index + 1),
                          );
                        }),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: dialogKomentarController,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Berikan masukan agar layanan kami makin berkembang...',
                          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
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
                      const SizedBox(height: 25),
                      ElevatedButton(
                        onPressed: () async {
                          final prefs = await SharedPreferences.getInstance();

                          int poinSekarang = prefs.getInt('user_points') ?? 1250;

                          if (widget.diskonPoin > 0) {
                            poinSekarang -= widget.diskonPoin;
                          }

                          poinSekarang += poinDidapat;
                          await prefs.setInt('user_points', poinSekarang);

                          List<String> namaBulan = [
                            'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                            'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des',
                          ];
                          String bulanSekarang = namaBulan[DateTime.now().month - 1]; 
                          String tahunSekarang = DateTime.now().year.toString();
                          String menit = DateTime.now().minute.toString().padLeft(2, '0');
                          String jam = DateTime.now().hour.toString().padLeft(2, '0');

                          String tanggalPembelianDinamic = '${DateTime.now().day} $bulanSekarang $tahunSekarang, $jam:$menit';

                          List<String> riwayatLama = prefs.getStringList('data_transaksi') ?? [];

                          Map<String, dynamic> pesananBaru = {
                            'nama_produk': widget.pesananTerpilih.first['nama'] +
                                (widget.pesananTerpilih.length > 1
                                    ? ' (+${widget.pesananTerpilih.length - 1} lainnya)'
                                    : ''),
                            'jumlah': widget.pesananTerpilih.length,
                            'total_harga': totalBayar,
                            'alamat': 'Jl. Mastrip No. 164, Sumbersari, Jember',
                            'metode': _metodeDipilih,
                            'tanggal': tanggalPembelianDinamic, 
                            'status': _metodeDipilih == 'COD' ? 'Menunggu Kurir' : 'Dikemas',
                            'order_id': 'ORD-55-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                          };
                          riwayatLama.add(jsonEncode(pesananBaru));
                          await prefs.setStringList('data_transaksi', riwayatLama);

                          if (context.mounted) {
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBrown,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Kirim Masukan & Selesai', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int biayaLayananAktual = _metodeDipilih == 'COD' ? 5000 : biayaLayanan;

    int totalAkhir = (widget.totalProduk - widget.diskonPoin) + ongkir + biayaLayananAktual;
    if (totalAkhir < 0) totalAkhir = 0;

    String vaNumber = _metodeDipilih == 'Bank BCA' ? '3901 0812 3456 7890' : '8950 8081 2345 6789';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- ALAMAT PENGIRIMAN ---
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: primaryBrown, size: 20),
                      const SizedBox(width: 8),
                      const Text('Alamat Pengiriman', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.only(left: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Arya Putra Wijaya | 081234567890', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        SizedBox(height: 4),
                        Text(
                          'Jl. Mastrip No. 164, Sumbersari\nKabupaten Jember, Jawa Timur, 68121',
                          style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // --- PILIH METODE PEMBAYARAN ---
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pilih Metode Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildPaymentOption(
                    title: 'Transfer Bank BCA',
                    desc: 'Dicek otomatis, Virtual Account',
                    icon: Icons.account_balance,
                    value: 'Bank BCA',
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentOption(
                    title: 'Transfer Bank Mandiri',
                    desc: 'Dicek otomatis, Virtual Account',
                    icon: Icons.account_balance_wallet,
                    value: 'Bank Mandiri',
                  ),
                  const SizedBox(height: 10),
                  _buildPaymentOption(
                    title: 'Cash on Delivery (COD)',
                    desc: 'Bayar tunai saat kurir tiba di lokasi.',
                    icon: Icons.local_shipping_outlined,
                    value: 'COD',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // --- AREA DINAMIS (INFO TRANSFER BANK ATAU INFO COD) ---
            if (_metodeDipilih.contains('Bank')) ...[
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transfer ke $_metodeDipilih', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Nomor Virtual Account', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                vaNumber,
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryBrown, letterSpacing: 1.2),
                              ),
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Nomor VA berhasil disalin!'))
                                  );
                                },
                                child: Row(
                                  children: [
                                    Text('SALIN', style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold, fontSize: 12)),
                                    const SizedBox(width: 4),
                                    Icon(Icons.copy, color: primaryBrown, size: 16),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          Text('Total Pembayaran', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          const SizedBox(height: 8),
                          Text('Rp $totalAkhir', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- FITUR BARU: AREA UPLOAD BUKTI TRANSFER ---
                    const Text('Upload Bukti Transfer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: _pilihBuktiTransfer,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: double.infinity,
                        height: 140,
                        decoration: BoxDecoration(
                          color: _buktiTransfer != null ? Colors.transparent : Colors.grey.shade50,
                          border: Border.all(
                            color: _buktiTransfer != null ? primaryBrown : Colors.grey.shade300,
                            style: BorderStyle.solid,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _buktiTransfer != null
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(_buktiTransfer!, width: double.infinity, height: 140, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                      child: Icon(Icons.edit, color: primaryBrown, size: 20),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.upload_file, color: Colors.grey.shade400, size: 40),
                                  const SizedBox(height: 8),
                                  Text('Tap untuk pilih gambar dari galeri', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade800, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pesanan Anda akan dikonfirmasi maksimal 10 menit setelah bukti transfer di-upload.',
                              style: TextStyle(color: Colors.blue.shade800, fontSize: 12, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_metodeDipilih == 'COD') ...[
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
                width: double.infinity,
                child: Column(
                  children: [
                    Icon(Icons.payments_outlined, size: 60, color: Colors.green.shade600),
                    const SizedBox(height: 15),
                    const Text('Bayar di Tempat (COD)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text(
                      'Pastikan Anda berada di alamat tujuan dan menyiapkan uang tunai yang pas saat kurir tiba.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 10),

            // --- RINCIAN PEMBAYARAN ---
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rincian Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal Produk', style: TextStyle(color: Colors.grey.shade600)),
                      Text('Rp ${widget.totalProduk}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (widget.diskonPoin > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Diskon Poin', style: TextStyle(color: Colors.grey.shade600)),
                        Text('- Rp ${widget.diskonPoin}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.red)),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ongkos Kirim', style: TextStyle(color: Colors.grey.shade600)),
                      Text('Rp $ongkir', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Biaya Penanganan', style: TextStyle(color: Colors.grey.shade600)),
                      Text('Rp $biayaLayananAktual', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Rp $totalAkhir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: primaryBrown)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),

      // --- TOMBOL STICKY DI BAWAH ---
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.white,
        child: SafeArea(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _metodeDipilih.contains('Bank') && _buktiTransfer == null 
                  ? Colors.grey.shade400 // Tombol jadi abu-abu kalau belum upload gambar
                  : primaryBrown,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _isVerifying
                ? null
                : () => _prosesPembayaran(context, totalAkhir),
            child: _isVerifying
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                  )
                : Text(
                    _metodeDipilih.contains('Bank')
                        ? 'Kirim Bukti & Konfirmasi'
                        : 'Buat Pesanan Sekarang',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String desc,
    required IconData icon,
    required String value,
  }) {
    bool isSelected = _metodeDipilih == value;

    return InkWell(
      onTap: () => setState(() => _metodeDipilih = value),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? primaryBrown.withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isSelected ? primaryBrown : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? primaryBrown : Colors.grey, size: 28),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isSelected ? primaryBrown : Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(desc, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ),
            Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: isSelected ? primaryBrown : Colors.grey),
          ],
        ),
      ),
    );
  }
}