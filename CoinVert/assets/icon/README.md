# 🪙 CoinVert App Icon Setup

## Quick Steps (Roman Urdu):

### Method 1: HTML Generator Use Karo (Recommended) ⭐

1. **`generate_icon.html` file ko browser mein kholo**
   - File location: `assets/icon/generate_icon.html`
   - Double click karo ya browser mein drag & drop karo

2. **Dono buttons pe click karke icons download karo:**
   - "Download Main Icon (1024x1024)" → saves `app_icon.png`
   - "Download Foreground Icon (432x432)" → saves `app_icon_foreground.png`

3. **Downloaded icons ko `assets/icon/` folder mein save karo**
   - Make sure filenames exactly match:
     - `app_icon.png`
     - `app_icon_foreground.png`

4. **Terminal mein ye commands run karo:**
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```

5. **Done! ✅** App rebuild karo aur naya icon dekho!

---

### Method 2: Manual Icon Creation

Agar HTML generator se icons nahi ban rahe, to ye online tools use kar sakte ho:

1. **Go to:** https://fonts.google.com/icons
2. **Search:** "currency_exchange"
3. **Download** the icon as PNG (1024x1024)
4. **Edit in any image editor:**
   - Background: Radial gradient (#1A237E to #000000)
   - Icon color: Gold (#FFD700)
   - Add golden border
5. Save as `app_icon.png` in `assets/icon/` folder
6. Create a smaller version (432x432) and save as `app_icon_foreground.png`

---

## Troubleshooting:

### Agar icons generate nahi ho rahe:
```bash
# Clean karke try karo
flutter clean
flutter pub get
dart run flutter_launcher_icons
```

### Agar command nahi chal rahi:
```bash
# Alternative command
flutter pub run flutter_launcher_icons
```

### Icons change nahi dikh rahe app mein:
```bash
# App completely uninstall karo aur fresh install karo
flutter clean
flutter run
```

---

## Icon Specifications:

- **Main Icon:** 1024x1024 px (PNG)
- **Foreground Icon:** 432x432 px (PNG, transparent background)
- **Background Color:** #1A237E (Deep Indigo)
- **Icon Color:** #FFD700 (Gold)
- **Style:** Material Design Currency Exchange Icon

---

## Note:
Ab jab bhi app run karoge, splash screen mein aur app icon mein same currency exchange icon dikhega! 🎉

