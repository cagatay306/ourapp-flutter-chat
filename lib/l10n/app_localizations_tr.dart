// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get chats => 'Sohbetler';

  @override
  String get profile => 'Profil';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get generalChat => 'Genel Sohbet';

  @override
  String get groupSubtitle => 'Herkesin konuştuğu ortak grup';

  @override
  String get startNewChat => 'Yeni Sohbet Başlat';

  @override
  String get noPrivateChats => 'Henüz özel sohbetiniz yok.';

  @override
  String get username => 'Kullanıcı Adı';

  @override
  String get password => 'Şifre';

  @override
  String get email => 'E-posta';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get signUp => 'Kayıt Ol';

  @override
  String get noAccountPrompt => 'Hesabın yok mu? Kayıt Ol';

  @override
  String get hasAccountPrompt => 'Zaten hesabın var mı? Giriş Yap';
}
