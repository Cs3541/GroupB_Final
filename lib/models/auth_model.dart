import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> loginAsGuest() async {
    try {
      await _auth.signInAnonymously();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = 
        await GoogleSignIn.instance.authenticate();
      
      if (googleUser == null) {
        return 'Google sign-in was cancelled';
      }

      final GoogleSignInAuthentication googleAuth = 
        googleUser.authentication;

      if (googleAuth.idToken == null) {
        return 'Google did not provide an ID token';
      }
      
      final AuthCredential credential = 
        GoogleAuthProvider.credential(
          idToken: googleAuth.idToken
      );

      final UserCredential userCredential = 
        await _auth.signInWithCredential(credential);
      
      final user = userCredential.user;

      if (user == null) {
        return 'Firebase futhentication failed';
      }

      print('Google sign-in successful');
      print('Name: ${user.displayName}');
      print('Email: ${user.email}');
      print('UID: ${user.uid}');
      print('Anonymous?: ${user.isAnonymous}');

      return null;

    } on FirebaseAuthException catch (e) {
      return 'Firebase error (${e.code}): ${e.message}';
    } catch (e) {
      return 'Google sign-in error: $e';
    }
  }

  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;
}