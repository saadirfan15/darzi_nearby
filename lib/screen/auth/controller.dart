import 'package:darzi_nearby/darzi_nearby.dart';

class AuthController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  /// 0 = sign in, 1 = create account.
  final mode = 0.obs;

  /// Account type picked when creating an account.
  final role = AppRole.customer.obs;
  final loading = false.obs;
  final hidePassword = true.obs;

  bool get isSignUp => mode.value == 1;

  @override
  void onInit() {
    super.onInit();
    // Old links: /darzi/join opens "create a darzi account".
    if (Get.currentRoute.startsWith('/darzi')) {
      mode.value = 1;
      role.value = AppRole.darzi;
    }
  }

  String? validateEmail(String? v) => Email(v ?? '').isValid;
  String? validatePassword(String? v) => Password(v ?? '').isValid;

  void setMode(int m) {
    mode.value = m;
    formKey.currentState?.reset();
  }

  Future<void> submit() async {
    if (loading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    try {
      final info = LoginInfo(email: email.text, password: password.text);
      final err = isSignUp
          ? await server.login.signUp(info, role.value)
          : await server.login.signIn(info);
      if (err != null) {
        showDNMessage(err);
        return;
      }
      await Session.goHome();
    } catch (e) {
      showDNMessage(e.toString());
    } finally {
      loading.value = false;
    }
  }

  Future<void> browse() => Session.openCustomerApp();

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}
