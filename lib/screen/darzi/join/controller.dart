import 'package:darzi_nearby/darzi_nearby.dart';

class DarziJoinController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  /// true = create a new account, false = sign in to an existing one.
  final isSignUp = true.obs;
  final loading = false.obs;
  final hidePassword = true.obs;

  String? validateEmail(String? v) => Email(v ?? '').isValid;
  String? validatePassword(String? v) => Password(v ?? '').isValid;
  String? validateConfirm(String? v) =>
      v != password.text ? 'Passwords do not match' : null;

  void setMode(bool signUp) {
    isSignUp.value = signUp;
    formKey.currentState?.reset();
  }

  Future<void> submit() async {
    if (loading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    try {
      final info = LoginInfo(email: email.text, password: password.text);
      final err = isSignUp.value
          ? await server.login.signUpDarzi(info)
          : await server.login.signIn(info);
      if (err != null) {
        showGlassMessage(err);
        return;
      }
      MyApp.routes.darziShop.offAllNamed();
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
    confirm.dispose();
    super.onClose();
  }
}
