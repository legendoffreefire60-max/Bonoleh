import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash.dart';
import 'register.dart';
import 'menu.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange, 
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(), 
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _obscurePassword = true;

  final Color textDark = const Color(0xFF3E2723); 
  final Color primaryGradientStart = const Color(0xFFFF8F00); 
  final Color primaryGradientEnd = const Color(0xFFFF5252); 
  
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    String inputUser = _usernameController.text.trim();
    String inputPass = _passwordController.text;

    if (inputUser.isNotEmpty && inputPass.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      
      String? registeredUsername = prefs.getString('username');
      String? registeredPassword = prefs.getString('password');

      if (registeredUsername == null || registeredPassword == null) {
        _showErrorSnackBar('Akun belum terdaftar. Daftar dulu di bawah bro!');
        return;
      }

      if (inputUser == registeredUsername && inputPass == registeredPassword) {
        await prefs.setBool('isLoggedIn', true);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Login Berhasil! Selamat Datang.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 1),
          ),
        );
        
        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        });
      } else {
        _showErrorSnackBar('Username atau Password salah!');
      }
    } else {
      _showErrorSnackBar('Lengkapi data login kamu!');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- FUNGSI BARU UNTUK FITUR LUPA PASSWORD ---
  void _showForgotPasswordDialog() {
    final TextEditingController verifyUserController = TextEditingController();
    final TextEditingController newPassController = TextEditingController();
    bool isDialogObscure = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(Icons.lock_reset, color: primaryGradientStart, size: 28),
                  const SizedBox(width: 10),
                  Text('Reset Password', style: TextStyle(color: textDark, fontWeight: FontWeight.bold, fontSize: 20)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Masukkan username terdaftar untuk memverifikasi akun dan membuat password baru.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: verifyUserController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline, color: primaryGradientStart),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryGradientStart, width: 2)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: newPassController,
                    obscureText: isDialogObscure,
                    decoration: InputDecoration(
                      labelText: 'Password Baru',
                      prefixIcon: Icon(Icons.lock_outline, color: primaryGradientStart),
                      suffixIcon: IconButton(
                        icon: Icon(isDialogObscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                        onPressed: () {
                          setStateDialog(() {
                            isDialogObscure = !isDialogObscure;
                          });
                        },
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: primaryGradientStart, width: 2)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    String inputUser = verifyUserController.text.trim();
                    String newPass = newPassController.text;

                    if (inputUser.isEmpty || newPass.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Form tidak boleh kosong!'), backgroundColor: Colors.orange));
                      return;
                    }

                    final prefs = await SharedPreferences.getInstance();
                    String? registeredUsername = prefs.getString('username');

                    // Validasi apakah username cocok
                    if (registeredUsername != null && inputUser == registeredUsername) {
                      // Simpan password baru
                      await prefs.setString('password', newPass);
                      
                      if (context.mounted) {
                        Navigator.pop(context); // Tutup dialog
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Password berhasil diperbarui! Silakan login.', style: TextStyle(fontWeight: FontWeight.bold)),
                            backgroundColor: Colors.green.shade600,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      }
                    } else {
                      // Username salah / tidak ditemukan
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Username tidak ditemukan!'),
                            backgroundColor: Colors.redAccent.shade400,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGradientStart,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
  // --- AKHIR FUNGSI LUPA PASSWORD ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,        // Atas Putih
              Color(0xFFD7CCC8),   // Coklat muda (Kopi Susu)
              Color(0xFF8D6E63),   // Coklat terang
              Color(0xFF4E342E),   // Bawah Coklat gelap
            ],
            stops: [0.1, 0.4, 0.7, 1.0], 
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  
                  Image.asset(
                    'assets/images/Bonoleh logo.png', 
                    width: 250, 
                    height: 250,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 220,
                        height: 150,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.broken_image_rounded, color: Colors.black54, size: 50),
                            Text("Gambar error", style: TextStyle(color: Colors.black.withOpacity(0.6))),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(32.0),
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 30, offset: const Offset(0, 15))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat Datang!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
                        const SizedBox(height: 8),
                        Text('Silakan masuk untuk melanjutkan', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                        const SizedBox(height: 30),
                        
                        _buildInputField(
                          controller: _usernameController, 
                          icon: Icons.alternate_email_rounded, 
                          hintText: 'Username atau Email'
                        ),
                        const SizedBox(height: 20),
                        
                        _buildInputField(
                          controller: _passwordController, 
                          icon: Icons.lock_outline_rounded, 
                          hintText: 'Password', 
                          isObscure: _obscurePassword, 
                          onToggleObscure: () {
                            setState(() { _obscurePassword = !_obscurePassword; });
                          }
                        ),
                        
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            // --- BAGIAN TOMBOL LUPA PASSWORD DIAKTIFKAN ---
                            onPressed: _showForgotPasswordDialog, 
                            child: Text('Lupa Password?', style: TextStyle(color: primaryGradientStart, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 15),
                        
                        Container(
                          width: double.infinity,
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [primaryGradientStart, primaryGradientEnd],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGradientEnd.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              )
                            ]
                          ),
                          child: ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: const Text('Masuk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                        
                        const SizedBox(height: 25),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Belum punya akun? ', style: TextStyle(color: Colors.grey.shade700)),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
                              },
                              child: Text('Daftar di sini', style: TextStyle(fontWeight: FontWeight.bold, color: primaryGradientEnd)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller, 
    required IconData icon, 
    required String hintText, 
    bool isObscure = false, 
    VoidCallback? onToggleObscure
  }) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      style: TextStyle(color: textDark, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: primaryGradientStart),
        suffixIcon: onToggleObscure != null 
            ? IconButton(icon: Icon(isObscure ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey), onPressed: onToggleObscure) 
            : null,
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: primaryGradientStart, width: 2)),
      ),
    );
  }
}