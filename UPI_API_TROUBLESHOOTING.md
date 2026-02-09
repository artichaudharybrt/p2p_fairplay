# 🔧 UPI API Troubleshooting Guide

## 🚨 **401 Error: "User not found or inactive"**

### **Error Analysis**
```
Status: 401 Unauthorized
Message: "User not found or inactive"
Path: "/api/v1/admin-upi"
UserId: "Anonymous"
```

### **Possible Causes & Solutions**

#### **1. Token Expiry**
**Problem**: The JWT token has expired
**Solution**: 
- App now automatically detects token expiry
- Shows "Session Expired" dialog
- Redirects user to login screen
- Clears invalid tokens automatically

#### **2. Invalid Token Format**
**Problem**: Token is malformed or corrupted
**Debugging**:
```
Check logs for:
[AUTH_SERVICE] 📤 UPI API Headers: {Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...}
```
**Solution**: Re-login to get fresh token

#### **3. User Account Status**
**Problem**: User account is inactive on server
**Check**: 
- User's `isActive` status in profile
- Account verification status
**Solution**: Contact admin to activate account

#### **4. Role Permissions**
**Problem**: User doesn't have admin role for `/admin-upi` endpoint
**Check**: User role in profile (should be "admin")
**Solution**: 
- Use regular UPI endpoint if available
- Request admin role from administrator

#### **5. API Endpoint Issues**
**Problem**: Incorrect API URL or server issues
**Current URL**: `https://coagulatory-george-physiologically.ngrok-free.dev/api/v1/admin-upi`
**Check**: 
- Server is running
- Ngrok tunnel is active
- Endpoint exists and accepts POST requests

## 🔍 **Enhanced Error Handling**

### **Authentication Validation**
```dart
// Now checks before API call
final isLoggedIn = await this.isLoggedIn();
if (!isLoggedIn) {
    throw Exception('User not logged in. Please login again.');
}
```

### **Token Validation**
```dart
// Verifies token exists
final token = await getAccessToken();
if (token == null || token.isEmpty) {
    throw Exception('No valid authentication token found. Please login again.');
}
```

### **401 Error Handling**
```dart
if (response.statusCode == 401) {
    // Clear invalid tokens
    await logout();
    throw Exception('Session expired. Please login again.');
}
```

## 🎯 **User Experience Improvements**

### **Session Expiry Dialog**
- **Detection**: Automatic detection of expired sessions
- **User Feedback**: Clear dialog explaining the issue
- **Action**: Direct navigation to login screen
- **Token Cleanup**: Automatic removal of invalid tokens

### **Error Messages**
- **Authentication Errors**: Orange color with re-login option
- **Network Errors**: Red color with retry option
- **User-Friendly**: Clear, actionable error messages

### **Retry Mechanism**
- **Automatic Retry**: For network issues
- **Manual Retry**: Retry button in error messages
- **Smart Handling**: Different handling for different error types

## 🔐 **Security Enhancements**

### **Token Management**
- **Validation**: Pre-flight token validation
- **Cleanup**: Automatic cleanup of expired tokens
- **Security**: No exposure of sensitive token details

### **Error Logging**
```
[AUTH_SERVICE] 🔐 Authentication failed - token may be expired
[AUTH_SERVICE] 📤 UPI API URL: https://...
[AUTH_SERVICE] 📥 UPI API Response Status: 401
```

## 🛠️ **Debugging Steps**

### **1. Check User Login Status**
```
Look for logs:
[AUTH_SERVICE] 🔍 Checking if user is logged in...
[AUTH_SERVICE] 🔐 Login status: true/false
```

### **2. Verify Token**
```
Check if token exists:
[AUTH_SERVICE] 🎫 Token exists: eyJhbGciOiJIUzI1...
```

### **3. Check API Response**
```
Full error response:
{
  "success": false,
  "message": "User not found or inactive",
  "data": null,
  "error": {
    "statusCode": 401,
    "userId": "Anonymous"
  }
}
```

### **4. Verify User Profile**
```
Check profile API first:
GET /api/v1/auth/profile
Should return user data with role and isActive status
```

## 🚀 **Next Steps**

### **If Error Persists**
1. **Re-login**: Try logging out and logging in again
2. **Check Profile**: Verify user profile loads correctly
3. **Role Check**: Ensure user has admin role
4. **Server Status**: Verify API server is running
5. **Network**: Check internet connection

### **Alternative Solutions**
1. **Regular UPI Endpoint**: Use non-admin UPI endpoint if available
2. **Role Request**: Request admin privileges from administrator
3. **Account Activation**: Contact support for account activation

The enhanced error handling now provides better user experience with automatic session management and clear error messages! 🎉