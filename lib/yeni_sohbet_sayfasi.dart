import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ourapp/auth_service.dart';
import 'package:ourapp/ozel_sohbet_sayfasi.dart';

// Bu sayfa, yeni bir özel sohbet başlatmak için kullanıcıları listeler.
class YeniSohbetSayfasi extends StatefulWidget {
  const YeniSohbetSayfasi({super.key});

  @override
  State<YeniSohbetSayfasi> createState() => _YeniSohbetSayfasiState();
}

class _YeniSohbetSayfasiState extends State<YeniSohbetSayfasi> {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sohbet Edilecek Kişiyi Seç'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Veritabanındaki 'users' koleksiyonunu dinle
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Bir hata oluştu'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Kayıtlı kullanıcı bulunamadı.'));
          }

          return ListView(
            children: snapshot.data!.docs
                .map<Widget>((doc) => _buildUserListItem(context, doc))
                .toList(),
          );
        },
      ),
    );
  }

  // Tek bir kullanıcı için liste elemanı oluşturan metod
  Widget _buildUserListItem(BuildContext context, DocumentSnapshot document) {
    Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
    final currentUser = _authService.getCurrentUser();

    // Listede kendimizi göstermiyoruz.
    if (currentUser != null && currentUser.uid == data['uid']) {
      return Container();
    }

    return ListTile(
      leading: const Icon(Icons.person),
      title: Text(data['username'] ?? data['email'] ?? 'Bilinmeyen'),
      onTap: () {
        // Kullanıcıya tıklandığında, onu özel sohbet sayfasına yönlendir.
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OzelSohbetSayfasi(
              aliciKullaniciAdi: data['username'] ?? data['email']!,
              aliciKullaniciID: data['uid'],
            ),
          ),
        );
      },
    );
  }
}
