# 🔔 Notification Testing Guide (Roman Urdu)

## ✅ Setup Complete!

Notification service ab fully functional hai with custom sound (`ringing.mp3`)!

---

## 📱 Kaise Test Kare:

### Method 1: Rate Alert Set Karo

1. **App run karo:**
   ```bash
   flutter run
   ```

2. **Drawer kholo** (☰ icon)

3. **"Rate Alerts" pe tap karo**

4. **New alert create karo:**
   - Currency pair select karo (e.g., USD to PKR)
   - Target rate set karo (current rate se thoda upar ya neeche)
   - Save karo

5. **Jab rate change hoga:**
   - ✅ Notification aayega
   - 🔊 Sound bajega (`ringing.mp3`)
   - 📳 Phone vibrate hoga

---

## 🧪 Direct Test (Debug):

App mein notification test karne ke liye, main.dart mein ye temporary code add kar sakte ho:

```dart
// Test notification button
FloatingActionButton(
  onPressed: () {
    _notificationService.showNotification(
      'Test Alert!',
      'Currency rate reached your target!'
    );
  },
  child: Icon(Icons.notifications),
)
```

---

## 🔊 Sound Details:

**File:** `ringing.mp3` (150KB)
- **Android:** Stored in `android/app/src/main/res/raw/`
- **iOS:** Stored in `ios/Runner/`
- **Assets:** Backup in `assets/`

**Notification Features:**
✓ Custom sound (ringing.mp3)
✓ Vibration
✓ High priority
✓ Golden accent color (#FFD700)
✓ App icon badge
✓ Persistent until dismissed

---

## ⚙️ Notification Settings:

### Android:
- Channel: "Rate Alerts"
- Sound: Custom (ringing.mp3)
- Importance: High
- Vibration: Enabled
- LED: Gold color

### iOS:
- Sound: ringing.mp3
- Badge: Enabled
- Banner: Enabled
- Alert: Enabled

---

## 🚨 Troubleshooting:

### Sound nahi aa rahi?

**Android:**
1. Settings → Apps → CoinVert → Notifications
2. "Rate Alerts" channel pe tap karo
3. Sound enabled hai check karo
4. Volume check karo (notification volume)

**iOS:**
1. Settings → Notifications → CoinVert
2. Sounds ON kare
3. Do Not Disturb OFF kare

### Notification hi nahi aa rahi?

```bash
# Permissions check karo:
# Android: Settings → Apps → CoinVert → Permissions
# "Notifications" should be allowed

# Fresh install try karo:
flutter clean
flutter run
```

### Sound file missing error?

```bash
# Files check karo:
dir android\app\src\main\res\raw\ringing.mp3
dir ios\Runner\ringing.mp3

# Agar missing hai to copy karo:
copy assets\ringing.mp3 android\app\src\main\res\raw\
copy assets\ringing.mp3 ios\Runner\
```

---

## 📝 Important Notes:

1. **Permissions:** Pehli baar app run karne pe notification permission pop up aayega - ALLOW karo
2. **Sound:** Device silent/vibrate mode mein ho to sound nahi aayegi
3. **Battery:** Battery saver mode mein notifications delay ho sakte hain
4. **Testing:** Real device pe test karna better hai emulator se

---

## 🎯 Expected Behavior:

Jab rate alert trigger hoga:

1. 📱 **Notification bar mein:**
   - CoinVert icon dikhega
   - Alert title & message
   - Golden accent line

2. 🔊 **Sound:**
   - `ringing.mp3` play hoga
   - Full volume pe bajega

3. 📳 **Vibration:**
   - Short vibration pattern
   - Once when notification arrives

4. 🔔 **Badge:**
   - App icon pe badge number

---

**Ready! Ab app run karo aur notification test karo!** 🎉

```bash
flutter run
```

