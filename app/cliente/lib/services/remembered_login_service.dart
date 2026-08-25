import 'package:shared_preferences/shared_preferences.dart';

class RememberedLoginService {
  static const String _emailKey = 'remembered_login_email';

  Future<void> salvarEmail(String email) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_emailKey, email.trim());
  }

  Future<String?> carregarEmail() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.getString(_emailKey);
  }

  Future<void> limparEmail() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_emailKey);
  }
}
