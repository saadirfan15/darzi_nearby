import 'package:darzi_nearby/api/darzi_nearby_api.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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

  /// Signs in with Google or Facebook ([provider] is 'google' or 'facebook').
  /// A first-time user gets a `users` document with [role].
  /// Returns an error message, '' when the user closed the window, or null.
  Future<String?> signInWithSocial(String provider, String role) async {
    final name = provider == 'google' ? 'Google' : 'Facebook';
    try {
      final AuthProvider p = provider == 'google'
          ? (GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}))
          : (FacebookAuthProvider()..addScope('email'));
      final cred = kIsWeb ? await api.auth.signInWithPopup(p) : await api.auth.signInWithProvider(p);
      final user = cred.user!;
      final doc = await _users.doc(user.uid).get();
      if (!doc.exists) {
        // Someone who already has a shop stays a darzi.
        final shop = await api.firestore.collection('darzi').doc(user.uid).get();
        final r = shop.exists ? AppRole.darzi : (role == AppRole.darzi ? AppRole.darzi : AppRole.customer);
        await _users.doc(user.uid).set({
          'role': r,
          'email': user.email ?? '',
          'created_at': FieldValue.serverTimestamp(),
        });
      }
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
        case 'web-context-canceled':
        case 'canceled':
          return '';
        case 'popup-blocked':
          return 'Your browser blocked the $name window. Please allow pop-ups and try again.';
        case 'operation-not-allowed':
          return '$name sign in is not turned on yet.';
        case 'account-exists-with-different-credential':
          return 'This email already has an account. Please sign in with email and password.';
        case 'unauthorized-domain':
          return 'This website is not allowed for $name sign in yet.';
        case 'network-request-failed':
          return 'No internet connection.';
        default:
          return '$name sign in failed. Please try again.';
      }
    } catch (e) {
      return handleError(e, '$name sign in failed');
    }
  }

  /// How the user signs in: 'password', 'google.com' or 'facebook.com'.
  List<String> get providers => logedInUser?.providerData.map((p) => p.providerId).toList() ?? const [];

  /// Changes the name shown on the profile. Returns an error or null.
  Future<String?> updateName(String name) async {
    try {
      await logedInUser?.updateDisplayName(name.trim());
      await logedInUser?.reload();
      return null;
    } catch (e) {
      return handleError(e, 'Name not saved');
    }
  }

  /// Saves a built-in picture as the profile photo. Returns an error or null.
  Future<String?> updatePhoto(String assetPath) async {
    try {
      await logedInUser?.updatePhotoURL(assetPath);
      await logedInUser?.reload();
      return null;
    } catch (e) {
      return handleError(e, 'Picture not saved');
    }
  }

  /// Emails a link for setting a new password. Returns an error or null.
  Future<String?> sendPasswordReset() async {
    final email = logedInUser?.email;
    if (email == null || email.isEmpty) return 'This account has no email address.';
    try {
      await api.auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') return 'Too many tries. Please wait a minute and try again.';
      if (e.code == 'network-request-failed') return 'No internet connection.';
      return 'Email not sent. Please try again.';
    } catch (e) {
      return handleError(e, 'Email not sent');
    }
  }

  Future<void> logout() async {
    await api.auth.signOut();
  }
}
