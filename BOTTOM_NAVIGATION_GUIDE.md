# 🧭 Bottom Navigation Bar Guide

## 📱 **Navigation Structure**

The app now features a modern bottom navigation bar with 4 main sections:

### **1. 🏠 Home (SmsHomePage)**
- **Purpose**: SMS monitoring and management
- **Features**:
  - Real-time SMS listening status
  - User profile card with logout option
  - SMS processing statistics
  - Recent SMS activity log
  - Retry initialization button

### **2. 📊 Payment Details**
- **Purpose**: View payment history and balance
- **Features**:
  - Current balance display with gradient card
  - Quick stats (Total Credits/Debits)
  - Transaction history with status indicators
  - Credit/Debit transaction categorization
  - Transaction ID and date tracking

### **3. 💳 Payment Methods**
- **Purpose**: Manage payment methods
- **Features**:
  - List of saved payment methods
  - Default payment method selection
  - Add new payment methods (Bank, Card, UPI, Wallet)
  - Remove payment methods with confirmation
  - Payment method type icons and colors

### **4. 👤 Profile**
- **Purpose**: User account management
- **Features**:
  - User profile header with avatar
  - Personal information display
  - Account status indicators
  - Account details (balance, login history)
  - Edit profile and settings options
  - Logout functionality

## 🎨 **UI/UX Features**

### **Bottom Navigation Bar**
- **Fixed Type**: All 4 tabs always visible
- **Shadow Effect**: Subtle shadow for depth
- **Active State**: Primary color highlighting
- **Icons**: Intuitive icons for each section
- **Labels**: Clear, concise labels

### **Screen Management**
- **IndexedStack**: Maintains state across tabs
- **Smooth Transitions**: No loading between tabs
- **Memory Efficient**: Screens stay in memory

### **Navigation Flow**
```
Login/Signup → MainNavigationScreen → [Home|PaymentDetails|PaymentMethods|Profile]
```

## 🔧 **Technical Implementation**

### **File Structure**
```
lib/screens/
├── main_navigation_screen.dart    # Bottom nav wrapper
├── login_screen.dart             # Updated to navigate to MainNav
├── signup_screen.dart            # Updated to navigate to MainNav
├── payment_details_screen.dart   # Payment history & balance
├── payment_methods_screen.dart   # Payment method management
└── profile_screen.dart           # User profile & settings
```

### **Navigation Logic**
- **IndexedStack**: Preserves state when switching tabs
- **Tab Selection**: Updates current index and rebuilds UI
- **Deep Linking**: Each screen can be accessed directly
- **State Management**: Each screen manages its own state

## 📊 **Screen Features**

### **Payment Details Screen**
- **Balance Card**: Gradient design with current balance
- **Statistics**: Credit/Debit totals with color coding
- **Transaction List**: Scrollable list with status indicators
- **Loading States**: Shimmer effect while loading data

### **Payment Methods Screen**
- **Method Cards**: Visual cards for each payment method
- **Default Indicator**: Green badge for default method
- **Action Menu**: Set default or remove options
- **Add Method Sheet**: Bottom sheet with payment options

### **Profile Screen**
- **Header Card**: Gradient background with user avatar
- **Information Sections**: Organized data display
- **Status Indicators**: Color-coded verification status
- **Action Buttons**: Edit, Settings, and Logout options

## 🔐 **Authentication Integration**

### **Token Management**
- All screens have access to AuthService
- Automatic logout on token expiry
- Consistent logout flow across screens

### **User Data**
- Profile information loaded from stored tokens
- Real-time balance and transaction data
- Secure data handling throughout navigation

## 🎯 **Future Enhancements**

### **Planned Features**
- **Notifications Tab**: SMS notifications and alerts
- **Settings Screen**: App preferences and configurations
- **Help & Support**: FAQ and contact options
- **Transaction Filters**: Filter by date, type, amount
- **Payment Method Setup**: Complete payment integration

### **Performance Optimizations**
- **Lazy Loading**: Load screen data only when needed
- **Caching**: Cache frequently accessed data
- **Offline Support**: Basic functionality without internet

This bottom navigation structure provides a comprehensive user experience with easy access to all major app features! 🚀