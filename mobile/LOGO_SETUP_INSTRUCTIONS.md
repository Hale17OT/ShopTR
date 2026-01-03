# Logo Setup Instructions

## Overview
Your SHOPTR logo (lime green background with black circle containing white "SHOPTR" text) needs to be resized and placed in multiple locations for the app.

## Required Image Files

### 1. Main Logo Asset (for Splash Screen)
**Location:** `mobile/assets/images/logo.png`
- **Size:** 512x512 pixels (square)
- **Format:** PNG with transparency
- **Usage:** Displayed on splash screen

### 2. Android App Icons
**Location:** `mobile/android/app/src/main/res/mipmap-*/ic_launcher.png`

You need to create these sizes:
- `mipmap-mdpi/ic_launcher.png` - 48x48px
- `mipmap-hdpi/ic_launcher.png` - 72x72px
- `mipmap-xhdpi/ic_launcher.png` - 96x96px
- `mipmap-xxhdpi/ic_launcher.png` - 144x144px
- `mipmap-xxxhdpi/ic_launcher.png` - 192x192px

### 3. iOS App Icons
**Location:** `mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/`

You need these sizes:
- `Icon-App-20x20@1x.png` - 20x20px
- `Icon-App-20x20@2x.png` - 40x40px
- `Icon-App-20x20@3x.png` - 60x60px
- `Icon-App-29x29@1x.png` - 29x29px
- `Icon-App-29x29@2x.png` - 58x58px
- `Icon-App-29x29@3x.png` - 87x87px
- `Icon-App-40x40@1x.png` - 40x40px
- `Icon-App-40x40@2x.png` - 80x80px
- `Icon-App-40x40@3x.png` - 120x120px
- `Icon-App-60x60@2x.png` - 120x120px
- `Icon-App-60x60@3x.png` - 180x180px
- `Icon-App-76x76@1x.png` - 76x76px
- `Icon-App-76x76@2x.png` - 152x152px
- `Icon-App-83.5x83.5@2x.png` - 167x167px
- `Icon-App-1024x1024@1x.png` - 1024x1024px (required for App Store)

### 4. Web Icons
**Location:** `mobile/web/icons/`

- `Icon-192.png` - 192x192px
- `Icon-512.png` - 512x512px
- `Icon-maskable-192.png` - 192x192px (with safe zone padding)
- `Icon-maskable-512.png` - 512x512px (with safe zone padding)
- `favicon.png` - 32x32px (in `mobile/web/` folder)

### 5. macOS App Icons
**Location:** `mobile/macos/Runner/Assets.xcassets/AppIcon.appiconset/`

- `app_icon_16.png` - 16x16px
- `app_icon_32.png` - 32x32px
- `app_icon_64.png` - 64x64px
- `app_icon_128.png` - 128x128px
- `app_icon_256.png` - 256x256px
- `app_icon_512.png` - 512x512px
- `app_icon_1024.png` - 1024x1024px

## How to Resize Your Logo

### Option 1: Online Tools
1. Use [Squoosh](https://squoosh.app/) or [TinyPNG](https://tinypng.com/) to resize
2. Upload your logo image
3. Resize to each required dimension
4. Download and save to the correct location

### Option 2: Image Editing Software
1. Open your logo in Photoshop, GIMP, or similar
2. Create a new image with the required dimensions
3. Paste/resize your logo to fit
4. Export as PNG
5. Save to the correct location

### Option 3: Flutter Tools
You can use the `flutter_launcher_icons` package:
1. Add to `pubspec.yaml`:
```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/images/logo.png"
  min_sdk_android: 21
  web:
    generate: true
    image_path: "assets/images/logo.png"
    background_color: "#32CD32" # Lime green
    theme_color: "#000000" # Black
```

2. Run: `flutter pub get`
3. Run: `flutter pub run flutter_launcher_icons`

## Important Notes

1. **App Icons**: For app icons, the logo should be centered with some padding (safe zone) so it doesn't get cut off on different devices
2. **Maskable Icons**: Web maskable icons need extra padding (about 20% on all sides) to ensure the logo isn't cut off when masked
3. **Format**: Always use PNG format with transparency
4. **Quality**: Use high-quality source image (at least 1024x1024px) before resizing

## After Adding Images

1. Run `flutter clean`
2. Run `flutter pub get`
3. Rebuild the app: `flutter run`

## Current Logo Design
- Background: Lime green (#32CD32 or similar)
- Circle: Black
- Text: White "SHOPTR" in sans-serif font
- Style: Minimalist, high contrast

Make sure all resized versions maintain this design and readability!

