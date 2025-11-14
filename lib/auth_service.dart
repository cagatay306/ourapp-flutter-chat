import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential?> signInWithUsernamePassword(String username, String password) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        print("Bu kullanıcı adına sahip bir kullanıcı bulunamadı.");
        return null;
      }

      final userDoc = querySnapshot.docs.first;
      final email = userDoc.data()['email'];

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("Giriş hatası: ${e.message}");
      return null;
    }
  }

  // NİHAİ, ÇALIŞAN, GARANTİLİ KAYIT FONKSİYONU
  Future<UserCredential?> signUpWithEmailPassword(String email, String password, String username) async {
    try {
      // 1. Adım: Kullanıcıyı Auth tarafında oluştur.
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. ADIM: KULLANICI KİMLİK KARTINI OLUŞTUR. BU SEFER FARKLI BİR YÖNTEMLE.
      // Bu yöntem, güvenlik kurallarının zamanlama sorununa takılmaz.
      // Doğrudan yeni oluşturulan kullanıcının referansını alıp, ona belgeyi yazıyoruz.
      DocumentReference userDocRef = _firestore.collection('users').doc(userCredential.user!.uid);
      await userDocRef.set({
        'uid': userCredential.user!.uid,
        'email': email,
        'username': username,
      });

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("Kayıt sırasında bir kimlik doğrulama hatası oluştu: ${e.code} - ${e.message}");
      return null;
    } catch (e) {
      print("Kayıt sırasında genel bir hata oluştu (Firestore?): $e");
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? getCurrentUser() {
    return _auth.currentUser;
  }
}
