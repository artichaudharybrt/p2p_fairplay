# 👤 Profile API Integration Guide

## 🔗 **API Integration Details**

### **Endpoint**
```
GET https://coagulatory-george-physiologically.ngrok-free.dev/api/v1/auth/profile
```

### **Authentication**
- **Method**: Bearer Token
- **Header**: `Authorization: Bearer {access_token}`
- **Additional Headers**: 
  - `Content-Type: application/json`
  - `ngrok-skip-browser-warning: true`

### **Response Structure**
```json
{
  "success": true,
  "message": "Profile retrieved successfully",
  "data": {
    "_id": "6967385a5fadc5c766ffe833",
    "email": "admin@payment.com",
    "firstName": "Admin",
    "lastName": "User",
    "phoneNumber": "+919999999999",
    "role": "admin",
    "isActive": true,
    "isEmailVerified": false,
    "isPhoneVerified": false,
    "balance": 0,
    "createdAt": "2026-01-14T06:31:54.897Z",
    "updatedAt": "2026-01-19T12:34:06.387Z",
    "__v": 0,
    "lastLoginAt": "2026-01-19T12:34:06.383Z",
    "clientSecret": "cs_live_6F7Y_xC1gwTrMxyeTl8zTOXn-E_8h2hs"
  }
}
```

## 🔧 **Implementation Features**

### **AuthService Enhancement**
- **`fetchUserProfile()`**: Fetches fresh profile data from API
- **Token-based Authentication**: Uses stored access token
- **Data Synchronization**: Updates local storage with fresh data
- **Error Handling**: Comprehensive error logging and handling

### **ProfileScreen Updates**
- **Real-time Data**: Fetches fresh profile data on screen load
- **Fallback Mechanism**: Uses stored data if API fails
- **Pull-to-Refresh**: Swipe down to refresh profile data
- **Refresh Button**: Manual refresh button in app bar
- **Loading States**: Shows loading indicator during API calls
- **Error Handling**: User-friendly error messages with retry options

## 📱 **User Experience Features**

### **Data Loading Strategy**
1. **Primary**: Fetch fresh data from API
2. **Fallback**: Use stored data if API fails
3. **Error Handling**: Show error message with retry option
4. **Loading States**: Visual feedback during operations

### **Refresh Options**
- **Pull-to-Refresh**: Swipe down gesture
- **Refresh Button**: App bar refresh icon
- **Manual Refresh**: Dedicated refresh button
- **Auto-Retry**: Retry option in error messages

### **Visual Indicators**
- **Sync Status**: Green indicator showing "Profile synced with server"
- **Loading Spinner**: During API calls
- **Error Messages**: Orange/red snackbars for errors
- **Success Feedback**: Smooth data updates

## 🔐 **Security & Data Management**

### **Token Management**
- **Automatic Headers**: Auth headers added automatically
- **Token Validation**: Validates token before API calls
- **Secure Storage**: Updates local storage with fresh data
- **Error Recovery**: Handles token expiry gracefully

### **Data Synchronization**
- **Fresh Data Priority**: Always tries to fetch latest data
- **Local Backup**: Maintains local copy for offline access
- **Field Mapping**: Handles API field differences (`_id` vs `id`)
- **New Fields**: Supports new fields like `clientSecret`

## 📊 **Profile Data Display**

### **Profile Header**
- **User Avatar**: First letter of name in colored circle
- **Full Name**: First name + Last name
- **Email Address**: User's email
- **Role Badge**: User role (ADMIN/USER) with styling

### **Information Sections**

#### **Personal Information**
- Full Name
- Email Address
- Phone Number
- Role

#### **Account Status**
- Account Status (Active/Inactive)
- Email Verification Status
- Phone Verification Status

#### **Account Details**
- Current Balance
- Last Login Date
- Member Since Date
- Client Secret (masked for security)

## 🔄 **API Call Flow**

### **Successful Flow**
```
1. User opens Profile screen
2. Show loading indicator
3. Fetch access token from storage
4. Make API call with Bearer token
5. Parse response data
6. Update local storage
7. Display fresh data
8. Show sync success indicator
```

### **Error Flow**
```
1. API call fails
2. Log error details
3. Attempt fallback to stored data
4. Show error message to user
5. Provide retry option
6. Maintain app functionality
```

## 🚨 **Error Handling**

### **Network Errors**
- Connection timeout
- Server unavailable
- Invalid response format

### **Authentication Errors**
- Invalid token
- Expired token
- Missing authorization

### **Data Errors**
- Missing required fields
- Invalid data format
- Parsing errors

## 📝 **Logging System**

### **API Logs**
```
[AUTH_SERVICE] 👤 Fetching user profile from API...
[AUTH_SERVICE] 📤 Profile API Headers: {...}
[AUTH_SERVICE] 📥 Profile API Response Status: 200
[AUTH_SERVICE] 📥 Profile API Response Body: {...}
[AUTH_SERVICE] ✅ Profile fetch successful!
[AUTH_SERVICE] 💾 User data updated in storage
```

### **Screen Logs**
```
[PROFILE] 👤 Loading user profile data...
[PROFILE] 🌐 Fetching fresh profile data from API...
[PROFILE] ✅ Fresh profile data loaded from API
[PROFILE] 🔄 Falling back to stored user data...
```

This integration provides a robust, user-friendly profile management system with real-time data synchronization! 🚀