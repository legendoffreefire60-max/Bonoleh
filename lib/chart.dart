import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'checkout.dart'; 
import 'detail_produk.dart'; 

class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  final Color primaryBrown = const Color(0xFF7E4A28);
  final Color lightBrown = const Color(0xFFA1887F);
  final Color creamColor = const Color(0xFFFCEFE3);

  List<Map<String, dynamic>> isiKeranjang = [];
  
  // --- FITUR WISHLIST / LOVE ---
  List<String> _wishlist = [];

  @override
  void initState() {
    super.initState();
    _loadWishlist(); 
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _wishlist = prefs.getStringList('user_wishlist') ?? [];
    });
  }

  Future<void> _toggleWishlist(String idProduk) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (_wishlist.contains(idProduk)) {
        _wishlist.remove(idProduk);
      } else {
        _wishlist.add(idProduk);
      }
    });
    await prefs.setStringList('user_wishlist', _wishlist);
  }
  // -----------------------------

  int get totalItemKeranjang {
    return isiKeranjang.fold(0, (sum, item) => sum + (item['qty'] as int));
  }

  void _tambahKeKeranjang(Map<String, dynamic> produk, int qty, {String? varian}) {
    setState(() {
      int indexExisting = isiKeranjang.indexWhere((p) => p['id'] == produk['id']);
      if (indexExisting != -1) {
        isiKeranjang[indexExisting]['qty'] += qty;
      } else {
        isiKeranjang.add({
          'id': produk['id'],
          'nama_produk': produk['title'],
          'harga': produk['price_num'],
          'qty': qty,
          'image': produk['image'],
          'varian': varian ?? 'Default',
        });
      }
    });
    _showSuccessDialog();
  }

  void _showAddToCartBottomSheet(Map<String, dynamic> produk) {
    int tempQty = 1;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20, right: 20, top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(produk['image'], width: 80, height: 80, fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(width: 80, height: 80, color: Colors.grey.shade300, child: const Icon(Icons.image, color: Colors.grey)),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(produk['title'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text(produk['price'], style: TextStyle(color: primaryBrown, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumlah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove_circle_outline, color: tempQty > 1 ? primaryBrown : Colors.grey),
                            onPressed: () {
                              if (tempQty > 1) setBottomSheetState(() => tempQty--);
                            },
                          ),
                          Text('$tempQty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: Icon(Icons.add_circle_outline, color: primaryBrown),
                            onPressed: () => setBottomSheetState(() => tempQty++),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBrown,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _tambahKeKeranjang(produk, tempQty);
                      },
                      child: const Text('Masukkan Keranjang', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        );
      }
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10.0, offset: Offset(0.0, 10.0))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: primaryBrown, size: 80),
                const SizedBox(height: 20),
                Text('Masuk Keranjang!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryBrown)),
                const SizedBox(height: 15),
                const Text('Produk berhasil ditambahkan ke keranjang belanja Anda.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.black87)),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: primaryBrown, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Lanjut Belanja', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> daftarProduk = [
      {
        'id': 'p1', 'title': 'Tape Manis Besek', 'price': 'Rp 12.000', 'price_num': 12000, 'image': 'assets/images/tape_manis.jpeg',
        'deskripsi': 'Tape singkong khas Bondowoso yang difermentasi sempurna, menghasilkan rasa manis alami dan tekstur yang sangat lembut. Dikemas higienis dalam besek bambu tradisional yang menjaga aroma khas fermentasinya. Sangat cocok dinikmati bersama keluarga atau dijadikan oleh-oleh kerabat jauh.\n\n📦 Varian Kematangan:\n• Matang Hari Ini = Siap makan, rasa lebih manis & lembut\n• Matang Besok = Tingkat fermentasi pas saat diterima\n• Setengah Matang = Rasa belum terlalu manis/asam\n\n📌 Notes:\nMohon pilih varian kematangan sebelum checkout agar sesuai selera.'
      },
      {
        'id': 'p2', 'title': 'Kopi Khas Ijen', 'price': 'Rp 45.000', 'price_num': 45000, 'image': 'assets/images/kopi_ijen.jpg',
        'deskripsi': 'Biji kopi pilihan jenis Arabica yang dipanen langsung dari lereng Pegunungan Ijen. Kopi ini memiliki karakteristik rasa asam buah (fruity) yang segar dipadukan dengan aroma floral yang nikmat. Cocok untuk Anda pecinta kopi sejati yang ingin menikmati kopi asli Nusantara.'
      },
      {
        'id': 'p3', 'title': 'Batik Motif Lokal', 'price': 'Rp 120.000', 'price_num': 120000, 'image': 'assets/images/batik_lokal.jpg',
        'deskripsi': 'Kain batik tulis eksklusif dengan motif khas daerah berupa daun singkong dan kopi. Dibuat menggunakan material katun primisima yang halus, adem, dan sangat nyaman dipakai baik untuk acara formal maupun gaya kasual sehari-hari.'
      },
      {
        'id': 'p4', 'title': 'Keripik Singkong', 'price': 'Rp 15.000', 'price_num': 15000, 'image': 'assets/images/keripik_singkong.jpg',
        'deskripsi': 'Camilan keripik singkong renyah yang diiris tipis dan digoreng garing. Dibumbui dengan rempah-rempah pilihan serta varian rasa gurih rahasia yang bikin nagih. Camilan wajib untuk menemani waktu nonton atau berkumpul bersama teman.'
      },
      {
        'id': 'p5', 'title': 'Tape Bakar', 'price': 'Rp 25.000', 'price_num': 25000, 'image': 'assets/images/tape_bakar.jpg',
        'deskripsi': 'Tape bakar khas Bondowoso yang disajikan hangat dengan taburan gula merah. Rasanya manis dan lembut, cocok untuk camilan atau dessert setelah makan.'
      },
      {
        'id': 'p6', 'title': 'Pia Tape', 'price': 'Rp 35.000', 'price_num': 35000, 'image': 'assets/images/pia_tape.jpg',
        'deskripsi': 'Pia tape khas Bondowoso adalah camilan tradisional yang memadukan kulit pia renyah dengan isian tape singkong yang manis legit dan lembut. Kudapan ini menjadi salah satu buah tangan ikonik dari Bondowoso, menawarkan tekstur yang kontras antara kulit garing di luar dan isian yang lumer di dalam..'
      },
      {
        'id': 'p7', 'title': 'Dodol Tape', 'price': 'Rp 20.000', 'price_num': 20000, 'image': 'assets/images/dodol_tape.jpg',
        'deskripsi': 'Dodol tape adalah variasi dodol tradisional Indonesia yang memadukan tekstur kenyal legit khas dodol dengan aroma dan cita rasa unik hasil fermentasi tape. Jajanan ini sangat populer di berbagai daerah, seperti kawasan Jawa Timur (Jember), dan sering disajikan sebagai camilan manis atau hidangan saat hari raya..'
      },
    ];
    

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Katalog Oleh-oleh', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.black87, size: 28),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckoutPage(
                        isiKeranjang: isiKeranjang, 
                      ),
                    ),
                  );
                },
              ),
              if (totalItemKeranjang > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text(
                      '$totalItemKeranjang',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Cari tape, kopi, atau kerajinan...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: primaryBrown),
                  filled: true,
                  fillColor: creamColor,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 140,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildPromoBanner(const Color(0xFFA1887F), const Color(0xFF7E4A28), 'Diskon Tape Manis!', 'Beli 3 Kotak Gratis 1.\nKhusus hari ini.', Icons.inventory_2),
                  const SizedBox(width: 15),
                  _buildPromoBanner(const Color(0xFFD7CCC8), const Color(0xFF8D6E63), 'Promo Kopi Lokal', 'Kopi Arabica Ijen\nCashback s/d 20%', Icons.coffee_maker),
                ],
              ),
            ),
            const SizedBox(height: 25),
            
            // --- FITUR MULTI TESTIMONI ---
            _buildEndorsementBanner(),
            
            const SizedBox(height: 30),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Semua Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),
            const SizedBox(height: 15),
            GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.68, 
              ),
              itemCount: daftarProduk.length,
              itemBuilder: (context, index) {
                return _buildProductCard(daftarProduk[index]);
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> produk) {
    bool isLoved = _wishlist.contains(produk['id']);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    // Masuk ke detail produk
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailProdukPage(
                          produk: produk,
                          onAddToCart: _tambahKeKeranjang, 
                          isFavorite: _wishlist.contains(produk['id']),
                          onToggleFavorite: () => _toggleWishlist(produk['id']),
                        ),
                      ),
                    ).then((_) => _loadWishlist()); 
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.asset(
                      produk['image'], width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200, child: const Center(child: Icon(Icons.image, color: Colors.grey))),
                    ),
                  ),
                ),
                
                // --- FITUR LOVE DIUBAH MENJADI KAPSUL/PILL YANG AKTIF ---
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _toggleWishlist(produk['id']),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLoved ? Icons.favorite : Icons.favorite_border,
                              color: isLoved ? Colors.red : Colors.grey.shade600,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '100+ Suka', 
                              style: TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(produk['title'], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text(produk['price'], style: TextStyle(color: primaryBrown, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: creamColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => _showAddToCartBottomSheet(produk), 
                    child: Text('+ Keranjang', style: TextStyle(color: primaryBrown, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPromoBanner(Color color1, Color color2, String title, String subtitle, IconData icon) {
    return Container(
      width: 280, padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [color1, color2], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: color2.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]),
      child: Row(
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 5), Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3))])),
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 60),
        ],
      ),
    );
  }

  Widget _buildEndorsementBanner() {
    List<Map<String, dynamic>> testimonials = [
      {
        'name': 'Anggels',
        'city': 'Surabaya',
        'image': 'https://i.pravatar.cc/150?img=32',
        'review': '"Beli oleh-oleh lewat aplikasi ini praktis banget, pesanan langsung diantar ke hotel. Mantap! 👍"'
      },
      {
        'name': 'Budi Santoso',
        'city': 'Jakarta',
        'image': 'https://i.pravatar.cc/150?img=11',
        'review': '"Kualitas tape manisnya juara! Kemasan beseknya rapi, cocok banget buat oleh-oleh mertua di rumah."'
      },
      {
        'name': 'Rina Kirana',
        'city': 'Bandung',
        'image': 'https://i.pravatar.cc/150?img=5',
        'review': '"Awalnya ragu beli kopi online, pas sampai aromanya wangi banget. Fix bakal jadi langganan! ☕"'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text('Kata Mereka', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: testimonials.length,
            itemBuilder: (context, index) {
              final testi = testimonials[index];
              return Container(
                width: 310, 
                margin: const EdgeInsets.only(right: 15),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [creamColor, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFD7CCC8), width: 1.5),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 5))]
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3), 
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: primaryBrown, width: 2)), 
                      child: CircleAvatar(radius: 25, backgroundColor: Colors.brown, backgroundImage: NetworkImage(testi['image']))
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, 
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${testi['name']}, Wisatawan ${testi['city']}', 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87), 
                                  maxLines: 1, 
                                  overflow: TextOverflow.ellipsis
                                )
                              ),
                              const SizedBox(width: 5),
                              Icon(Icons.verified, color: primaryBrown, size: 14)
                            ]
                          ),
                          const SizedBox(height: 4),
                          Row(children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.amber, size: 12))),
                          const SizedBox(height: 6),
                          Text(
                            testi['review'], 
                            style: const TextStyle(fontSize: 11, color: Colors.black54, fontStyle: FontStyle.italic, height: 1.3), 
                            maxLines: 3, 
                            overflow: TextOverflow.ellipsis
                          ),
                        ]
                      )
                    )
                  ]
                )
              );
            }
          )
        )
      ]
    );
  }
}