# NexaGrow Flutter App — Setup Guide

## Prerequisites

1. **Flutter SDK** ≥ 3.0.0 — https://docs.flutter.dev/get-started/install/windows
2. **Android Studio** with Android SDK (API 21+)
3. **Supabase project** configured (same project as the website)

---

## Step 1 — Configure credentials

Edit `lib/core/constants/app_config.dart` and replace the placeholder values with your real credentials, **or** pass them at build time:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=RAZORPAY_KEY_ID=rzp_test_xxxx \
  --dart-define=API_URL=https://your-nexagrow-website.vercel.app
```

`API_URL` must point to the deployed Next.js website. This is required for Razorpay payment creation and order placement from the mobile app.

---

## Step 2 — Install dependencies

```bash
flutter pub get
```

---

## Step 3 — Add fonts

Download Poppins from Google Fonts (https://fonts.google.com/specimen/Poppins) and place the `.ttf` files in `assets/fonts/`:
- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`

---

## Step 4 — Run the app (Android)

```bash
# Connect your Android device or start an emulator, then:
flutter run
```

---

## Step 5 — Build APK for distribution

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_xxxx \
  --dart-define=API_URL=https://your-nexagrow-website.vercel.app

# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Step 6 — Build App Bundle for Play Store

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_xxxx

# Output: build/app/outputs/bundle/release/app-release.aab
```

---

## Supabase Auth — Google OAuth (for mobile)

In Supabase Dashboard → Authentication → Providers → Google:
- Enable Google provider
- Add `com.nexagrow.app://login-callback` as an **authorized redirect URI** in Google Cloud Console
- Add the same URI in Supabase under "Additional Redirect URLs"

---

## iOS Build (when you get a Mac)

The `ios/` folder is pre-configured with:
- `ios/Runner/Info.plist` — all permissions + URL scheme `com.nexagrow.app`
- `ios/Runner/AppDelegate.swift` — deep link handling for OAuth + Razorpay
- `ios/Podfile` — iOS 13+ minimum, Flutter pod setup

### Steps on your Mac

1. Install **Xcode** from the App Store (v15+ recommended)
2. Install CocoaPods: `sudo gem install cocoapods`
3. In the project folder, generate the Xcode project files:
   ```bash
   flutter create --platforms ios .
   ```
   This merges our `ios/` files with the generated Xcode project — existing files are NOT overwritten.
4. Install CocoaPods dependencies:
   ```bash
   cd ios && pod install && cd ..
   ```
5. Open `ios/Runner.xcworkspace` in Xcode (always use `.xcworkspace`, not `.xcodeproj`)
6. In Xcode → Signing & Capabilities → set your Apple Developer Team
7. Set Bundle Identifier to `com.nexagrow.app`
8. Build and run:
   ```bash
   flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=your-anon-key \
     --dart-define=RAZORPAY_KEY_ID=rzp_live_xxxx \
     --dart-define=API_URL=https://your-nexagrow-website.vercel.app
   ```

### Build for App Store

```bash
flutter build ios --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key \
  --dart-define=RAZORPAY_KEY_ID=rzp_live_xxxx \
  --dart-define=API_URL=https://your-nexagrow-website.vercel.app
```

Then in Xcode: **Product → Archive → Distribute App → App Store Connect**

### Supabase Auth — Google OAuth on iOS

In Supabase Dashboard → Authentication → Providers → Google:
- Add `com.nexagrow.app://login-callback` as an **authorized redirect URI**

The URL scheme `com.nexagrow.app` is already configured in `ios/Runner/Info.plist`.

### Razorpay on iOS

Razorpay iOS SDK is included via `razorpay_flutter` pub package. It requires:
- iOS 13.0+ (already set in `Podfile`)
- The `com.nexagrow.app` URL scheme (already in `Info.plist`) for UPI app deep links

---

## App Structure

```
lib/
├── main.dart                 # Entry point, Supabase + Hive init
├── app.dart                  # MaterialApp.router with theme
├── core/
│   ├── constants/            # Colors, theme, strings, config
│   ├── models/               # Product, CartItem, Order
│   ├── services/             # Supabase queries, Razorpay, Auth
│   └── router/               # GoRouter configuration
├── providers/                # Riverpod state (auth, cart, products)
├── screens/                  # All pages
│   ├── splash/
│   ├── auth/                 # Login, Register
│   ├── home/
│   ├── products/             # List, Detail
│   ├── cart/
│   ├── checkout/             # Address form + payment
│   ├── orders/               # Order list + detail
│   ├── wishlist/
│   ├── search/
│   └── profile/
└── widgets/                  # Reusable: ProductCard, etc.
```
