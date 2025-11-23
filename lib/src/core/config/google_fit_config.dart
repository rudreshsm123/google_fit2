import 'dart:io';

class GoogleFitConfig {
  // OAuth 2.0 Client Configuration
  // Use the Web Client ID from Firebase Console
  static const String clientId = '342971306856-h325...'; // Replace with the full client ID
  static const String projectId = 'health-fit-tracker-b2a75';
  
  // OAuth 2.0 Endpoints
  static const String authUri = 'https://accounts.google.com/o/oauth2/auth';
  static const String tokenUri = 'https://oauth2.googleapis.com/token';
  static const String authProviderCertUrl = 'https://www.googleapis.com/oauth2/v1/certs';
  
  // OAuth 2.0 Scopes
  static const List<String> scopes = [
    'https://www.googleapis.com/auth/fitness.activity.read',
    'https://www.googleapis.com/auth/fitness.heart_rate.read',
    'https://www.googleapis.com/auth/fitness.location.read',
    'https://www.googleapis.com/auth/fitness.body.read',
    'email',
    'profile',
  ];

  // Platform-specific configuration
  static const Map<String, dynamic> androidConfig = {
    'packageName': 'com.healthapp.health_fit_tracker',
    'certificateHash': 'a6:54:5b:02:1b:44:7e:01:5c:73:de:0a:dd:0e:67:e2:b3:97:3b:f1', // SHA-1 fingerprint
    'redirectUri': 'com.googleusercontent.apps.661274783330-akabju6h81s2jocura3m14hs1m4ev5nr:/oauth2redirect',
    'serverClientId': '342971306856-h325...', // Replace with the full Web Client ID
  };

  static const Map<String, dynamic> iosConfig = {
    'bundleId': 'com.healthapp.healthFitTracker',
    'clientId': '661274783330-akabju6h81s2jocura3m14hs1m4ev5nr.apps.googleusercontent.com',
    'redirectUri': 'com.googleusercontent.apps.661274783330-akabju6h81s2jocura3m14hs1m4ev5nr:/oauth2redirect',
  };
  
  // Complete credentials map for easy access
  static const Map<String, dynamic> credentials = {
    'clientId': clientId,
    'projectId': projectId,
    'authUri': authUri,
    'tokenUri': tokenUri,
    'authProviderX509CertUrl': authProviderCertUrl,
    'scopes': scopes,
    'android': androidConfig,
    'ios': iosConfig,
  };
  
  // Google Sign-In configuration
  static const Map<String, dynamic> googleSignInConfig = {
    'scopes': scopes,
    'signInOptions': {
      'webClientId': '661274783330-akabju6h81s2jocura3m14hs1m4ev5nr.apps.googleusercontent.com',
      'androidClientId': '661274783330-akabju6h81s2jocura3m14hs1m4ev5nr.apps.googleusercontent.com',
      'iosClientId': '661274783330-akabju6h81s2jocura3m14hs1m4ev5nr.apps.googleusercontent.com',
    },
  };

  // Helper methods
  static Map<String, dynamic> getPlatformConfig() {
    if (Platform.isAndroid) return androidConfig;
    if (Platform.isIOS) return iosConfig;
    return {};
  }

  static String getRedirectUri() {
    if (Platform.isAndroid) return androidConfig['redirectUri'] as String;
    if (Platform.isIOS) return iosConfig['redirectUri'] as String;
    return '';
  }
}
