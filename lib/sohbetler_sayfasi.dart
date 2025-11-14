import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ourapp/ana_sayfa.dart';
import 'package:ourapp/auth_service.dart';
import 'package:ourapp/profil_sayfasi.dart';
import 'package:ourapp/yeni_sohbet_sayfasi.dart';
import 'package:ourapp/ozel_sohbet_sayfasi.dart';

class SohbetlerSayfasi extends StatefulWidget {
  const SohbetlerSayfasi({super.key});

  @override
  State<SohbetlerSayfasi> createState() => _SohbetlerSayfasiState();
}

class _SohbetlerSayfasiState extends State<SohbetlerSayfasi> {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final _mevcutKullanici = _authService.getCurrentUser()!;

  void _yeniSohbetBaslat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const YeniSohbetSayfasi()),
    );
  }

  void _cikisYap() {
    _authService.signOut();
  }

  void _profiliAc() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilSayfasi()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sohbetler'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profil') {
                _profiliAc();
              } else if (value == 'cikis') {
                _cikisYap();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'profil',
                child: Text('Profil'),
              ),
              const PopupMenuItem<String>(
                value: 'cikis',
                child: Text('Çıkış Yap'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _yeniSohbetBaslat,
        child: const Icon(Icons.message),
      ),
      body: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.group)),
            title: const Text('Genel Sohbet'),
            subtitle: const Text('Herkesin konuştuğu ortak grup'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AnaSayfa()),
              );
            },
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('sohbet_odalari')
                  .where('users', arrayContains: _mevcutKullanici.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Bir hata oluştu'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Henüz özel sohbetiniz yok. Yeni bir sohbet başlatın!'));
                }

                return ListView(
                  children: snapshot.data!.docs
                      .map((doc) => _buildSohbetListItem(doc))
                      .toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSohbetListItem(DocumentSnapshot document) {
    Map<String, dynamic> data = document.data()! as Map<String, dynamic>;

    final userDetails = data['user_details'] as Map<String, dynamic>;
    String digerKullaniciID = userDetails.keys.firstWhere((id) => id != _mevcutKullanici.uid, orElse: () => '');
    String digerKullaniciAdi = userDetails[digerKullaniciID] ?? 'Bilinmeyen Kullanıcı';

    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text(digerKullaniciAdi),
      subtitle: const Text('Son mesaj...'),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OzelSohbetSayfasi(
              aliciKullaniciAdi: digerKullaniciAdi,
              aliciKullaniciID: digerKullaniciID,
            ),
          ),
        );
      },
    );
  }
}
