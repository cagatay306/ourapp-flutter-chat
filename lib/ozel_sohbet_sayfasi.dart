import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ourapp/auth_service.dart';

class OzelSohbetSayfasi extends StatefulWidget {
  final String aliciKullaniciAdi;
  final String aliciKullaniciID;

  const OzelSohbetSayfasi({
    super.key,
    required this.aliciKullaniciAdi,
    required this.aliciKullaniciID,
  });

  @override
  State<OzelSohbetSayfasi> createState() => _OzelSohbetSayfasiState();
}

class _OzelSohbetSayfasiState extends State<OzelSohbetSayfasi> {
  final _mesajYaziGozetmeni = TextEditingController();
  final _authService = AuthService();
  final _firestore = FirebaseFirestore.instance;
  final ScrollController _kaydirmaSorumlusu = ScrollController();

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

      final mevcutKullanici = _authService.getCurrentUser()!;
      final zamanDamgasi = Timestamp.now();

      final kullaniciDoc = await _firestore.collection('users').doc(mevcutKullanici.uid).get();
      final gonderenKullaniciAdi = kullaniciDoc.data()?['username'] ?? mevcutKullanici.email;

      List<String> ids = [mevcutKullanici.uid, widget.aliciKullaniciID];
      ids.sort();
      String sohbetOdasiID = ids.join("_");

      final sohbetOdasiRef = _firestore.collection('sohbet_odalari').doc(sohbetOdasiID);
      sohbetOdasiRef.set({
        'users': ids,
        'user_details': {
          mevcutKullanici.uid: gonderenKullaniciAdi,
          widget.aliciKullaniciID: widget.aliciKullaniciAdi,
        }
      }, SetOptions(merge: true));

      await sohbetOdasiRef.collection('mesajlar').add({
        'metin': mesajMetni,
        'zaman': zamanDamgasi,
        'gonderenID': mevcutKullanici.uid,
        'gonderenKullaniciAdi': gonderenKullaniciAdi,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mevcutKullanici = _authService.getCurrentUser()!;
    List<String> ids = [mevcutKullanici.uid, widget.aliciKullaniciID];
    ids.sort();
    String sohbetOdasiID = ids.join("_");

    return Scaffold(
      appBar: AppBar(title: Text(widget.aliciKullaniciAdi)),
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('sohbet_odalari')
                  .doc(sohbetOdasiID)
                  .collection('mesajlar')
                  .orderBy('zaman', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text("${widget.aliciKullaniciAdi} ile sohbeti başlat!"));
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
                    final bool benGonderdim = mesajVerisi['gonderenID'] == mevcutKullanici.uid;

                    return Align(
                      alignment: benGonderdim ? Alignment.centerRight : Alignment.centerLeft,
                      // YENİ: Sohbet balonu tasarımı
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: benGonderdim ? Colors.teal[200] : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(benGonderdim ? 20 : 0),
                            bottomRight: Radius.circular(benGonderdim ? 0 : 20),
                          ),
                           boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 1, blurRadius: 3)],
                        ),
                        child: Text(mesajVerisi['metin'] ?? '', style: const TextStyle(fontSize: 16)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // YENİ: Mesaj yazma kutusu tasarımı
          Container(
             padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), spreadRadius: 1, blurRadius: 5)]),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mesajYaziGozetmeni,
                      decoration: const InputDecoration(hintText: 'Bir mesaj yaz...', border: InputBorder.none),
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
