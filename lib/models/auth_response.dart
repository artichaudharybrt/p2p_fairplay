import 'user.dart';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User user;
  final String expiresIn;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.expiresIn,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    print('[AUTH_RESPONSE] 🔍 Parsing auth response JSON...');
    print('[AUTH_RESPONSE] 📊 Available keys: ${json.keys.toList()}');
    
    // Handle different token key names (accessToken, access_token, token)
    final accessToken = json['accessToken'] ?? json['access_token'] ?? json['token'] ?? '';
    final refreshToken = json['refreshToken'] ?? json['refresh_token'] ?? '';
    final expiresIn = json['expiresIn'] ?? json['expires_in'] ?? json['expiresAt'] ?? '24h';
    
    print('[AUTH_RESPONSE] 🎫 Access Token: ${accessToken.isNotEmpty ? accessToken.substring(0, accessToken.length > 20 ? 20 : accessToken.length) + '...' : 'EMPTY!'}');
    print('[AUTH_RESPONSE] 🔄 Refresh Token: ${refreshToken.isNotEmpty ? refreshToken.substring(0, refreshToken.length > 20 ? 20 : refreshToken.length) + '...' : 'EMPTY!'}');
    
    // Handle user object which might be nested or flat
    Map<String, dynamic> userData;
    if (json['user'] != null) {
      userData = json['user'] as Map<String, dynamic>;
    } else {
      // If no user object, the user data might be at root level
      userData = json;
    }
    print('[AUTH_RESPONSE] 👤 User data keys: ${userData.keys.toList()}');
    
    return AuthResponse(
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: User.fromJson(userData),
      expiresIn: expiresIn.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'user': user.toJson(),
      'expiresIn': expiresIn,
    };
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class SignupRequest {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  SignupRequest({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
    };
  }
}