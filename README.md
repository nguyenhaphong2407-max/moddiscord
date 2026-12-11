# HAPHONG × AEBT iOS Companion

This Xcode project creates an iOS app that opens the official Discord website (`https://discord.com/app`) inside its own `WKWebView` and adds local visual styling.

## Features
- Triple-tap on the page to open/close the AEBT Mod Center.
- Six themes: Aurora, Midnight, Rose, Crimson, Emerald, Graphite.
- Custom background color and accent color.
- Pick a local photo as the web page background; image is stored in the app's Documents folder.
- Rounded UI, soft panels, dynamic hover CSS.
- Persistent web session using `WKWebsiteDataStore.default()`.
- No Discord token extraction, no password collection, no arbitrary user-script runner.

## Important limitations
- This is an AEBT-branded iOS wrapper around the official Discord website, not a patched copy of the installed Discord app.
- The AEBT menu appears only inside this app. iOS apps cannot draw an overlay over another app such as the separately installed Discord app.
- Discord Web may limit some features on iOS/WebKit; voice, screen sharing, push notifications, and login compatibility are not guaranteed.
- Discord may change its page classes, so some CSS selectors may need maintenance.
- This project is unsigned source. A real `.ipa` must be built with Xcode on macOS, then signed with your own valid certificate/profile in Esign.

## Build an unsigned IPA on macOS
1. Open `AEBTDiscordMod.xcodeproj` in Xcode.
2. Select the `AEBTDiscordMod` scheme and an iPhone device destination.
3. Set your own Bundle Identifier and Team settings if required.
4. Or run:

```bash
bash build_unsigned_ipa_macos.sh
```

The script uses `xcodebuild` to build for `iphoneos`, then packages the `.app` into `Payload/AEBTDiscordMod.app` and creates `dist/AEBTDiscordMod-unsigned.ipa`.

## Install with Esign
Transfer the unsigned IPA to your iPhone, import it into Esign, sign it using your own certificate and provisioning profile, then install. Esign does not compile Swift source; Xcode is required first.
