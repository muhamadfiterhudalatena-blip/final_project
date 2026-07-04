import 'package:final_project/page.dart';
import 'package:flutter/material.dart';
import 'package:final_project/dbhel_per.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool isLogin = true;
  final TextEditingController Nama = TextEditingController();
  final TextEditingController Password = TextEditingController();
  final TextEditingController konfirmasiPassword = TextEditingController();

  @override
  void dispose() {
    Nama.dispose();
    Password.dispose();
    konfirmasiPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const SizedBox(height: 40),

              const Text(
                'Catatan_Pribadi',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 40),
              Image.asset('images/gambar_depan.png'),
              const SizedBox(height: 40),
              TextField(
                controller: Nama,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  icon: Icon(Icons.abc),
                ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: Password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.numbers),
                ),
              ),
              if (!isLogin) ...[
                const SizedBox(height: 25),
                TextField(
                  controller: konfirmasiPassword,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Password',
                    icon: Icon(Icons.password),
                  ),
                ),
              ],
              const SizedBox(height: 25),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  DbhelPer db = DbhelPer();

                  if (isLogin) {
                    bool loginSukses = await db.checklogin(
                      Nama.text,
                      Password.text,
                    );

                    if (!mounted) return;

                    if (loginSukses) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => pageHalaman()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Login Gagal! Akun tidak ditemukan.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } else {
                    if (Password.text == konfirmasiPassword.text &&
                        Nama.text.isNotEmpty &&
                        Password.text.isNotEmpty) {
                      await db.register(Nama.text, Password.text);

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registrasi Berhasil! Anda sudah bisa login',
                          ),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 3),
                        ),
                      );

                      setState(() {
                        isLogin = true;
                        Nama.clear();
                        Password.clear();
                        konfirmasiPassword.clear();
                      });
                    } else {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Registrasi Gagal! Pastikan data sesuai dan tidak kosong',
                          ),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 3),
                        ),
                      );
                    }
                  }
                },
                child: Text(isLogin ? 'Login' : 'Registrasi'),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin
                      ? 'Belum Punya Akun? Silahkan Registrasi'
                      : 'Sudah Punya Akun? Silahkan Masuk',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
