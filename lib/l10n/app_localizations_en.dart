// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chats => 'Chats';

  @override
  String get profile => 'Profile';

  @override
  String get signOut => 'Sign Out';

  @override
  String get generalChat => 'General Chat';

  @override
  String get groupSubtitle => 'Public group for everyone';

  @override
  String get startNewChat => 'Start New Chat';

  @override
  String get noPrivateChats => 'You have no private chats yet.';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get email => 'Email';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get noAccountPrompt => 'Don\'t have an account? Sign Up';

  @override
  String get hasAccountPrompt => 'Already have an account? Sign In';
}
