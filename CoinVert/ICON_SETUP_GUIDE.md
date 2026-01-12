# 🪙 CoinVert - App Icon Setup Guide (Roman Urdu)

## ⚡ Quick Method (Recommended):

### Step 1: Browser mein icon generate karo

1. **File kholo:** `assets/icon/generate_icon.html`
   - Is file pe **double-click** karo
   - Ya browser mein **drag & drop** karo

2. **Page khulne ke baad:**
   - Currency exchange icon ka preview dikhega (golden color)
   - 2 download buttons dikhenge

3. **Dono buttons pe click karo:**
   - Click: "📥 Download Main Icon (1024x1024)"
     → `app_icon.png` download hoga
   - Click: "📥 Download Foreground Icon (432x432)"  
     → `app_icon_foreground.png` download hoga

### Step 2: Files ko sahi jagah move karo

```
Downloads folder se:
✓ app_icon.png
✓ app_icon_foreground.png

Yahan paste karo:
📁 D:\desktop applications\CoinVert\assets\icon\
```

### Step 3: Icon generate karo

**Option A - Batch File Use Karo (Easiest):**
```bash
# Double click karo is file pe:
setup_icon.bat
```

**Option B - Manual Commands:**
```bash
cd "D:\desktop applications\CoinVert"
flutter pub get
dart run flutter_launcher_icons
```

### Step 4: App rebuild karo
```bash
flutter clean
flutter run
```

---

## 🎨 Alternative Method: Online Tool Use Karo

Agar HTML generator se problem aa rahi hai:

### Option 1: App Icon Generator Online
1. Go to: **https://www.appicon.co/**
2. Upload any currency/exchange related image
3. Download all icons
4. Extract karke sahi folders mein paste karo

### Option 2: Manual Icon Creation
1. Go to: **https://fonts.google.com/icons**
2. Search: "currency_exchange"
3. Download PNG (1024x1024)
4. Background add karo (Dark blue: #1A237E)
5. Icon color: Gold (#FFD700)
6. Save as `app_icon.png`

---

## 🔍 Troubleshooting:

### Icons download nahi ho rahe?
- Browser ki settings check karo (downloads block na ho)
- Right click → "Save as" try karo
- Different browser use karo (Chrome, Edge, Firefox)

### "dart run flutter_launcher_icons" command fail ho rahi hai?
```bash
# Alternative command try karo:
flutter pub run flutter_launcher_icons:main
```

### Icons app mein nahi dikh rahe?
```bash
# App completely uninstall karo phone se
# Phir fresh install karo:
flutter clean
flutter run
```

### Still not working?
```bash
# Build folder delete karke try karo:
flutter clean
flutter pub get
dart run flutter_launcher_icons
flutter run
```

---

## ✅ Verification:

Icons properly set hone ke baad:

✓ **Home screen** pe CoinVert icon dikhega (currency exchange symbol)
✓ **App drawer** mein golden icon hoga
✓ **Settings** mein app name "CoinVert" hoga
✓ Icon ki **background dark blue** hogi
✓ **Symbol golden** color ka hoga

---

## 📸 Expected Result:

```
Icon Design:
- Background: Dark blue to black gradient (#1A237E → #000000)
- Border: Golden circle (#FFD700)
- Center: Currency exchange icon ($ ⇄ €)
- Color: Gold (#FFD700)
```

---

## 🆘 Need Help?

Agar abhi bhi icons generate nahi ho rahe:

1. **Check files:**
   ```bash
   dir assets\icon
   # You should see: app_icon.png and app_icon_foreground.png
   ```

2. **File sizes check karo:**
   - app_icon.png should be around 50-150 KB
   - app_icon_foreground.png should be around 30-80 KB

3. **Permissions check karo:**
   - Folder read/write permissions hone chahiye

---

**Important:** Jab tak `app_icon.png` aur `app_icon_foreground.png` files `assets/icon/` folder mein nahi hongi, tab tak icons generate nahi honge!

Pehle HTML generator se icons download karo, phir `setup_icon.bat` run karo! 🎯

