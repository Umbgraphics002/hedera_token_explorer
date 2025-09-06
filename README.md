# Hedera Token Explorer (MVP)

This package contains the `lib/` source code for the Hedera Token Explorer MVP.
It includes:
- Live Hedera Mirror Node integration (testnet)
- Token provider, caching, pagination (infinite scroll)
- Theme (system/light/dark) persisted via SharedPreferences
- Splash, Onboarding, Home, Explore, Wallet, Profile, Alerts, Search, AI chat (stub)
- Token detail fetching and alerts basics

## How to run locally

1. Ensure you have Flutter installed: https://flutter.dev/docs/get-started/install
2. From this folder run:
   ```bash
   flutter pub get
   ```
3. If you **do not** have `android/` or other platform folders in this archive (they are not included), run:
   ```bash
   flutter create .
   ```
   This will create platform folders (android/ios/web) required to run the app.
4. Then run:
   ```bash
   flutter run
   ```

## Notes & next steps
- The app uses the Hedera **testnet** mirror node by default. Switch to mainnet by editing `lib/services/api.dart` `mirrorBase` variable.
- SaucerSwap price endpoints may require API keys or different endpoints. The code tries best-effort lookups.
- To integrate AI (OpenAI), add your API keys and wire the `lib/screens/ai_chat_screen.dart` with a provider/service.

If you want, I can create a full project including `android/` and `ios/` folders, but that makes the archive large. Generating platform folders locally with `flutter create .` is faster and recommended.
