# SMS Debug Checklist - Issue: SMS Receive Nahi Ho Raha

## 🔍 Problem
SMS phone par receive ho raha hai, lekin application mein koi response nahi aa raha.

## ✅ Quick Checks

### 1. SMS_RECEIVER Logs Check Karo
**Terminal mein:**
```bash
adb logcat -s SMS_RECEIVER:D SMS_MAIN_ACTIVITY:D
```

**Expected:**
```
D/SMS_RECEIVER: 📨 SmsReceiver: onReceive called
```

**Agar nahi aaye:**
- ❌ BroadcastReceiver trigger nahi ho raha
- Possible reasons:
  - Permission issue
  - Receiver not registered
  - Android version compatibility
  - **Device/OEM block:** Xiaomi, Huawei, Oppo etc. Settings > Battery > App > SMS Auto Reader > No restrictions

**⚠️ Important:** Jab **real SMS bhejo**, usi waqt logcat chal raha ho. Agar SMS aane par bhi `SMS_RECEIVER` ka koi log nahi aata, matlab system SMS broadcast app ko deliver nahi kar raha (receiver trigger hi nahi ho raha).

### 2. Permission Verify Karo
**Check:**
```bash
adb shell dumpsys package com.example.sms | findstr /i "permission"
```

**Ya manually:**
- Settings > Apps > SMS Auto Reader > Permissions
- **RECEIVE_SMS** aur **READ_SMS** dono **Allow** honi chahiye

### 3. App State Check
- ✅ App **foreground** mein ho (open/visible)
- ✅ Ya **background** mein ho (manifest receiver se kaam karega)
- ✅ **Recent se hataane ke baad bhi:** App ab **Foreground Service** use karti hai – notification "Secure Pay - Monitoring SMS for payment alerts" dikhegi aur process background mein chalegi. Logout par hi service band hoti hai.

### 4. Android Version Check
- Android 8.0+ (API 26+): Manifest receiver required
- Android 10+ (API 29+): Stricter permissions
- Android 12+ (API 31+): May need default SMS app

### 5. RCS vs SMS
- **Normal SMS** (bina internet): **SMS_RECEIVED** broadcast aata hai aur **content://sms** mein store hota hai – app BroadcastReceiver + ContentObserver + Polling se receive karti hai.
- **RCS** (Rich Communication Services – internet/mobile data use karta hai): **SMS_RECEIVED broadcast nahi aata**; RCS messages **content://mms** (MMS provider) mein store hote hain. App ab **MMS ContentObserver** + **MMS polling** se bhi **RCS/MMS** detect karti hai aur same format (senderNumber, smsText) mein Flutter ko bhej deti hai.
- App mein **SMS** ke liye ContentObserver + Polling (~4 sec) aur **MMS/RCS** ke liye alag MMS ContentObserver + same polling dono hain – dono type ke messages app ko milne chahiye.
- **Test ke liye:** Verification code (OTP) ya bank transaction SMS – aise message se test karo.

### 6. Xiaomi / Redmi / POCO (MIUI)
- **Settings → Apps → Manage apps → [Your SMS app] → Autostart → ON**
- **Settings → Battery → App battery saver → [App] → No restrictions**
- **Settings → Battery → Manage apps’ battery usage → [App] → Unrestricted**
- Reinstall ke baad ye settings **dobara check karo** – kabhi reset ho jati hain.

## 🛠️ Solutions

### Solution 1: App Restart (Hot Restart)
```bash
# Terminal mein 'R' press karo (hot restart)
# Ya app close karke dobara open karo
```

### Solution 2: Permission Re-grant
1. Settings > Apps > SMS Auto Reader
2. Permissions > SMS
3. **Revoke** karo
4. App open karo
5. **Allow** karo

### Solution 3: Check Logcat Filter
**Logcat mein:**
- Filter: `SMS_RECEIVER` ya `SMS`
- Level: **Debug** (D) ya **All**

### Solution 4: Test SMS Bhejo
**Test SMS format:**
```
UPI payment received. UPI Ref No: 123456789
```

**Check logs:**
```bash
adb logcat -s SMS_RECEIVER:D | findstr /i "onReceive"
```

