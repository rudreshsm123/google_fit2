import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:health_fit_tracker/src/core/config/google_fit_config.dart';

void main() {
  late GoogleSignIn googleSignIn;

  setUp(() {
    googleSignIn = GoogleSignIn.standard(
      scopes: GoogleFitConfig.scopes,
    )..clientId = GoogleFitConfig.androidConfig['serverClientId'];
  });

  test('Google Sign-In test', () async {
    try {
      // Try silent sign-in first
      final account = await googleSignIn.signInSilently();
      
      if (account != null) {
        print('Already signed in as: ${account.email}');
        return;
      }

      // If not signed in, try interactive sign-in
      print('Not signed in, attempting interactive sign-in...');
      final result = await googleSignIn.signIn();
      
      if (result != null) {
        print('Successfully signed in as: ${result.email}');
        print('ID Token: ${(await result.authentication).idToken}');
      } else {
        print('Sign in was cancelled by user');
      }
    } catch (e) {
      print('Error during sign-in: $e');
      rethrow;
    }
  });
}
