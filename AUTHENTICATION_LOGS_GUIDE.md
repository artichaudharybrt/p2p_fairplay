# 🔐 Authentication Logs Guide

## 📋 Log Categories

### 🔧 **AUTH_SERVICE Logs**
- `🔐 Starting login/signup process...` - Process initiation
- `📧 Email: user@example.com` - User email being processed
- `🌐 API URL: https://...` - API endpoint being called
- `📤 Request Headers/Body` - Complete request details
- `📥 Response Status/Headers/Body` - Complete response details
- `🔒 Password hashed: abc... -> def123...` - Password hashing confirmation
- `✅ Login/Signup successful!` - Success confirmation
- `👤 User: John Doe` - User details
- `🎫 Token received: eyJhbGciOiJIUzI1...` - Token confirmation
- `💾 Tokens saved successfully` - Storage confirmation
- `🚪 Starting logout process...` - Logout initiation
- `🗑️ Access/Refresh token removed` - Token cleanup
- `❌ Login/Signup failed` - Error details
- `💥 Network error` - Connection issues

### 🖥️ **LOGIN_SCREEN Logs**
- `🔐 Login button pressed` - User action
- `✅ Form validation passed` - Validation success
- `❌ Form validation failed` - Validation errors
- `📧 Email: user@example.com` - Input data
- `🔒 Password length: 12` - Password validation
- `⏳ Loading state set to true/false` - UI state changes
- `📤 Calling auth service login...` - Service call
- `🧭 Navigating to main app...` - Navigation
- `🎉 Showing success message` - UI feedback
- `🚨 Showing error message` - Error handling

### 📝 **SIGNUP_SCREEN Logs**
- `📝 Signup button pressed` - User action
- `✅ Form validation passed` - Validation success
- `👤 Name: John Doe` - User input
- `📱 Phone: +919999999999` - Phone validation
- `🎭 Role: admin` - Role selection
- `📤 Calling auth service signup...` - Service call
- `🆔 New user ID: 12345` - User creation confirmation
- `🧭 Navigating to main app...` - Navigation
- `🎉 Showing success message` - Success feedback

### 🏠 **SMS_HOME Logs**
- `👤 Loading user data...` - Data retrieval
- `✅ User data loaded: John Doe` - Success confirmation
- `🚪 Logout initiated...` - Logout process
- `🧭 Navigating to login screen...` - Navigation

### 🔄 **AUTH_WRAPPER Logs**
- `🔍 Checking authentication status...` - Initial check
- `🔐 Is logged in: true/false` - Auth status
- `👤 Found user data: John Doe` - User data confirmation
- `✅ Auth status check completed` - Process completion

## 🔍 **How to Monitor Logs**

### **Flutter Console**
```bash
flutter run
# Watch console output for real-time logs
```

### **Android Studio/VS Code**
- Open Debug Console
- Filter by log tags: `[AUTH_SERVICE]`, `[LOGIN_SCREEN]`, etc.

### **Command Line Debugging**
```bash
flutter logs
# Or for specific device
flutter logs -d <device_id>
```

## 🐛 **Common Log Patterns for Debugging**

### **Successful Login Flow**
```
[AUTH_WRAPPER] 🔍 Checking authentication status...
[AUTH_SERVICE] 🔍 Checking if user is logged in...
[AUTH_SERVICE] 🔐 Login status: false
[LOGIN_SCREEN] 🔐 Login button pressed
[LOGIN_SCREEN] ✅ Form validation passed
[AUTH_SERVICE] 🔐 Starting login process...
[AUTH_SERVICE] 📤 Request Headers: {...}
[AUTH_SERVICE] 📥 Response Status: 200
[AUTH_SERVICE] ✅ Login successful!
[AUTH_SERVICE] 💾 Tokens saved successfully
[LOGIN_SCREEN] 🧭 Navigating to main app...
```

### **Failed Login Flow**
```
[LOGIN_SCREEN] 🔐 Login button pressed
[AUTH_SERVICE] 🔐 Starting login process...
[AUTH_SERVICE] 📥 Response Status: 401
[AUTH_SERVICE] ❌ Login failed with status: 401
[LOGIN_SCREEN] ❌ Login failed: Invalid credentials
[LOGIN_SCREEN] 🚨 Showing error message
```

### **Successful Signup Flow**
```
[SIGNUP_SCREEN] 📝 Signup button pressed
[SIGNUP_SCREEN] ✅ Form validation passed
[AUTH_SERVICE] 📝 Starting signup process...
[AUTH_SERVICE] 🔒 Password hashed: abc... -> def123...
[AUTH_SERVICE] 📥 Response Status: 201
[AUTH_SERVICE] ✅ Signup successful!
[SIGNUP_SCREEN] 🆔 New user ID: 12345
[AUTH_SERVICE] 💾 Tokens saved successfully
```

## 🚨 **Error Debugging**

### **Network Issues**
Look for:
- `💥 Network error`
- Response status codes (400, 401, 500, etc.)
- Connection timeout messages

### **Validation Issues**
Look for:
- `❌ Form validation failed`
- Specific field validation errors

### **Token Issues**
Look for:
- `⚠️ No user data found in storage`
- `🔐 Login status: false` when expected true
- Token save/retrieve operations

## 📊 **Log Analysis Tips**

1. **Follow the Flow**: Trace logs chronologically to understand the complete user journey
2. **Check Status Codes**: HTTP status codes reveal API communication issues
3. **Validate Data**: Ensure user input data matches expected formats
4. **Monitor Storage**: Check token save/retrieve operations
5. **UI State**: Track loading states and navigation flows

## 🔧 **Debugging Commands**

```bash
# Run with verbose logging
flutter run --verbose

# Clear app data (logout all users)
flutter clean
flutter pub get

# Check device logs
adb logcat | grep flutter
```

This comprehensive logging system will help you track every step of the authentication process and quickly identify any issues!