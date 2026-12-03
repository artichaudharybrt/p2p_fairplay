import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import '../config/app_config.dart';
import '../models/auth_response.dart';

class AuthService {
  static String get _baseUrl => AppConfig.authBaseUrl;
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'user_data';
  static const String _apiKeySetupKey = 'api_key_setup_done';
  static const String _deviceIdKey = 'device_id';
  static const String _devicePasswordKey = 'device_password';


  // Login method
  Future<AuthResponse> login(LoginRequest request) async {
    print('[AUTH_SERVICE] 🔐 Starting login process...');
    print('[AUTH_SERVICE] 📧 Email: ${request.email}');
    print('[AUTH_SERVICE] 🌐 API URL: $_baseUrl/login');
    
    try {
      final headers = {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };
      
      print('[AUTH_SERVICE] 📤 Request Headers: $headers');
      print('[AUTH_SERVICE] 📤 Request Body: ${jsonEncode(request.toJson())}');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      print('[AUTH_SERVICE] 📥 Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 Response Headers: ${response.headers}');
      print('[AUTH_SERVICE] 📥 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('[AUTH_SERVICE] ✅ Login successful!');
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] 🔍 Parsing response structure...');
        
        // Check if response has 'data' wrapper
        final authData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 📊 Auth data extracted: ${authData.keys.toList()}');
        
        final authResponse = AuthResponse.fromJson(authData);
        print('[AUTH_SERVICE] 👤 User: ${authResponse.user.firstName} ${authResponse.user.lastName}');
        print('[AUTH_SERVICE] 🎫 Token received: ${authResponse.accessToken.substring(0, 20)}...');
        
        await _saveTokens(authResponse);
        print('[AUTH_SERVICE] 💾 Tokens saved successfully');
        return authResponse;
      } else {
        print('[AUTH_SERVICE] ❌ Login failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ Error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Login failed');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 Login error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Signup method
  Future<AuthResponse> signup(SignupRequest request) async {
    print('[AUTH_SERVICE] 📝 Starting signup process...');
    print('[AUTH_SERVICE] 📧 Email: ${request.email}');
    print('[AUTH_SERVICE] 👤 Name: ${request.firstName} ${request.lastName}');
    print('[AUTH_SERVICE] 📱 Phone: ${request.phoneNumber}');
    print('[AUTH_SERVICE] 🌐 API URL: $_baseUrl/register');
    
    try {
      final headers = {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      };
      
      print('[AUTH_SERVICE] 📤 Request Headers: $headers');
      print('[AUTH_SERVICE] 📤 Request Body: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: headers,
        body: jsonEncode(request.toJson()),
      );

      print('[AUTH_SERVICE] 📥 Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 Response Headers: ${response.headers}');
      print('[AUTH_SERVICE] 📥 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('[AUTH_SERVICE] ✅ Signup successful!');
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] 🔍 Parsing response structure...');
        
        // Check if response has 'data' wrapper
        final authData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 📊 Auth data extracted: ${authData.keys.toList()}');
        
        final authResponse = AuthResponse.fromJson(authData);
        print('[AUTH_SERVICE] 👤 New user created: ${authResponse.user.firstName} ${authResponse.user.lastName}');
        print('[AUTH_SERVICE] 🆔 User ID: ${authResponse.user.id}');
        print('[AUTH_SERVICE] 🎫 Token received: ${authResponse.accessToken.substring(0, 20)}...');
        
        await _saveTokens(authResponse);
        print('[AUTH_SERVICE] 💾 Tokens saved successfully');
        return authResponse;
      } else {
        print('[AUTH_SERVICE] ❌ Signup failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ Error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Signup failed');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 Signup error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Save tokens to local storage
  Future<void> _saveTokens(AuthResponse authResponse) async {
    print('[AUTH_SERVICE] 💾 Saving tokens to local storage...');
    final prefs = await SharedPreferences.getInstance();
    
    // Verify tokens before saving
    if (authResponse.accessToken.isEmpty) {
      print('[AUTH_SERVICE] ⚠️ WARNING: Access token is empty!');
    }
    
    await prefs.setString(_tokenKey, authResponse.accessToken);
    print('[AUTH_SERVICE] 💾 Access token saved: ${authResponse.accessToken.isNotEmpty ? authResponse.accessToken.substring(0, 20) + '...' : 'EMPTY'}');
    
    await prefs.setString(_refreshTokenKey, authResponse.refreshToken);
    print('[AUTH_SERVICE] 💾 Refresh token saved: ${authResponse.refreshToken.isNotEmpty ? authResponse.refreshToken.substring(0, 20) + '...' : 'EMPTY'}');
    
    await prefs.setString(_userKey, jsonEncode(authResponse.user.toJson()));
    print('[AUTH_SERVICE] 💾 User data saved');
    
    // Verify saved tokens by reading them back
    final savedToken = prefs.getString(_tokenKey);
    print('[AUTH_SERVICE] ✅ Verification - Saved token: ${savedToken != null && savedToken.isNotEmpty ? savedToken.substring(0, 20) + '...' : 'FAILED TO SAVE'}');
    
    print('[AUTH_SERVICE] ✅ All tokens and user data saved successfully');
  }

  // Get stored access token
  Future<String?> getAccessToken() async {
    print('[AUTH_SERVICE] 🔑 Retrieving access token from storage...');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null && token.isNotEmpty) {
      print('[AUTH_SERVICE] ✅ Token found: ${token.substring(0, token.length > 20 ? 20 : token.length)}...');
    } else {
      print('[AUTH_SERVICE] ⚠️ No token found in storage!');
    }
    return token;
  }

  // Get stored refresh token
  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  // Get stored user data
  Future<Map<String, dynamic>?> getUserData() async {
    print('[AUTH_SERVICE] 👤 Retrieving user data from storage...');
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      final parsedData = jsonDecode(userData);
      print('[AUTH_SERVICE] ✅ User data found: ${parsedData['firstName']} ${parsedData['lastName']}');
      return parsedData;
    }
    print('[AUTH_SERVICE] ⚠️ No user data found in storage');
    return null;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    print('[AUTH_SERVICE] 🔍 Checking if user is logged in...');
    final token = await getAccessToken();
    final isLoggedIn = token != null && token.isNotEmpty;
    print('[AUTH_SERVICE] 🔐 Login status: $isLoggedIn');
    if (token != null && token.isNotEmpty) {
      print('[AUTH_SERVICE] 🎫 Token exists: ${token.substring(0, 20)}...');
    }
    return isLoggedIn;
  }

  Future<bool> hasApiKeySetup() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_apiKeySetupKey) ?? false;
  }

