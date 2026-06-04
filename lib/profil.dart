import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'main.dart'; // Dibutuhkan untuk memanggil LoginPage saat Logout

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  // State untuk fitur toggle
  bool _isNotificationEnabled = true;

  // State untuk Data User dari SharedPreferences
  String _namaLengkap = 'Memuat...';
  String _email = 'Memuat...';

  // --- TEMA WARNA BARU (Sesuai Login & Splash) ---
  final Color textDark = const Color(0xFF3E2723);
  final Color primaryGradientStart = const Color(0xFFFF8F00); // Amber tua
  final Color primaryGradientEnd = const Color(0xFFFF5252); // Coral

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Load data saat halaman dibuka
  }

  // --- FUNGSI MENGAMBIL DATA DARI SHARED PREFERENCES ---
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // Mengambil data, jika kosong pakai nilai default
      _namaLengkap = prefs.getString('nama_lengkap') ?? 'Arya Putra Wijaya';
      _email = prefs.getString('username') ?? 'e42240296@student.polije.ac.id';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- HEADER PROFIL (TEMA BARU) ---
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Background Gradient
                Container(
                  height: 260,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2D1A13), // Deep Mocha
                        Color(0xFF5D4037), // Coklat Medium
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                ),
                
                // Judul di tengah atas
                const Positioned(
                  top: 50,
                  child: Text(
                    'Profil Saya',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                ),

                // Info Utama (Foto, Nama, Bio)
                Positioned(
                  top: 90,
                  child: Column(
                    children: [
                      // Foto Profil
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [primaryGradientStart, primaryGradientEnd]),
                            ),
                            child: CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.white,
                              child: Icon(Icons.person, size: 55, color: textDark),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.verified, color: Color(0xFFFF8F00), size: 24),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _namaLengkap, // NAMA DINAMIS
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Member Platinum',
                        style: TextStyle(color: primaryGradientStart, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),

            // --- BAGIAN 1: PENGATURAN AKUN ---
            _buildSectionTitle('Pengaturan Akun'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildProfileMenu(
                    icon: Icons.person_outline, 
                    title: 'Edit Informasi Personal', 
                    subtitle: _email, // EMAIL DINAMIS
                    color: primaryGradientStart,
                    onTap: () async {
                      // Pindah ke halaman edit, tunggu sampai kembali, lalu refresh data
                      await Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilePage()));
                      _loadUserData(); 
                    }
                  ),
                  _buildProfileMenu(
                    icon: Icons.location_on_outlined, 
                    title: 'Daftar Alamat Tersimpan', 
                    color: primaryGradientStart,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AddressPage()));
                    }
                  ),
                  // --- FITUR BARU: MENU TESTIMONI PELANGGAN ---
                  _buildProfileMenu(
                    icon: Icons.rate_review_outlined, 
                    title: 'Tulis Testimoni Pelanggan', 
                    subtitle: 'Beri nilai pengalaman belanjamu',
                    color: primaryGradientStart,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const WriteTestimoniPage()));
                    }
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // --- BAGIAN 2: KEAMANAN & PRIVASI ---
            _buildSectionTitle('Keamanan & Privasi'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildProfileMenu(
                    icon: Icons.lock_outline, 
                    title: 'Ubah Password & PIN', 
                    color: primaryGradientEnd,
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordPage()));
                    }
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // --- TOMBOL LOGOUT ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: ElevatedButton.icon(
                onPressed: () => _showLogoutDialog(context),
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari Akun', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: const Color(0xFFFFF0F0),
                  foregroundColor: Colors.red.shade700,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.red.shade200, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER PROFIL ---
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 25, right: 25, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textDark)),
      ),
    );
  }

  Widget _buildProfileMenu({
    required IconData icon, 
    required String title, 
    String? subtitle,
    required Color color,
    Widget? trailing,
    VoidCallback? onTap, 
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: textDark)),
        subtitle: subtitle != null ? Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)) : null,
        trailing: trailing ?? Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
        onTap: onTap, 
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
              const SizedBox(width: 10),
              const Text('Konfirmasi Keluar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isLoggedIn', false); // Hapus session login
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                    (Route<dynamic> route) => false,
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryGradientStart),
              child: const Text('Ya, Keluar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================================
// HALAMAN 1: EDIT PROFIL PAGE
// ============================================================================
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  Future<void> _loadCurrentData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('nama_lengkap') ?? '';
      _emailController.text = prefs.getString('username') ?? '';
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nama_lengkap', _nameController.text);
    await prefs.setString('username', _emailController.text);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui!')));
      Navigator.pop(context); // Kembali ke halaman profil
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil'), backgroundColor: const Color(0xFF2D1A13), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email (Username)', border: OutlineInputBorder())),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveData,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFFFF8F00),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Perubahan'),
            )
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// HALAMAN 2: MANAJEMEN ALAMAT 
// ============================================================================
class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _addressController.text = prefs.getString('alamat_pengiriman') ?? '';
    });
  }

  Future<void> _saveAddress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('alamat_pengiriman', _addressController.text);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Alamat berhasil disimpan!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alamat Pengiriman'), backgroundColor: const Color(0xFF2D1A13), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _addressController, 
              maxLines: 4, 
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap', 
                hintText: 'Contoh: Jl. Sudirman No. 12, Jember',
                border: OutlineInputBorder(),
              )
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveAddress,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFFFF8F00),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Alamat'),
            )
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// HALAMAN 3: UBAH PASSWORD
// ============================================================================
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  Future<void> _changePassword() async {
    final prefs = await SharedPreferences.getInstance();
    String? currentPassword = prefs.getString('password');

    if (_oldPasswordController.text != currentPassword) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password lama salah!'), backgroundColor: Colors.red));
      return;
    }

    if (_newPasswordController.text.isNotEmpty) {
      await prefs.setString('password', _newPasswordController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password berhasil diubah!'), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Password'), backgroundColor: const Color(0xFF2D1A13), foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _oldPasswordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password Lama', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _newPasswordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru', border: OutlineInputBorder())),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _changePassword,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFFFF5252),
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Password Baru'),
            )
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// HALAMAN 4: TULIS TESTIMONI (FITUR BARU)
// ============================================================================
class WriteTestimoniPage extends StatefulWidget {
  const WriteTestimoniPage({super.key});

