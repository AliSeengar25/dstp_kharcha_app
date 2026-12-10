import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final SharedPreferences prefs;

  AuthController(this.prefs);

  final userName = 'Ayesha'.obs;
  String email = '';
  String password = '';

  @override
  void onInit() {
    super.onInit();
    userName.value = prefs.getString('userName') ?? 'Ayesha';
    email = prefs.getString('userEmail') ?? '';
    password = prefs.getString('userPassword') ?? '';
  }

  void save() {
    prefs.setString('userName', userName.value);
    prefs.setString('userEmail', email);
    prefs.setString('userPassword', password);
  }

  void setUserName(String name) {
    userName.value = name;
    save();
  }

  void register(String name, String mail, String pass) {
    userName.value = name;
    email = mail.toLowerCase();
    password = pass;
    save();
  }

  String? login(String mail, String pass) {
    if (email.isEmpty) {
      return 'No account found. Please create an account first.';
    }
    if (mail.toLowerCase() != email) {
      return 'No account found with this email';
    }
    if (pass != password) {
      return 'Wrong password';
    }
    return null;
  }
}