  Future<void> setApiKeySetupDone(bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_apiKeySetupKey, done);
    print('[AUTH_SERVICE] 🔑 API key setup done: $done');
  }

  Future<void> clearApiKeySetup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiKeySetupKey);
    print('[AUTH_SERVICE] 🗑️ API key setup flag cleared');
  }

  String _generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  Future<String> _getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString(_deviceIdKey);
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = _generateRandomString(16);
      await prefs.setString(_deviceIdKey, deviceId);
      print('[AUTH_SERVICE] 📱 New device id created: $deviceId');
    }
    return deviceId;
  }

  Future<String> _getOrCreateDevicePassword() async {
    final prefs = await SharedPreferences.getInstance();
    var password = prefs.getString(_devicePasswordKey);
    if (password == null || password.isEmpty) {
      password = '${_generateRandomString(12)}A1!';
      await prefs.setString(_devicePasswordKey, password);
    }
    return password;
  }

  /// Silent device signup when no session exists (for first-run API key create).
  Future<void> ensureDeviceSession() async {
    print('[AUTH_SERVICE] 🔐 Ensuring device session...');
    if (await isLoggedIn()) {
      final valid = await validateToken();
      if (valid) {
        print('[AUTH_SERVICE] ✅ Existing session is valid');
        return;
      }
      print('[AUTH_SERVICE] ⚠️ Token invalid, creating new device session...');
      await logout();
    }

    final deviceId = await _getOrCreateDeviceId();
    final password = await _getOrCreateDevicePassword();
    final shortId = deviceId.length > 6 ? deviceId.substring(0, 6) : deviceId;
    final email = 'device_$deviceId@sms.app';
    // Stable 10-digit phone derived from device id (digits only)
    final hash = sha256.convert(utf8.encode(deviceId)).toString();
    final phoneDigits = hash.replaceAll(RegExp(r'[^0-9]'), '');
    final phoneNumber = phoneDigits.length >= 10
        ? phoneDigits.substring(0, 10)
        : phoneDigits.padRight(10, '0');

    try {
      print('[AUTH_SERVICE] 📝 Silent signup for device: $email');
      await signup(SignupRequest(
        email: email,
        password: password,
        firstName: 'User',
        lastName: shortId,
        phoneNumber: phoneNumber,
      ));
      print('[AUTH_SERVICE] ✅ Silent device signup successful');
    } catch (e) {
      print('[AUTH_SERVICE] ⚠️ Silent signup failed, trying login: $e');
      await login(LoginRequest(email: email, password: password));
      print('[AUTH_SERVICE] ✅ Device login successful');
    }
  }

  // Logout method
  Future<void> logout() async {
    print('[AUTH_SERVICE] 🚪 Starting logout process...');
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.remove(_tokenKey);
    print('[AUTH_SERVICE] 🗑️ Access token removed');
    
    await prefs.remove(_refreshTokenKey);
    print('[AUTH_SERVICE] 🗑️ Refresh token removed');
    
    await prefs.remove(_userKey);
    print('[AUTH_SERVICE] 🗑️ User data removed');
    
    print('[AUTH_SERVICE] ✅ Logout completed successfully');
  }

  // Get authorization headers
  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true',
    };
  }

  // Validate token by making a test API call
  Future<bool> validateToken() async {
    print('[AUTH_SERVICE] 🔍 Validating stored token...');
    try {
      final token = await getAccessToken();
      if (token == null || token.isEmpty) {
        print('[AUTH_SERVICE] ❌ No token found');
        return false;
      }

      // You can add a token validation endpoint call here if your API has one
      // For now, we'll just check if token exists and is not empty
      print('[AUTH_SERVICE] ✅ Token validation passed');
      return true;
    } catch (e) {
      print('[AUTH_SERVICE] ❌ Token validation failed: $e');
      return false;
    }
  }

  // Enhanced logout with token cleanup
  Future<void> logoutEverywhere() async {
    print('[AUTH_SERVICE] 🚪 Starting complete logout...');
    try {
      // If you have a logout endpoint that invalidates tokens on server
      // final headers = await getAuthHeaders();
      // await http.post(Uri.parse('$_baseUrl/logout'), headers: headers);
      
      await logout();
      print('[AUTH_SERVICE] ✅ Complete logout successful');
    } catch (e) {
      print('[AUTH_SERVICE] ❌ Logout error: $e');
      // Still clear local tokens even if server call fails
      await logout();
    }
  }

  // Fetch user profile from API
  Future<Map<String, dynamic>> fetchUserProfile() async {
    print('[AUTH_SERVICE] 👤 Fetching user profile from API...');
    try {
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 Profile API Headers: $headers');
      
      final response = await http.get(
        Uri.parse('$_baseUrl/profile'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 Profile API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 Profile API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ Profile fetch successful!');
        
        // Check if response has 'data' wrapper
        final profileData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 👤 Profile data keys: ${profileData.keys.toList()}');
        
        // Update stored user data with fresh profile data
        await _updateStoredUserData(profileData);
        
        return profileData;
      } else {
        print('[AUTH_SERVICE] ❌ Profile fetch failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ Profile error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Failed to fetch profile');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 Profile fetch error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Update stored user data with fresh profile data
  Future<void> _updateStoredUserData(Map<String, dynamic> profileData) async {
    print('[AUTH_SERVICE] 💾 Updating stored user data...');
    final prefs = await SharedPreferences.getInstance();
    
    // Convert profile data to User model format if needed
    final userData = {
      'id': profileData['_id'] ?? profileData['id'],
      'email': profileData['email'],
      'firstName': profileData['firstName'],
      'lastName': profileData['lastName'],
      'phoneNumber': profileData['phoneNumber'],
      'role': profileData['role'],
      'isActive': profileData['isActive'],
      'isEmailVerified': profileData['isEmailVerified'],
      'isPhoneVerified': profileData['isPhoneVerified'],
      'balance': profileData['balance'],
      'lastLoginAt': profileData['lastLoginAt'],
      'createdAt': profileData['createdAt'],
      'updatedAt': profileData['updatedAt'],
      'clientSecret': profileData['clientSecret'], // New field from API
    };
    
    await prefs.setString(_userKey, jsonEncode(userData));
    print('[AUTH_SERVICE] ✅ User data updated in storage');
  }

  // Get My UPI IDs
  Future<Map<String, dynamic>> getMyUpiIds() async {
    print('[AUTH_SERVICE] 💳 Fetching my UPI IDs...');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 My UPI API Headers: $headers');
      
      final response = await http.get(
        Uri.parse('${AppConfig.adminUpiBaseUrl}/my-upi'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 My UPI API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 My UPI API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ My UPI IDs fetched successfully!');
        
        // Check if response has 'data' wrapper
        final upiData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 💳 UPI data: $upiData');
        
        return upiData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        print('[AUTH_SERVICE] ❌ Auth error response: ${response.body}');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ My UPI fetch failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ My UPI error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Failed to fetch UPI IDs');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 My UPI fetch error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Update UPI payment method
  Future<Map<String, dynamic>> updateUpiPaymentMethod({
    required String id,
    String? upiId,
    String? upiName,
    String? displayName,
    String? bankName,
    String? status,
    bool? isPrimary,
    double? dailyLimit,
    String? qrCodeUrl,
    String? notes,
  }) async {
    print('[AUTH_SERVICE] 💳 Updating UPI payment method...');
    print('[AUTH_SERVICE] 🆔 UPI ID: $id');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 UPI Update API Headers: $headers');
      
      final requestBody = <String, dynamic>{};
      if (upiId != null) requestBody['upiId'] = upiId;
      if (upiName != null) requestBody['upiName'] = upiName;
      if (displayName != null) requestBody['displayName'] = displayName;
      if (bankName != null) requestBody['bankName'] = bankName;
      if (status != null) requestBody['status'] = status;
      if (isPrimary != null) requestBody['isPrimary'] = isPrimary;
      if (dailyLimit != null) requestBody['dailyLimit'] = dailyLimit;
      if (qrCodeUrl != null) requestBody['qrCodeUrl'] = qrCodeUrl;
      if (notes != null) requestBody['notes'] = notes;
      
      print('[AUTH_SERVICE] 📤 UPI Update Request Body: $requestBody');
      print('[AUTH_SERVICE] 🌐 UPI Update API URL: ${AppConfig.adminUpiBaseUrl}/$id');
      
      final response = await http.patch(
        Uri.parse('${AppConfig.adminUpiBaseUrl}/$id'),
        headers: headers,
        body: jsonEncode(requestBody),
      );

      print('[AUTH_SERVICE] 📥 UPI Update API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 UPI Update API Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ UPI payment method updated successfully!');
        
        final upiData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 💳 Updated UPI data: $upiData');
        
        return upiData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ UPI update failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ UPI update error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Failed to update UPI payment method');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 UPI update error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Delete UPI payment method — DELETE /api/v1/admin-upi/{id}
  Future<void> deleteUpiPaymentMethod(String id) async {
    print('[AUTH_SERVICE] 🗑️ Deleting UPI payment method: $id');

    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }

      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 🌐 DELETE UPI API URL: ${AppConfig.adminUpiBaseUrl}/$id');

      final response = await http.delete(
        Uri.parse('${AppConfig.adminUpiBaseUrl}/$id'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 DELETE UPI Response Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('[AUTH_SERVICE] ✅ UPI payment method deleted successfully');
        return;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        final errorBody = response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};
        throw Exception(errorBody['message'] ?? 'Failed to delete UPI payment method');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 Delete UPI error: $e');
      rethrow;
    }
  }

  // Get Merchant API Keys
  Future<Map<String, dynamic>> getApiKeys() async {
    print('[AUTH_SERVICE] 🔑 Fetching merchant API keys...');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 API Keys GET Headers: $headers');
      
      final response = await http.get(
        Uri.parse('${AppConfig.merchantBaseUrl}/api-keys'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 API Keys GET Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 API Keys GET Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ API keys fetched successfully!');
        
        return responseData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ API keys fetch failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to fetch API keys');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 API keys fetch error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Create Merchant API Key
  Future<Map<String, dynamic>> createApiKey({
    required String name,
    String? webhookUrl,
    List<String>? allowedDomains,
    int? rateLimit,
  }) async {
    print('[AUTH_SERVICE] 🔑 Creating merchant API key...');
    print('[AUTH_SERVICE] 📛 Name: $name');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 API Key POST Headers: $headers');
      
      final requestBody = <String, dynamic>{
        'name': name,
      };
      if (webhookUrl != null && webhookUrl.isNotEmpty) {
        requestBody['webhookUrl'] = webhookUrl;
      }
      if (allowedDomains != null && allowedDomains.isNotEmpty) {
        requestBody['allowedDomains'] = allowedDomains;
      }
      if (rateLimit != null) {
        requestBody['rateLimit'] = rateLimit;
      }
      
      print('[AUTH_SERVICE] 📤 API Key POST Body: $requestBody');
      
      final response = await http.post(
        Uri.parse('${AppConfig.merchantBaseUrl}/api-keys'),
        headers: headers,
        body: jsonEncode(requestBody),
      );

      print('[AUTH_SERVICE] 📥 API Key POST Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 API Key POST Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ API key created successfully!');
        
        return responseData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ API key creation failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to create API key');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 API key creation error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get My Deposit Orders (for My Orders screen)
  Future<Map<String, dynamic>> getMyDepositOrders() async {
    print('[AUTH_SERVICE] 📦 Fetching my deposit orders...');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 My Deposit Orders API Headers: $headers');
      
      final response = await http.get(
        Uri.parse('${AppConfig.depositRequestsBaseUrl}/my-orders'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 My Deposit Orders API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 My Deposit Orders API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ My deposit orders fetched successfully!');
        
        final ordersData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 📦 Deposit orders data: $ordersData');
        
        return ordersData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ My deposit orders fetch failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to fetch deposit orders');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 My deposit orders fetch error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Get My Payment Orders
  Future<Map<String, dynamic>> getMyOrders() async {
    print('[AUTH_SERVICE] 📦 Fetching my payment orders...');
    
    try {
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 My Orders API Headers: $headers');
      
      final response = await http.get(
        Uri.parse('${AppConfig.paymentOrdersBaseUrl}/my-orders'),
        headers: headers,
      );

      print('[AUTH_SERVICE] 📥 My Orders API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 My Orders API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ My orders fetched successfully!');
        
        // Check if response has 'data' wrapper
        final ordersData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 📦 Orders data: $ordersData');
        
        return ordersData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        print('[AUTH_SERVICE] ❌ Auth error response: ${response.body}');
        await logout();
        throw Exception('Session expired. Please login again.');
      } else {
        print('[AUTH_SERVICE] ❌ My orders fetch failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ My orders error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Failed to fetch payment orders');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 My orders fetch error: $e');
      throw Exception('Network error: $e');
    }
  }

  // Add UPI payment method
  Future<Map<String, dynamic>> addUpiPaymentMethod({
    required String upiId,
    required String upiName,
    String? displayName,
    String? bankName,
    String? status,
    bool? isPrimary,
    double? dailyLimit,
    String? qrCodeUrl,
    String? notes,
  }) async {
    print('[AUTH_SERVICE] 💳 Adding UPI payment method...');
    print('[AUTH_SERVICE] 📧 UPI ID: $upiId');
    print('[AUTH_SERVICE] 🏷️ UPI Name: $upiName');
    
    try {
      // First check if user is logged in and token is valid
      final isLoggedIn = await this.isLoggedIn();
      if (!isLoggedIn) {
        throw Exception('User not logged in. Please login again.');
      }
      
      final headers = await getAuthHeaders();
      print('[AUTH_SERVICE] 📤 UPI API Headers: $headers');
      
      // Verify we have a valid token
      final token = await getAccessToken();
      if (token == null || token.isEmpty) {
        throw Exception('No valid authentication token found. Please login again.');
      }
      
      final requestBody = {
        'upiId': upiId,
        'upiName': upiName,
        if (displayName != null) 'displayName': displayName,
        if (bankName != null) 'bankName': bankName,
        if (status != null) 'status': status,
        if (isPrimary != null) 'isPrimary': isPrimary,
        if (dailyLimit != null) 'dailyLimit': dailyLimit,
        if (qrCodeUrl != null) 'qrCodeUrl': qrCodeUrl,
        if (notes != null) 'notes': notes,
      };
      
      print('[AUTH_SERVICE] 📤 UPI Request Body: $requestBody');
      print('[AUTH_SERVICE] 🌐 UPI API URL: ${AppConfig.adminUpiBaseUrl}');
      
      final response = await http.post(
        Uri.parse(AppConfig.adminUpiBaseUrl),
        headers: headers,
        body: jsonEncode(requestBody),
      );

      print('[AUTH_SERVICE] 📥 UPI API Response Status: ${response.statusCode}');
      print('[AUTH_SERVICE] 📥 UPI API Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        print('[AUTH_SERVICE] ✅ UPI payment method added successfully!');
        
        // Check if response has 'data' wrapper
        final upiData = responseData['data'] ?? responseData;
        print('[AUTH_SERVICE] 💳 UPI data keys: ${upiData.keys.toList()}');
        
        return upiData;
      } else if (response.statusCode == 401) {
        print('[AUTH_SERVICE] 🔐 Authentication failed - token may be expired');
        final errorBody = jsonDecode(response.body);
        
        // Check if it's a token expiry issue
        if (errorBody['message']?.toString().toLowerCase().contains('user not found') == true ||
            errorBody['message']?.toString().toLowerCase().contains('inactive') == true) {
          // Clear invalid tokens and suggest re-login
          await logout();
          throw Exception('Session expired. Please login again.');
        }
        
        throw Exception(errorBody['message'] ?? 'Authentication failed');
      } else {
        print('[AUTH_SERVICE] ❌ UPI addition failed with status: ${response.statusCode}');
        final errorBody = jsonDecode(response.body);
        print('[AUTH_SERVICE] ❌ UPI error response: $errorBody');
        throw Exception(errorBody['message'] ?? 'Failed to add UPI payment method');
      }
    } catch (e) {
      print('[AUTH_SERVICE] 💥 UPI addition error: $e');
      throw Exception('Network error: $e');
    }
  }
}