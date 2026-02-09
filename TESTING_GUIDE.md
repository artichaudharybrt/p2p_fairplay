# SMS Auto Reader - Testing Guide (Test Karne Ka Tarika)

## 📋 Overview
Yeh guide batata hai ki SMS Auto Reader app ko kaise test karna hai aur logs kaise check karne hain.

---

## 🚀 Step 1: App Build Karo

### Terminal mein commands:
```bash
# Clean previous build
flutter clean

# Get dependencies
flutter pub get

# Run app (debug mode)
flutter run

# Ya release build
flutter build apk
```

---

## ✅ Step 2: Permissions Check Karo

### App chalane ke baad:
1. App open hote hi **SMS permission dialog** aayega
2. **"Allow"** button tap karo
3. Agar dialog nahi aaya, to:
   - **"Retry Initialization"** button tap karo
   - Ya manually: **Settings > Apps > SMS Auto Reader > Permissions > SMS > Allow**

### Check karne ke liye:
- App screen par **"Listening for SMS..."** dikhna chahiye
- Agar **"SMS permission denied"** dikhe, to permission manually grant karo

---

## 📱 Step 3: SMS Receive Karne Ke Liye Test Karo

### Method 1: Real SMS Send Karo (Recommended)
1. **Dusre phone se** SMS bhejo jo **bank-related keywords** contain kare
2. Test SMS examples:
   ```
   "You received Rs.1000.00 via UPI. UPI Ref No: UPI123456789"
   ```
   ```
   "NEFT transaction successful. UTR: UTR123456789"
   ```
   ```
   "IMPS payment received. Amount: Rs.5000.00"
   ```
   ```
   "UPI payment of Rs.2000.00 received from John Doe"
   ```

### Method 2: SMS Simulator (Developer mode)
- ADB command se test SMS bhej sakte ho (advanced)

---

## 📊 Step 4: Logs Check Karo

### Important: **2 types ke logs hain**

#### **A. Dart/Flutter Logs** (App Console mein)
- Android Studio mein: **Run** tab (bottom panel)
- Ya terminal mein: `flutter run` command ke output mein

**Expected Logs:**
```
I/flutter: [SMS_APP] 🚀 App initializing...
I/flutter: [SMS_PERMISSION] ✅ SMS permissions granted!
I/flutter: [SMS_SERVICE] ✅ EventChannel stream created
I/flutter: [SMS_SERVICE] ✅ SMS listener initialized successfully!
```

**Jab SMS aaye:**
```
I/flutter: [SMS_SERVICE] 🎯 RAW Event received from native: {senderNumber: +91XXXXXXXXXX, smsText: ...}
I/flutter: [SMS_RECEIVER] 📱 SMS Received from: +91XXXXXXXXXX
I/flutter: [SMS_SERVICE] ✅ Bank-related SMS detected!
I/flutter: [SMS_WEBHOOK] 🚀 Starting webhook call...
I/flutter: [SMS_WEBHOOK] ✅ SMS sent to webhook successfully!
```

#### **B. Kotlin/Android Logs** (Logcat mein)
- Android Studio mein: **Logcat** tab (bottom panel)
- Ya ADB command: `adb logcat`

**Filter karo (Logcat mein):**
```
SMS_RECEIVER SMS_MAIN_ACTIVITY
```

**Ya terminal mein:**
```bash
adb logcat -s SMS_RECEIVER:D SMS_MAIN_ACTIVITY:D
```

**Expected Logs:**
```
D/SMS_MAIN_ACTIVITY: 🚀 MainActivity: onCreate called
D/SMS_MAIN_ACTIVITY: 🚀 MainActivity: configureFlutterEngine called
D/SMS_MAIN_ACTIVITY: 👂 EventChannel: onListen called
D/SMS_MAIN_ACTIVITY: ✅ EventChannel: eventSink set successfully
D/SMS_MAIN_ACTIVITY: ✅ SMS BroadcastReceiver registered successfully
```