## 📊 Expected Flow

1. **SMS Receive:**
   ```
   D/SMS_RECEIVER: 📨 SmsReceiver: onReceive called
   D/SMS_RECEIVER: ✅ SMS_RECEIVED_ACTION matched!
   D/SMS_RECEIVER: 📱 Sender: +91XXXXXXXXXX
   ```

2. **Flutter Receive:**
   ```
   I/flutter: [SMS_SERVICE] 🎯 RAW Event received from native
   I/flutter: [SMS_RECEIVER] 📱 SMS Received from: +91XXXXXXXXXX
   ```

3. **Bank Detection:**
   ```
   I/flutter: [SMS_SERVICE] ✅ Bank-related SMS detected!
   ```

4. **Webhook Call:**
   ```
   I/flutter: [SMS_WEBHOOK] 🚀 Starting webhook call...
   I/flutter: [SMS_WEBHOOK] ✅ SMS sent to webhook successfully!
   ```

## 🚨 Common Issues

### Issue: "EventChannel connected" / EMPTY warning on app start
**Cause:** Ye **test message** hai – native EventChannel connection check ke liye bhejta hai
**Fix:** Code update ho chuka – ab is message ko **ignore** kiya jata hai, koi warning nahi aayegi

### Issue: SMS_RECEIVER logs nahi aaye (SMS aate waqt)
**Cause:** BroadcastReceiver trigger hi nahi ho raha – system app ko SMS broadcast deliver nahi kar raha
**Fix (order mein try karo):**
1. **Battery / Background:** Settings > Apps > [Your SMS app] > Battery → **Unrestricted** (ya "Don't optimize")
2. **Xiaomi / Redmi / POCO:** Settings > Apps > Manage apps > [App] > Autostart → **ON**. Battery saver → No restrictions
3. **Oppo / Realme / Vivo:** Settings > Battery > App battery management > [App] → Don't optimize. Settings > App Management > [App] → Allow run in background
4. **Samsung:** Settings > Apps > [App] > Battery → Unrestricted. Allow background activity
5. **OnePlus:** Settings > Battery > Battery optimization > [App] → Don't optimize
6. App ko **force-close mat karo** – recent apps se swipe karke close karna bhi kabhi kabhi receiver block karta hai
7. **Default SMS app try karo (optional):** Settings > Apps > Default apps > SMS app → [Your SMS app] select karo (agar app default SMS app ban sakta ho to SMS pakka aayega)

### Issue: eventSink null
**Cause:** SMS aaya jab app background mein tha – EventChannel abhi connect nahi tha
**Fix:**
- App open karo (Flutter connect hote hi pending SMS bhej diye jayenge)
- Code mein **pending SMS** add kiya gaya: SMS aaye aur eventSink null ho to store ho jata hai, jab app open hota hai tab Flutter ko bhej diya jata hai

### Issue: Permission denied
**Cause:** SMS permission grant nahi hui
**Fix:**
- Settings se manually grant karo
- App restart karo

## 📝 Next Steps (SMS abhi bhi receive nahi ho raha?)

1. ✅ **Pehle logcat start karo**, phir **dusre phone se SMS bhejo**:  
   `adb logcat -s SMS_RECEIVER:D SMS_MAIN_ACTIVITY:D`
2. ✅ SMS aate hi logcat dekho: kya **koi bhi** line `SMS_RECEIVER` ya `onReceive` dikhti hai?
   - **Haan** → Receiver chal raha hai; Flutter ko bhi milna chahiye (pending SMS bhi send ho raha hai)
   - **Nahi** → **Yehi problem hai** – OS app ko SMS broadcast deliver nahi kar raha. Upar wale **OEM/Battery** steps zaroor karo (Battery Unrestricted, Autostart ON, etc.)
3. ✅ **Battery:** App ko Battery → Unrestricted karo (har OEM mein option thoda alag hai)
4. ✅ **Autostart:** Xiaomi/Oppo/Vivo par Autostart / "Run in background" ON karo
5. ✅ Logs share karo agar SMS_RECEIVER log **aane ke baad bhi** Flutter mein SMS nahi dikhe
