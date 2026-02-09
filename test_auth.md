# Authentication Testing Guide

## API Endpoints
- **Signup**: `https://coagulatory-george-physiologically.ngrok-free.dev/api/v1/auth/register`
- **Login**: `https://coagulatory-george-physiologically.ngrok-free.dev/api/v1/auth/login`

## Test Credentials
### For Login Testing:
```json
{
  "email": "john.doe@example.com",
  "password": "SecurePassword123!"
}
```

### For Signup Testing:
```json
{
  "email": "admin@payment.com",
  "password": "hashedPassword",
  "firstName": "Admin",
  "lastName": "User",
  "phoneNumber": "+919999999999",
  "role": "admin"
}
```

## Features Implemented

### 1. **Authentication Service** (`lib/services/auth_service.dart`)
- Login and signup API integration
- Token management with SharedPreferences
- Password hashing using SHA-256
- Automatic token storage and retrieval
- Logout functionality

### 2. **User Models** (`lib/models/`)
- `User` model with all API response fields
- `AuthResponse` model for login/signup responses
- `LoginRequest` and `SignupRequest` models

### 3. **Login Screen** (`lib/screens/login_screen.dart`)
- Email and password validation
- Loading states and error handling
- Navigation to signup screen
- Automatic navigation to main app on success

### 4. **Signup Screen** (`lib/screens/signup_screen.dart`)
- Complete form with all required fields
- Password confirmation validation
- Role selection (user/admin)
- Phone number validation
- Automatic navigation to main app on success

### 5. **Authentication Flow** (`lib/main.dart`)
- `AuthWrapper` checks login status on app start
- Automatic routing to login or main app
- User name display in app bar
- Logout functionality with menu

## How to Test

1. **Run the app**: `flutter run`
2. **Test Signup**: 
   - Fill out the signup form
   - Try different roles (user/admin)
   - Verify API call and navigation
3. **Test Login**:
   - Use existing credentials
   - Verify token storage and navigation
4. **Test Logout**:
   - Use the menu in the top-right corner
   - Verify token removal and navigation back to login

## Security Features
- Password hashing before sending to API
- Secure token storage using SharedPreferences
- Input validation on all forms
- Error handling for network issues
- Automatic token management

## API Integration
- Proper headers including `ngrok-skip-browser-warning`
- JSON request/response handling
- Error message extraction from API responses
- Network error handling