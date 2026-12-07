import 'package:darzi_nearby/darzi_nearby.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final loading = false.obs;
  final hidePassword = true.obs;

  String? validateEmail(String? v) => Email(v ?? '').isValid;
  String? validatePassword(String? v) => Password(v ?? '').isValid;

  Future<void> doLogin() async {
    if (loading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    try {
      final res = await server.login.login(
        LoginInfo(email: email.text, password: password.text),
      );
      if (res == null) {
        MyApp.routes.adminHome.offAllNamed();
      } else {
        showGlassMessage(res);
      }
    } catch (e) {
      showGlassMessage(e.toString());
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}
