import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ourapp/auth_service.dart';

class ProfilSayfasi extends StatefulWidget {
  const ProfilSayfasi({super.key});

  @override
  State<ProfilSayfasi> createState() => _ProfilSayfasiState();
}

class _ProfilSayfasiState extends State<ProfilSayfasi> {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _kullaniciAdiGozetmeni = TextEditingController();
  String _mevcutKullaniciAdi = "Yükleniyor...";

  @override
  void initState() {
    super.initState();
    _mevcutKullaniciAdiniGetir();
  }

  Future<void> _mevcutKullaniciAdiniGetir() async {
    final currentUser = _authService.getCurrentUser()!;
    final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
    // Belge var mı ve içinde 'username' alanı var mı diye kontrol et.
    if (userDoc.exists && userDoc.data()!.containsKey('username')) {
      final currentUsername = userDoc.data()!['username'] as String;
      setState(() {
        _kullaniciAdiGozetmeni.text = currentUsername;
        _mevcutKullaniciAdi = currentUsername;
      });
    } else {
      // Eğer belge veya kullanıcı adı yoksa, alanı boş bırak.
      setState(() {
        _mevcutKullaniciAdi = "Henüz Belirlenmemiş";
      });
    }
  }

  // KULLANICI ADINI GÜNCELLEME (NİHAİ, GÜVENLİ YÖNTEM)
  Future<void> _kullaniciAdiniGuncelle() async {
    final currentUser = _authService.getCurrentUser()!;
    final yeniKullaniciAdi = _kullaniciAdiGozetmeni.text.trim();

    if (yeniKullaniciAdi.isNotEmpty) {
      try {
        // .update() yerine .set() ve merge:true kullanıyoruz.
        // Bu, belge yoksa onu oluşturur, varsa sadece belirtilen alanı günceller.
        // Bu, "not-found" hatasını KESİNLİKLE çözer.
        await _firestore.collection('users').doc(currentUser.uid).set({
          'username': yeniKullaniciAdi,
          'uid': currentUser.uid, // Belge yeni oluşuyorsa bu bilgileri de ekleyelim.
          'email': currentUser.email, // Belge yeni oluşuyorsa bu bilgileri de ekleyelim.
        }, SetOptions(merge: true));
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kullanıcı adınız başarıyla güncellendi!')),
        );
        Navigator.pop(context); // İşlem bitince bir önceki sayfaya geri dön.
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Bir hata oluştu: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profili Düzenle'),
      ),
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 0,
              color: Colors.white,
              child: ListTile(
                leading: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                title: const Text('Mevcut Kullanıcı Adınız'),
                subtitle: Text(
                  _mevcutKullaniciAdi,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 40),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Kullanıcı adını değiştir:',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _kullaniciAdiGozetmeni,
                      decoration: const InputDecoration(
                        hintText: 'Yeni kullanıcı adınız',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.edit),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _kullaniciAdiniGuncelle,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Kaydet'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