**Jab SMS aaye:**
```
D/SMS_RECEIVER: 📨 SmsReceiver: onReceive called
D/SMS_RECEIVER: ✅ SMS_RECEIVED_ACTION matched!
D/SMS_RECEIVER: 📱 Sender: +91XXXXXXXXXX
D/SMS_RECEIVER: 📱 Message: You received Rs.1000.00 via UPI...
D/SMS_RECEIVER: 📤 Sending SMS data to Flutter via EventChannel...
D/SMS_RECEIVER: ✅ SMS data sent to Flutter successfully!
```

---

## 🔍 Step 5: Logs Filter Karne Ka Tarika

### Android Studio Logcat mein:

**Option 1: Text Filter**
1. Logcat tab kholo
2. Top search box mein type karo: `SMS_RECEIVER` ya `SMS_SERVICE`
3. Ya regex: `SMS_RECEIVER|SMS_MAIN_ACTIVITY`

**Option 2: Advanced Filter**
1. Logcat mein **"Edit Filter Configuration"** click karo
2. Filter Name: `SMS_App`
3. **Log Tag (Regex):** `SMS_RECEIVER|SMS_MAIN_ACTIVITY|SMS_SERVICE`
4. Save karo

### Terminal/Command Prompt mein:

**All SMS logs:**
```bash
adb logcat | findstr /i "SMS"
```

**Specific tags:**
```bash
adb logcat -s SMS_RECEIVER:D SMS_MAIN_ACTIVITY:D
```

**Flutter logs:**
```bash
adb logcat | findstr /i "flutter"
```

---

## 🧪 Step 6: Complete Test Flow

### Test Scenario 1: Bank SMS Receive Test
1. ✅ App run karo (`flutter run`)
2. ✅ Permission grant karo
3. ✅ App screen par **"Listening for SMS..."** check karo
4. ✅ Test SMS bhejo (UPI/UTR keyword ke saath)
5. ✅ Logs check karo:
   - Flutter console mein: `[SMS_RECEIVER] 📱 SMS Received`
   - Logcat mein: `D/SMS_RECEIVER: 📨 SmsReceiver: onReceive called`
6. ✅ Webhook call verify karo:
   - Flutter console mein: `[SMS_WEBHOOK] ✅ SMS sent to webhook successfully!`

### Test Scenario 2: Non-Bank SMS Test
1. ✅ Normal SMS bhejo (bank keywords ke bina)
2. ✅ Check karo: SMS **ignore** hoga
3. ✅ Flutter console mein: `[SMS_SERVICE] ❌ Not a bank-related SMS, ignoring...`

### Test Scenario 3: Webhook API Test
1. ✅ Webhook server running ho: `http://192.168.31.4:3001`
2. ✅ Device same network par ho
3. ✅ Bank SMS bhejo
4. ✅ Webhook logs check karo:
   ```
   [SMS_WEBHOOK] 🚀 Starting webhook call...
   [SMS_WEBHOOK] 📍 URL: http://192.168.31.4:3001/api/v1/webhook/sms-received
   [SMS_WEBHOOK] ✅ SMS sent to webhook successfully! Status: 200
   ```

---

## 🐛 Troubleshooting (Common Issues)

### Issue 1: Permission Denied
**Symptoms:**
- App screen par: "SMS permission denied"
- Flutter console: `[SMS_PERMISSION] ❌ SMS permissions not granted!`

**Solution:**
1. Settings > Apps > SMS Auto Reader > Permissions > SMS > Allow
2. App restart karo (hot restart, not hot reload)

### Issue 2: SMS Receive Nahi Ho Raha
**Symptoms:**
- SMS bhejo but koi logs nahi aaye
- `SMS_RECEIVER` logs nahi dikh rahe

**Check:**
1. ✅ Permission granted hai?
2. ✅ App foreground mein hai? (Manifest receiver background mein kaam karega)
3. ✅ Logs filter sahi hai? `adb logcat -s SMS_RECEIVER:D`

**Solution:**
- App close karke dobara open karo
- Hot restart karo (not hot reload)

