import 'package:flutter/material.dart';
import 'package:ourapp/auth_service.dart';

class GirisSayfasi extends StatefulWidget {
  const GirisSayfasi({super.key});

  @override
  State<GirisSayfasi> createState() => _GirisSayfasiState();
}

class _GirisSayfasiState extends State<GirisSayfasi> {
  final _emailGozetmeni = TextEditingController();
  final _sifreGozetmeni = TextEditingController();
  final _kullaniciAdiGozetmeni = TextEditingController();

  final _authService = AuthService();
  bool _girisModunda = true;

  @override
  void dispose() {
    _emailGozetmeni.dispose();
    _sifreGozetmeni.dispose();
    _kullaniciAdiGozetmeni.dispose();
    super.dispose();
  }

  void _modDegistir() {
    setState(() {
      _girisModunda = !_girisModunda;
    });
  }

  void _islemYap() {
    if (_girisModunda) {
      // YENİ: Kullanıcı adı ve şifre ile giriş yap
      _authService.signInWithUsernamePassword(
        _kullaniciAdiGozetmeni.text, // E-posta yerine kullanıcı adı gönderiyoruz
        _sifreGozetmeni.text,
      );
    } else {
      // Kayıt ol
      _authService.signUpWithEmailPassword(
        _emailGozetmeni.text,
        _sifreGozetmeni.text,
        _kullaniciAdiGozetmeni.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Center(
        child: SingleChildScrollView( // Klavye açıldığında taşmayı önlemek için
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.message, size: 80, color: Colors.grey[700]),
                const SizedBox(height: 40),

                // "Giriş Yap" modunda kullanıcı adı, "Kayıt Ol" modunda e-posta göster
                if (_girisModunda)
                  TextField(
                    controller: _kullaniciAdiGozetmeni,
                    decoration: const InputDecoration(hintText: 'Kullanıcı Adı'),
                  )
                else // Kayıt modunda hem kullanıcı adı hem e-posta göster
                  Column(
                    children: [
                      TextField(
                        controller: _kullaniciAdiGozetmeni,
                        decoration: const InputDecoration(hintText: 'Kullanıcı Adı'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailGozetmeni,
                        decoration: const InputDecoration(hintText: 'E-posta'),
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),

                const SizedBox(height: 10),
                TextField(
                  controller: _sifreGozetmeni,
                  decoration: const InputDecoration(hintText: 'Şifre'),
                  obscureText: true,
                ),
                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: _islemYap,
                  child: Text(_girisModunda ? "Giriş Yap" : "Kayıt Ol"),
                ),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: _modDegistir,
                  child: Text(
                    _girisModunda
                        ? "Hesabın yok mu? Kayıt Ol"
                        : "Zaten hesabın var mı? Giriş Yap",
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
