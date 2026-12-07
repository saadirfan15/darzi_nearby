import 'package:darzi_nearby/api/darzi_nearby_api.dart';

class LoginApi extends MyApi {
  LoginApi(super.api);

  User? get logedInUser => api.auth.currentUser;
  bool get isLoggedIn => logedInUser != null;

  /// True when the signed-in user is listed in the `admins` collection.
  /// Admins are added by hand in the Firebase console.
  Future<bool> isAdmin() async {
    final user = logedInUser;
    if (user == null) return false;
    try {
      final snap =
          await api.firestore.collection('admins').doc(user.uid).get();
      return snap.exists;
    } catch (_) {
      return false;
    }
  }

  /// Signs in an admin. Returns an error message, or null on success.
  Future<String?> login(LoginInfo login) async {
    final err = await signIn(login);
    if (err != null) return err;
    if (!await isAdmin()) {
      await logout();
      return 'This account is not an admin.';
    }
    return null;
  }

  /// Signs in any user (admin or darzi). Returns an error message or null.
  Future<String?> signIn(LoginInfo login) async {
    try {
      login.throwIfNotValid();
      await api.auth.signInWithEmailAndPassword(
        email: login.email.value,
        password: login.password.value,
      );
      return null;
    } catch (e) {
      return handleError(e, "Sign in failed");
    }
  }

  /// Creates a darzi (shop owner) account. Returns an error message or null.
  Future<String?> signUpDarzi(LoginInfo login) async {
    try {
      login.throwIfNotValid();
      await api.auth.createUserWithEmailAndPassword(
        email: login.email.value,
        password: login.password.value,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'An account with this email already exists. Please sign in.';
        case 'weak-password':
          return 'Password must be at least 6 characters long.';
        case 'invalid-email':
          return 'Please enter a valid email.';
        default:
          return 'Account not created. Please try again.';
      }
    } catch (e) {
      return handleError(e, "Account not created");
    }
  }

  Future<void> logout() async {
    await api.auth.signOut();
  }
}
