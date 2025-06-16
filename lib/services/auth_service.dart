import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Initialize GoogleSignIn with proper configuration
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
    // Your actual Web client ID from Firebase Console
    serverClientId: '930079614079-idqc5bj4sltj64aipq5frdtmcr3jt0ij.apps.googleusercontent.com',
  );

  // Stream to listen for authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get the current user's UID
  String? getCurrentUserUid() {
    return _auth.currentUser?.uid;
  }

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      print('Starting Google Sign-In process...');

      // Check if Google Play Services is available
      final bool isAvailable = await _googleSignIn.isSignedIn();
      print('Google Sign-In availability check: $isAvailable');

      // Clear any previous sign-in state
      await _googleSignIn.signOut();
      print('Cleared previous sign-in state');

      // Start the sign-in process
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('Google Sign-In was canceled by user');
        return null;
      }

      print('Google user obtained: ${googleUser.email}');

      // Get authentication details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      print('Access Token: ${googleAuth.accessToken != null ? 'Present' : 'Missing'}');
      print('ID Token: ${googleAuth.idToken != null ? 'Present' : 'Missing'}');

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        print('Error: Missing authentication tokens');
        return null;
      }

      // Create credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('Firebase credential created successfully');

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      print('Successfully signed in with Firebase: ${userCredential.user?.displayName}');
      print('User UID: ${userCredential.user?.uid}');

      return userCredential.user;

    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      rethrow;
    } on Exception catch (e) {
      print('Exception during Google Sign-In: $e');
      rethrow;
    } catch (e) {
      print('Unknown error during Google Sign-In: $e');
      rethrow;
    }
  }

  // Sign out the current user
  Future<void> signOut() async {
    try {
      await Future.wait([
        _googleSignIn.signOut(),
        _auth.signOut(),
      ]);
      print('Successfully signed out');
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  // Check if user is currently signed in
  bool get isSignedIn => _auth.currentUser != null;

  // Get current user
  User? get currentUser => _auth.currentUser;
}