  @override
  State<WriteTestimoniPage> createState() => _WriteTestimoniPageState();
}

class _WriteTestimoniPageState extends State<WriteTestimoniPage> {
  final TextEditingController _reviewController = TextEditingController();
  int _rating = 5; // Default bintang 5
  bool _isLoading = false;

  Future<void> _submitTestimoni() async {
    if (_reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Komentar tidak boleh kosong!'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);
    
    final prefs = await SharedPreferences.getInstance();
    
    // Ambil data user untuk testimoni
    String nama = prefs.getString('nama_lengkap') ?? 'Arya Putra Wijaya';
    // Ambil lokasi kota dari kalimat lokasi
    String lokasiAsli = prefs.getString('user_location') ?? 'Jember, IDN';
    String kota = lokasiAsli.split(',')[0]; // Hanya ambil nama kotanya saja

    // Format data testimoni baru
    Map<String, dynamic> testimoniBaru = {
      'name': nama,
      'city': kota,
      'image': 'https://i.pravatar.cc/150?u=${nama.replaceAll(" ", "")}', // Avatar random unik berdasarkan nama
      'review': '"${_reviewController.text.trim()}"',
      'rating': _rating.toString(),
    };

    // Tarik list testimoni yang sudah ada, lalu tambahkan yang baru
    List<String> listTestimoni = prefs.getStringList('user_testimonials') ?? [];
    listTestimoni.insert(0, jsonEncode(testimoniBaru)); // Taruh di paling atas
    
    await prefs.setStringList('user_testimonials', listTestimoni);

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Testimoni berhasil dikirim! Terima kasih.'), backgroundColor: Colors.green));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Tulis Testimoni', style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: const Color(0xFF2D1A13), 
        foregroundColor: Colors.white
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Bagaimana pengalaman belanja kamu di BONOLEH?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF3E2723)),
            ),
            const SizedBox(height: 30),
            
            // --- FITUR RATING BINTANG ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  iconSize: 45,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () {
                    setState(() {
                      _rating = index + 1;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 10),
            Text(
              _rating == 5 ? 'Sangat Puas! 😍' : 
              _rating == 4 ? 'Puas 🙂' : 
              _rating == 3 ? 'Biasa Saja 😐' : 
              _rating == 2 ? 'Kurang Puas 😕' : 'Sangat Kecewa 😞',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            
            const SizedBox(height: 40),

            // --- KOLOM KOMENTAR ---
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Komentar Kamu', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reviewController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Tuliskan pendapatmu tentang produk, pengiriman, atau pelayanan kami...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFFFF8F00), width: 2),
                ),
              ),
            ),
            
            const SizedBox(height: 40),

            // --- TOMBOL KIRIM ---
            ElevatedButton(
              onPressed: _isLoading ? null : _submitTestimoni,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: const Color(0xFFFF8F00),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 2,
              ),
              child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Kirim Testimoni', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}