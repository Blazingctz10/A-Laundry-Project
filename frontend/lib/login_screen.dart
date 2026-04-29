import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart'; 
import 'register_screen.dart'; // Import halaman daftar

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // --- CONTROLLER & STATE ---
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordObscured = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  
  // Warna Identitas Ayo Cuci
  final Color primaryOrange = const Color(0xFFF25C3B);

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();
  }

  // Memuat email jika "Ingat Saya" pernah dicentang
  Future<void> _loadSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      setState(() {
        _emailController.text = savedEmail;
        _rememberMe = true;
      });
    }
  }

  // --- FUNGSI LOGIN KE BACKEND GOLANG ---
  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Email dan Password wajib diisi!");
      return;
    }

    setState(() => _isLoading = true);

    // Penentuan URL API (Localhost vs Android Emulator)
    String baseUrl = "http://localhost:8080"; 
    if (!kIsWeb && Platform.isAndroid) {
      baseUrl = "http://10.0.2.2:8080"; 
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": _emailController.text,
          "password": _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // SIMPAN TOKEN KE MEMORI HP
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', data['token']);
        
        // Logika "Ingat Saya"
        if (_rememberMe) {
          await prefs.setString('saved_email', _emailController.text);
        } else {
          await prefs.remove('saved_email'); 
        }

        if (mounted) {
          // MASUK KE DASHBOARD (HOME)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      } else {
        _showError(data['error'] ?? "Gagal login. Periksa kembali akun Anda.");
      }
    } catch (e) {
      _showError("Koneksi gagal. Pastikan server Golang sudah menyala.");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red.shade700)
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Stack(
        children: [
          // BACKGROUND HEADER ORANYE
          Container(
            height: MediaQuery.of(context).size.height * 0.35,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF25C3B), Color(0xFFFF7A59)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          // AREA KONTEN
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // TOMBOL KEMBALI
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                      label: const Text("Kembali", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  Image.asset('assets/images/Logo.png', height: 60), // Aset Logo Anda
                  const SizedBox(height: 20),

                  // KOTAK PUTIH (FORM LOGIN)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: Text("Welcome", 
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFF25C3B))
                          )
                        ),
                        const SizedBox(height: 8),
                        const Text("Mari lihat apa yang Anda kerjakan selanjutnya!", 
                          textAlign: TextAlign.center, 
                          style: TextStyle(color: Colors.grey, fontSize: 12)
                        ),
                        const SizedBox(height: 24),
                        
                        // Gambar Ilustrasi Tengah
                        Center(child: Image.asset('assets/images/Asset_One.png', height: 130)),
                        const SizedBox(height: 24),

                        // INPUT EMAIL
                        const Text("Email", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: "Email anda",
                            prefixIcon: const Icon(Icons.email_outlined),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // INPUT PASSWORD
                        const Text("Password", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordController,
                          obscureText: _isPasswordObscured,
                          decoration: InputDecoration(
                            hintText: "Password anda",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_isPasswordObscured ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _isPasswordObscured = !_isPasswordObscured),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                        
                        // FITUR INGAT SAYA & LUPA PASSWORD
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  activeColor: primaryOrange,
                                  onChanged: (v) => setState(() => _rememberMe = v!),
                                ),
                                const Text("Ingat saya", style: TextStyle(fontSize: 12)),
                              ],
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text("Lupa password?", style: TextStyle(color: Colors.red, fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // TOMBOL LOGIN UTAMA
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 0,
                          ),
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                              : const Text("LOGIN", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                        ),
                        
                        const SizedBox(height: 16),

                        // TOMBOL GOOGLE
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          onPressed: () {},
                          icon: Image.asset('assets/images/googlelogo.png', height: 20),
                          label: const Text("Masuk dengan Google", style: TextStyle(color: Colors.black87, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // LINK DAFTAR SEKARANG
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Belum punya akun? ", style: TextStyle(fontSize: 13)),
                      GestureDetector(
                        onTap: () {
                          // NAVIGASI KE REGISTER SCREEN
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterScreen()),
                          );
                        },
                        child: Text("Daftar sekarang", 
                          style: TextStyle(color: primaryOrange, fontWeight: FontWeight.bold, fontSize: 13)
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text("v.1.2", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}