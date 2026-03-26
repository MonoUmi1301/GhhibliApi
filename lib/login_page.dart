import 'package:flutter/material.dart';
import 'auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _pwController = TextEditingController();
  bool _isLoading = false;

  void _showMsg(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: isError ? Colors.red : Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.movie_filter, size: 100, color: Colors.green),
              const SizedBox(height: 16),
              const Text("Ghibli Fan App", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _pwController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
              ),
              const SizedBox(height: 24),

              if (_isLoading) 
                const CircularProgressIndicator()
              else ...[
                // ปุ่มเข้าสู่ระบบ
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() => _isLoading = true);
                      final user = await AuthService().loginWithEmail(_emailController.text, _pwController.text);
                      setState(() => _isLoading = false);
                      if (user == null) _showMsg("Login ล้มเหลว! ตรวจสอบอีเมล/รหัสผ่าน", isError: true);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    child: const Text("เข้าสู่ระบบ"),
                  ),
                ),
                const SizedBox(height: 12),
                
                // ปุ่มสมัครสมาชิก
                TextButton(
                  onPressed: () async {
                    if (_pwController.text.length < 6) {
                      _showMsg("รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร", isError: true);
                      return;
                    }
                    setState(() => _isLoading = true);
                    final user = await AuthService().registerWithEmail(_emailController.text, _pwController.text);
                    setState(() => _isLoading = false);
                    if (user != null) {
                      _showMsg("ลงทะเบียนสำเร็จ!");
                    } else {
                      _showMsg("สมัครไม่สำเร็จ! อีเมลอาจซ้ำหรือผิดรูปแบบ", isError: true);
                    }
                  },
                  child: const Text("ยังไม่มีบัญชี? สมัครสมาชิกใหม่ตรงนี้"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}