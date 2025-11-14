import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ourapp/auth_service.dart';
import 'package:ourapp/giris_sayfasi.dart';
import 'package:ourapp/sohbetler_sayfasi.dart'; // YENİ ANA SAYFAMIZI ÇAĞIRIYORUZ!

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasData) {
            // YÖNLENDİRME DEĞİŞİKLİĞİ: Kullanıcıyı artık yeni ana sayfamıza yönlendiriyoruz.
            return const SohbetlerSayfasi();
          }
          else {
            return const GirisSayfasi();
          }
        },
      ),
    );
  }
}
