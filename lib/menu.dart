import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pastikan import ini sesuai dengan nama file kamu
import 'main.dart';
import 'produk.dart';
import 'history.dart';
import 'profil.dart';
import 'chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  
  // Controller & State khusus untuk Chatbot
  final TextEditingController _chatInputController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  List<Map<String, dynamic>> _chatHistory = [];

  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color backgroundGrey = const Color(0xFFF8F8F8);

  // Variabel dinamis
  int _userPoints = 1250;
  String _namaLengkap = 'Arya Putra Wijaya';
  String _email = 'Aryaputra@gmail.com';

  // Variabel Dinamis Baru (Lokasi & Filter)
  String _userLocation = 'Bondowoso, IDN';
  String _activeFilter = 'Semua Kategori';

  // Database Dummy Produk
  final List<Map<String, dynamic>> _allProducts = [
    {
      'name': 'Tape Manis Besek',
      'category': 'Makanan',
      'price': 'Rp 10.000',
      'image': 'assets/images/tape_manis.jpeg',
      'desc':
          'Tape singkong manis khas, dikemas rapi dengan besek bambu tradisional.',
    },
    {
      'name': 'Kopi Khas Ijen',
      'category': 'Minuman',
      'price': 'Rp 45.000',
      'image': 'assets/images/kopi_ijen.jpg',
      'desc':
          'Biji kopi Arabica pilihan dari lereng pegunungan, aroma nikmat tiada tara.',
    },
    {
      'name': 'Batik Motif Lokal',
      'category': 'Fashion',
      'price': 'Rp 120.000',
      'image': 'assets/images/batik_lokal.jpg',
      'desc':
          'Kain batik tulis dengan motif khas daerah, bahan katun adem dan nyaman.',
    },
    {
      'name': 'Keripik Singkong',
      'category': 'Makanan',
      'price': 'Rp 15.000',
      'image': 'assets/images/keripik_singkong.jpg',
      'desc':
          'Camilan renyah teman bersantai dengan bumbu gurih rahasia yang bikin nagih.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // --- FITUR SINKRONISASI DATA USER ---
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userPoints = prefs.getInt('user_points') ?? 1250;
      _namaLengkap = prefs.getString('nama_lengkap') ?? 'Arya Putra Wijaya';
      _email = prefs.getString('username') ?? 'Aryaputra@gmail.com';
      _userLocation = prefs.getString('user_location') ?? 'Bondowoso, IDN';
      _activeFilter = prefs.getString('user_filter') ?? 'Semua Kategori';

      // Inisialisasi pesan pertama chatbot dengan nama user
      if (_chatHistory.isEmpty) {
        _chatHistory.add({
          'text': 'Halo, Kak $_namaLengkap! Ada yang bisa dibantu terkait produk oleh-oleh BONOLEH?',
          'isBot': true
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _chatInputController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  // --- FITUR EDIT LOKASI ---
  void _showEditLocationDialog() {
    TextEditingController locController = TextEditingController(
      text: _userLocation,
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          'Ubah Lokasi',
          style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: locController,
          decoration: InputDecoration(
            hintText: 'Contoh: Jember, IDN',
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: primaryBrown),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryBrown),
            onPressed: () async {
              if (locController.text.isNotEmpty) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('user_location', locController.text);
                setState(() {
                  _userLocation = locController.text;
                });
                if (mounted) Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Lokasi berhasil diubah!')),
                );
              }
            },
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- FITUR FILTER BOTTOM SHEET ---
  void _showFilterBottomSheet() {
    List<String> filterOptions = [
      'Semua Kategori',
      'Termurah',
      'Terlaris',
      'Terbaru',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Pencarian',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...filterOptions.map((option) {
                    return RadioListTile<String>(
                      title: Text(
                        option,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      value: option,
                      groupValue: _activeFilter,
                      activeColor: primaryBrown,
                      onChanged: (value) async {
                        setModalState(() => _activeFilter = value!);
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('user_filter', value!);
                        setState(() {}); // Update UI Dashboard
                        if (mounted) Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Filter $value diterapkan')),
                        );
                      },
                    );
                  }).toList(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- FITUR SEARCHING ---
  void _performSearch(String query) {
    if (query.isNotEmpty) {
      FocusScope.of(context).unfocus();

      List<Map<String, dynamic>> searchResults = _allProducts
          .where(
            (p) =>
                p['name'].toString().toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                p['category'].toString().toLowerCase().contains(
                  query.toLowerCase(),
                ),
          )
          .toList();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(
                'Hasil Pencarian: "$query"',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              backgroundColor: primaryBrown,
              iconTheme: const IconThemeData(color: Colors.white),
            ),
            backgroundColor: backgroundGrey,
            body: searchResults.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Yah, "$query" tidak ditemukan.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final item = searchResults[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              item['image'],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey.shade300,
                                    child: const Icon(
                                      Icons.image,
                                      color: Colors.grey,
                                    ),
                                  ),
                            ),
                          ),
                          title: Text(
                            item['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            item['category'],
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          trailing: Text(
                            item['price'],
                            style: TextStyle(
                              color: primaryBrown,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () {
                            // Cek jika produk tape manis, tampilkan bottom sheet kematangan.
                            // Jika produk lain, langsung buka ProductDetailPage.
                            if (item['name'].toString().toLowerCase().contains('tape manis')) {
                              _showTapeRipenessBottomSheet(context);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ProductDetailPage(product: item),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      );
      _searchController.clear();
    }
  }

  void _showPointsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.stars, color: Colors.amber, size: 30),
            const SizedBox(width: 10),
            Text(
              'Poin Cashback',
              style: TextStyle(
                color: primaryBrown,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Total Poin BONOLEH kamu saat ini:'),
            const SizedBox(height: 15),
            Text(
              '$_userPoints Pts',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.amber,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kumpulkan terus poinnya untuk ditukar dengan diskon menarik di halaman Keranjang!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBrown,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- DRAWER MENU ---
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: primaryBrown),
            accountName: Text(
              _namaLengkap,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(_email),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Color(0xFF7E4A28), size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_filled),
            title: const Text('Beranda'),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 0;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined),
            title: const Text('Keranjang'),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 1;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Riwayat Pembelian'),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 2;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profil Saya'),
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 3;
              });
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.stars, color: Colors.amber),
            title: const Text('Poin Cashback'),
            trailing: Text(
              '$_userPoints Pts',
              style: TextStyle(
                color: primaryBrown,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              _showPointsDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Pusat Bantuan'),
            onTap: () {
              Navigator.pop(context);
              _showChatbotBottomSheet(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  title: const Text('Konfirmasi Logout'),
                  content: const Text(
                    'Apakah kamu yakin ingin keluar dari akun ini?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Batal',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setBool('isLoggedIn', false);
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                            (Route<dynamic> route) => false,
                          );
                        }
                      },
                      child: const Text(
                        'Keluar',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showTapeRipenessBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih Kematangan Tape',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Pilih kapan tape manis akan dikonsumsi agar kami dapat menyesuaikan tingkat fermentasinya untukmu.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              _buildRipenessOption(
                context,
                'Matang Hari Ini',
                'Siap langsung dinikmati, tekstur sangat lembut dan manis.',
                'HARI INI',
              ),
              const Divider(height: 1),
              _buildRipenessOption(
                context,
                'Matang Besok',
                'Masih agak padat hari ini, sempurna untuk dimakan besok.',
                '+1 HARI',
              ),
              const Divider(height: 1),
              _buildRipenessOption(
                context,
                'Matang Lusa',
                'Cocok untuk oleh-oleh perjalanan jauh agar tidak terlalu lembek.',
                '+2 HARI',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRipenessOption(
    BuildContext context,
    String title,
    String subtitle,
    String tag,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(subtitle, style: const TextStyle(fontSize: 12)),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primaryBrown.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          tag,
          style: TextStyle(
            color: primaryBrown,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kematangan dipilih: $title'),
            backgroundColor: primaryBrown,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  // ========================================================================
  // --- FITUR CHATBOT REALTIME (Stateful & Logic Berbasis Keyword) ---
  // ========================================================================
  void _showChatbotBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // Menggunakan StatefulBuilder agar Chatbot bisa ter-update saat sedang dibuka
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            
            // FUNGSI UNTUK MEMPROSES PESAN DARI USER
            void _handleChatSubmit(String text) {
              if (text.trim().isEmpty) return;

              // 1. Tambahkan pesan user ke UI
              setModalState(() {
                _chatHistory.add({'text': text, 'isBot': false});
              });
              _chatInputController.clear();
              
              // Scroll ke bawah
              Future.delayed(const Duration(milliseconds: 100), () {
                if (_chatScrollController.hasClients) {
                  _chatScrollController.animateTo(
                    _chatScrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                }
              });

              // 2. Logika Sederhana Bot (Keyword Matching)
              String response = _generateBotResponse(text.toLowerCase());

              // 3. Tambahkan jeda agar terlihat seperti bot sedang mengetik
              Future.delayed(const Duration(milliseconds: 800), () {
                if (mounted) {
                  setModalState(() {
                    _chatHistory.add({'text': response, 'isBot': true});
                  });
                  // Scroll lagi ke bawah setelah bot membalas
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (_chatScrollController.hasClients) {
                      _chatScrollController.animateTo(
                        _chatScrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  });
                }
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, // Agar tidak tertutup keyboard
              ),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.65,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // --- HEADER CHATBOT ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: primaryBrown,
                              child: const Icon(
                                Icons.support_agent,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tanya BONOLEH',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  'Online & Cepat Membalas',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const Divider(),
                    
                    // --- AREA PESAN CHAT ---
                    Expanded(
                      child: ListView.builder(
                        controller: _chatScrollController,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _chatHistory.length,
                        itemBuilder: (context, index) {
                          final chat = _chatHistory[index];
                          return _buildChatMessage(
                            chat['text'],
                            isBot: chat['isBot'],
                          );
                        },
                      ),
                    ),
                    
                    // --- AREA INPUT TEKS ---
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _chatInputController,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (value) => _handleChatSubmit(value),
                              decoration: const InputDecoration(
                                hintText: 'Tanya produk, ongkir, lokasi...',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.send, color: primaryBrown),
                            onPressed: () {
                              _handleChatSubmit(_chatInputController.text);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- LOGIKA RESPON BOT BERDASARKAN KATA KUNCI ---
  String _generateBotResponse(String input) {
    if (input.contains('tape')) {
      return 'Tape Manis Besek khas Bondowoso kami harganya Rp 10.000 kak! Dikemas cantik pakai besek tradisional. Kakak juga bisa request tingkat kematangannya saat mau order loh.';
    } else if (input.contains('kopi')) {
      return 'Kopi Khas Ijen harganya Rp 45.000 kak. Kami pakai 100% biji kopi Arabica pilihan dari lereng pegunungan Ijen, aromanya dijamin nikmat!';
    } else if (input.contains('batik')) {
      return 'Batik Motif Lokal kami harganya Rp 120.000 kak. Bahannya katun yang adem dan motifnya menggambarkan ciri khas daerah sini.';
    } else if (input.contains('keripik') || input.contains('camilan') || input.contains('singkong')) {
      return 'Wah, Keripik Singkong kami juara renyahnya kak! Harganya cuma Rp 15.000 dengan bumbu gurih rahasia yang bikin nagih.';
    } else if (input.contains('ongkir') || input.contains('kirim') || input.contains('luar kota') || input.contains('pengiriman')) {
      return 'Untuk pengiriman ke luar kota sangat aman kak! Khusus produk makanan seperti Tape, kami menggunakan sistem vakum agar tahan lama dan tidak rusak selama di perjalanan.';
    } else if (input.contains('lokasi') || input.contains('toko') || input.contains('alamat') || input.contains('dimana')) {
      return 'Toko fisik pusat BONOLEH berlokasi di pusat kota Bondowoso, Jawa Timur kak. Tapi kakak sangat bisa pesan langsung lewat aplikasi ini biar kami yang antar sampai ke depan rumah!';
    } else if (input.contains('pesan') || input.contains('beli') || input.contains('bayar') || input.contains('order')) {
      return 'Cara pesannya mudah kak! Cukup cari produk yang kakak suka, tekan gambar keranjang, lalu proses pembayarannya bisa langsung di menu Keranjang.';
    } else if (input.contains('halo') || input.contains('hai') || input.contains('pagi') || input.contains('siang') || input.contains('malam')) {
      return 'Halo juga, kak $_namaLengkap! Selamat datang kembali di BONOLEH. Ada produk yang sedang kakak cari?';
    } else {
      return 'Maaf kak $_namaLengkap, bot BONOLEH masih belajar 🙏. Silakan tanyakan informasi seputar Tape, Kopi, Batik, Keripik, ongkos kirim, atau lokasi toko kami ya!';
    }
  }

  Widget _buildChatMessage(String message, {required bool isBot}) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isBot ? Colors.grey.shade200 : primaryBrown,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isBot
                ? const Radius.circular(0)
                : const Radius.circular(16),
            bottomRight: isBot
                ? const Radius.circular(16)
                : const Radius.circular(0),
          ),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isBot ? Colors.black87 : Colors.white,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  // --- FITUR BARU: PRODUK YANG SERING DIBELI ---
  Widget _buildFrequentlyBought() {
    List<Map<String, dynamic>> freqBoughtProducts = [
      _allProducts[0], // Tape Manis Besek
      _allProducts[3], // Keripik Singkong
      _allProducts[1], // Kopi Khas Ijen
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Produk yang Sering Dibeli',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: freqBoughtProducts.map((product) {
              return Padding(
                padding: const EdgeInsets.only(right: 15),
                child: _buildProductCard(
                  product['name'],
                  '4.9', 
                  product['price'],
                  product['desc'],
                  product['image'],
                  onTap: () {
                    // Cek jika produk tape manis, tampilkan bottom sheet kematangan.
                    if (product['name'].toString().toLowerCase().contains('tape manis')) {
                      _showTapeRipenessBottomSheet(context);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailPage(product: product),
                        ),
                      );
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // --- FITUR KATEGORI DIKEMBALIKAN KE SINI ---
  Widget _buildCategories() {
    List<Map<String, dynamic>> categories = [
      {'name': 'Makanan', 'icon': '🥖'},
      {'name': 'Minuman', 'icon': '☕'},
      {'name': 'Kerajinan', 'icon': '🎁'},
      {'name': 'Fashion', 'icon': '👕'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: categories.map((cat) {
              return GestureDetector(
                onTap: () {
                  _performSearch(cat['name']);
                },
                child: Column(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFAF0E6),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          cat['icon'],
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cat['name'],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardHome() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCustomHeader(),
          const SizedBox(height: 20),
          _buildSpecialOffers(),
          const SizedBox(height: 20),
          _buildCategories(), 
          const SizedBox(height: 20),
          _buildFeaturedProducts(),
          const SizedBox(height: 25),
          _buildFrequentlyBought(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: backgroundGrey,
      drawer: _buildDrawer(),
      body: <Widget>[
        _buildDashboardHome(),
        const ChartPage(),
        const RiwayatPage(),
        const ProfilPage(),
      ][_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => _showChatbotBottomSheet(context),
              backgroundColor: primaryBrown,
              elevation: 4,
              child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) _loadUserData();
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryBrown,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedFontSize: 11,
        unselectedFontSize: 10,
        elevation: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildCustomHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 50, left: 15, right: 20, bottom: 20),
      decoration: BoxDecoration(
        color: primaryBrown,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  GestureDetector(
                    onTap: _showEditLocationDialog,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Location',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _userLocation,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentIndex = 1;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      _loadUserData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Memperbarui Poin...'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber, width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.stars,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_userPoints Pts',
                            style: TextStyle(
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) => _performSearch(value),
                    decoration: InputDecoration(
                      hintText: 'Cari tape, kopi, fashion...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      suffixIcon: IconButton(
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          color: primaryBrown,
                          size: 16,
                        ),
                        onPressed: () => _performSearch(_searchController.text),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _showFilterBottomSheet,
                child: Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.tune, color: Colors.black87),
                      if (_activeFilter != 'Semua Kategori')
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialOffers() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Promo Spesial',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFCEFE3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Waktu Terbatas!',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Diskon Spesial\nHingga 40%',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBrown,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            minimumSize: const Size(100, 35),
                          ),
                          child: const Text(
                            'Beli Sekarang',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: Image.asset(
                      'assets/images/Tape Manis Bondowoso.jpg',
                      height: 150,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 150,
                          color: Colors.grey.shade300,
                          child: const Center(
                            child: Text(
                              'Foto Promo',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildDot(true),
              _buildDot(false),
              _buildDot(false),
              _buildDot(false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      height: 6,
      width: isActive ? 16 : 6,
      decoration: BoxDecoration(
        color: isActive ? primaryBrown : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildFeaturedProducts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Produk Pilihan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'Lihat Semua',
                style: TextStyle(
                  color: primaryBrown,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _buildProductCard(
                'Tape Manis Besek',
                '4.8',
                'Rp 10.000',
                'Tape singkong manis khas, dikemas rapi dengan besek bambu tradisional.',
                'assets/images/tape_manis.jpeg',
                onTap: () => _showTapeRipenessBottomSheet(context),
              ),
              const SizedBox(width: 15),
              _buildProductCard(
                'Kopi Khas Ijen',
                '4.9',
                'Rp 45.000',
                'Biji kopi Arabica pilihan dari lereng pegunungan, aroma nikmat tiada tara.',
                'assets/images/kopi_ijen.jpg',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailPage(product: _allProducts[1]),
                    ),
                  );
                },
              ),
              const SizedBox(width: 15),
              _buildProductCard(
                'Batik Motif Lokal',
                '4.7',
                'Rp 120.000',
                'Kain batik tulis dengan motif khas daerah, bahan katun adem dan nyaman.',
                'assets/images/batik_lokal.jpg',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailPage(product: _allProducts[2]),
                    ),
                  );
                },
              ),
              const SizedBox(width: 15),
              _buildProductCard(
                'Keripik Singkong',
                '4.6',
                'Rp 15.000',
                'Camilan renyah teman bersantai dengan bumbu gurih rahasia yang bikin nagih.',
                'assets/images/keripik_singkong.jpg',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailPage(product: _allProducts[3]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(
    String title,
    String rating,
    String price,
    String description,
    String imagePath, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Image.asset(
                    imagePath,
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 110,
                        color: Colors.grey.shade300,
                        child: const Center(
                          child: Icon(
                            Icons.image,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          rating,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: const TextStyle(
                          color: Color(0xFF7E4A28),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (onTap != null)
                        const Icon(
                          Icons.touch_app,
                          size: 16,
                          color: Color(0xFF7E4A28),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// HALAMAN: DETAIL PRODUK 
// ============================================================================
class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color primaryBrown = const Color(0xFF7E4A28);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Produk',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: primaryBrown,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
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
        child: ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${product['name']} ditambahkan ke keranjang!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          },
          icon: const Icon(Icons.shopping_cart, color: Colors.white),
          label: const Text(
            'Tambah ke Keranjang',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBrown,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              product['image'],
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: double.infinity,
                height: 250,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image, size: 80, color: Colors.grey),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          product['category'],
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          const Text(
                            '4.8',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    product['name'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product['price'],
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryBrown,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product['desc'] ?? 'Deskripsi produk belum tersedia.',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}