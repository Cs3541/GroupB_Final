import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthPresenter {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser!.authentication;
      
      final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken
      );
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      print("Signed in as: ${userCredential.user?.displayName}");
    }catch (e) {
      print("error during Google Sign-in: $e");
    }
  }
}