### Issue 3: EventChannel Connect Nahi Ho Raha
**Symptoms:**
- Flutter console: `[SMS_SERVICE] ✅ EventChannel stream created`
- But `SMS_MAIN_ACTIVITY` logs nahi dikhe

**Check:**
```bash
adb logcat -s SMS_MAIN_ACTIVITY:D
```

**Expected:**
```
D/SMS_MAIN_ACTIVITY: 👂 EventChannel: onListen called
```

**If missing:**
- Hot restart karo (not hot reload)
- App uninstall karke dobara install karo

### Issue 4: Webhook Call Fail
**Symptoms:**
- `[SMS_WEBHOOK] ❌ Error sending SMS to webhook`

**Check:**
1. ✅ Webhook server running hai?
2. ✅ Device same network par hai?
3. ✅ URL sahi hai? `http://192.168.31.4:3001/api/v1/webhook/sms-received`

**Test webhook:**
```bash
curl -X POST http://192.168.31.4:3001/api/v1/webhook/sms-received \
  -H "Content-Type: application/json" \
  -d '{"smsText":"Test message"}'
```

---

## 📝 Log Tags Summary

### Flutter/Dart Tags (Flutter Console):
- `[SMS_APP]` - App initialization
- `[SMS_SERVICE]` - SMS service operations
- `[SMS_RECEIVER]` - SMS receive events
- `[SMS_WEBHOOK]` - Webhook API calls
- `[SMS_PERMISSION]` - Permission requests

### Kotlin/Android Tags (Logcat):
- `SMS_RECEIVER` - Native SMS receiver
- `SMS_MAIN_ACTIVITY` - MainActivity setup

### Quick Filter Commands:
```bash
# All SMS logs
adb logcat | findstr /i "SMS"

# Flutter logs only
adb logcat | findstr /i "flutter"

# Kotlin logs only
adb logcat -s SMS_RECEIVER:D SMS_MAIN_ACTIVITY:D

# All app logs
adb logcat | findstr /i "com.example.sms"
```

---

## ✅ Success Criteria (Kaam Kaise Karega)

### Jab sab theek se kaam kar raha ho:

1. ✅ **App Start:**
   - Screen par: "Listening for SMS..."
   - Flutter console: `[SMS_SERVICE] ✅ SMS listener initialized successfully!`
   - Logcat: `D/SMS_MAIN_ACTIVITY: ✅ EventChannel: eventSink set successfully`

2. ✅ **SMS Receive:**
   - Flutter console: `[SMS_RECEIVER] 📱 SMS Received from: ...`
   - Logcat: `D/SMS_RECEIVER: 📨 SmsReceiver: onReceive called`

3. ✅ **Bank SMS Detect:**
   - Flutter console: `[SMS_SERVICE] ✅ Bank-related SMS detected!`

4. ✅ **Webhook Call:**
   - Flutter console: `[SMS_WEBHOOK] ✅ SMS sent to webhook successfully! Status: 200`
   - Webhook server par request aayega

---

## 🎯 Testing Checklist

- [ ] App build successfully ho rahi hai
- [ ] SMS permission properly grant ho rahi hai
- [ ] App screen par "Listening for SMS..." dikh raha hai
- [ ] Test SMS bhejne par logs dikh rahe hain
- [ ] Bank SMS detect ho raha hai
- [ ] Non-bank SMS ignore ho raha hai
- [ ] Webhook API call successfully ho raha hai
- [ ] Webhook server par data properly receive ho raha hai

---

## 📞 Help & Support

Agar koi issue aaye:
1. Logs check karo (Flutter console + Logcat)
2. Permission verify karo
3. Hot restart try karo (not hot reload)
4. App uninstall/install karo agar zarurat ho

---

## 🔗 Important Links

- **Webhook URL:** `http://192.168.31.4:3001/api/v1/webhook/sms-received`
- **Log Filter:** `SMS_RECEIVER|SMS_MAIN_ACTIVITY|SMS_SERVICE`
- **Permission:** Settings > Apps > SMS Auto Reader > Permissions

---

**Last Updated:** 2024-01-17
**Version:** 1.0.0
