import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ourapp/auth_service.dart';

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final _mesajYaziGozetmeni = TextEditingController();
  final _authService = AuthService();
  final _firestore = FirebaseFirestore.instance;
  final ScrollController _kaydirmaSorumlusu = ScrollController();

  late final _mevcutKullanici = _authService.getCurrentUser()!;

  @override
  void dispose() {
    _mesajYaziGozetmeni.dispose();
    _kaydirmaSorumlusu.dispose();
    super.dispose();
  }
  
  Future<void> _mesajGonder() async {
    if (_mesajYaziGozetmeni.text.trim().isNotEmpty) {
      final mesajMetni = _mesajYaziGozetmeni.text;
      _mesajYaziGozetmeni.clear();

      // NİHAİ DÜZELTME: Mesajı göndermeden önce, kullanıcı belgesini al.
      final kullaniciDoc = await _firestore.collection('users').doc(_mevcutKullanici.uid).get();
      String kullaniciAdi = _mevcutKullanici.email ?? 'E-posta Yok'; // Varsayılan olarak e-postayı ata

      // Eğer kullanıcı belgesi varsa ve içinde 'username' alanı varsa, onu kullan.
      if (kullaniciDoc.exists && kullaniciDoc.data()!.containsKey('username')) {
        kullaniciAdi = kullaniciDoc.data()!['username'];
      }

      await _firestore.collection('mesajlar').add({
        'metin': mesajMetni,
        'zaman': Timestamp.now(),
        'gonderenID': _mevcutKullanici.uid,
        'gonderenKullaniciAdi': kullaniciAdi, // Artık her zaman bir değer olacak.
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Genel Sohbet')),
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('mesajlar').orderBy('zaman', descending: false).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Henüz hiç mesaj yok...'));
                }
                
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_kaydirmaSorumlusu.hasClients) {
                    _kaydirmaSorumlusu.jumpTo(_kaydirmaSorumlusu.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: _kaydirmaSorumlusu,
                  padding: const EdgeInsets.all(8.0),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final mesajVerisi = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                    final bool benGonderdim = mesajVerisi['gonderenID'] == _mevcutKullanici.uid;

                    return Align(
                      alignment: benGonderdim ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: benGonderdim ? Colors.teal[100] : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(benGonderdim ? 16 : 0),
                            bottomRight: Radius.circular(benGonderdim ? 0 : 16),
                          ),
                          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 1, blurRadius: 3)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mesajVerisi['gonderenKullaniciAdi'] ?? 'Bilinmeyen',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal[800]),
                            ),
                            const SizedBox(height: 4),
                            Text(mesajVerisi['metin'] ?? '', style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), spreadRadius: 1, blurRadius: 5)]),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mesajYaziGozetmeni,
                      decoration: const InputDecoration(hintText: 'Genel sohbete mesaj yaz...', border: InputBorder.none),
                      onSubmitted: (metin) => _mesajGonder(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send, color: Theme.of(context).colorScheme.primary),
                    onPressed: _mesajGonder,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
