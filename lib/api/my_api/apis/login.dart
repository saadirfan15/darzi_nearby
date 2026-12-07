import 'package:darzi_nearby/api/darzi_nearby_api.dart';

class LoginApi extends MyApi {
  LoginApi(super.api);

  User? get logedInUser => api.auth.currentUser;
  bool get isLoggedIn => logedInUser != null;

  /// Signs in an admin. Admin accounts are created in the Firebase console,
  /// and their UID is added to the `admins` collection there.
  Future<String?> login(LoginInfo login) async {
    try {
      login.throwIfNotValid();
      await api.auth.signInWithEmailAndPassword(
        email: login.email.value,
        password: login.password.value,
      );
      return null;
    } catch (e) {
      return handleError(e, "Account not Login");
    }
  }

  Future<void> logout() async {
    await api.auth.signOut();
  }
}
