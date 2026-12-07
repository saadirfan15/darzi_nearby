import 'package:darzi_nearby/api/darzi_nearby_api.dart';

class LoginApi extends MyApi {
  LoginApi(super.api);

  User? get logedInUser => api.auth.currentUser;
  bool get isLoggedIn => logedInUser != null;

  CollectionReference get _users => api.firestore.collection('users');

  /// Waits for Firebase to restore a saved sign-in (needed after a page
  /// reload on the web), then returns the user or null.
  Future<User?> restoreSession() async {
    try {
      return await api.auth
          .authStateChanges()
          .first
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      return api.auth.currentUser;
    }
  }

  /// True when the signed-in user is listed in the `admins` collection.
  /// Admins are added by hand in the Firebase console.
  Future<bool> isAdmin() async {
    final user = logedInUser;
    if (user == null) return false;
    try {
      final snap = await api.firestore.collection('admins').doc(user.uid).get();
      return snap.exists;
    } catch (_) {
      return false;
    }
  }

  /// Role of the signed-in user, or null when nobody is signed in.
  Future<String?> getRole() async {
    final user = logedInUser;
    if (user == null) return null;
    if (await isAdmin()) return AppRole.admin;
    try {
      final snap = await _users.doc(user.uid).get();
      final data = snap.data() as Map<String, dynamic>?;
      final role = data?['role'];
      if (role == AppRole.darzi || role == AppRole.customer) return role;
      // Accounts made before roles existed: a shop means a darzi.
      final shop = await api.firestore.collection('darzi').doc(user.uid).get();
      return shop.exists ? AppRole.darzi : AppRole.customer;
    } catch (_) {
      return AppRole.customer;
    }
  }

  /// Signs in any user. Returns an error message, or null on success.
  Future<String?> signIn(LoginInfo login) async {
    try {
      login.throwIfNotValid();
      await api.auth.signInWithEmailAndPassword(
        email: login.email.value,
        password: login.password.value,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
          return 'Email or password is wrong.';
        case 'too-many-requests':
          return 'Too many tries. Please wait a minute and try again.';
        case 'network-request-failed':
          return 'No internet connection.';
        default:
          return 'Sign in failed. Please try again.';
      }
    } catch (e) {
      return handleError(e, 'Sign in failed');
    }
  }

  /// Creates a customer or darzi account. Returns an error message or null.
  Future<String?> signUp(LoginInfo login, String role) async {
    if (role != AppRole.customer && role != AppRole.darzi) {
      return 'Please choose an account type.';
    }
    try {
      login.throwIfNotValid();
      final cred = await api.auth.createUserWithEmailAndPassword(
        email: login.email.value,
        password: login.password.value,
      );
      await _users.doc(cred.user!.uid).set({
        'role': role,
        'email': login.email.value,
        'created_at': FieldValue.serverTimestamp(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'An account with this email already exists. Please sign in.';
        case 'weak-password':
          return 'Password must be at least 6 characters long.';
        case 'invalid-email':
          return 'Please enter a valid email.';
        case 'network-request-failed':
          return 'No internet connection.';
        default:
          return 'Account not created. Please try again.';
      }
    } catch (e) {
      return handleError(e, 'Account not created');
    }
  }

  Future<void> logout() async {
    await api.auth.signOut();
  }
}
