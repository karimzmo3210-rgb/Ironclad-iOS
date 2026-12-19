# Ironclad for iPhone — capability probe (v0.1)

First milestone of the native SwiftUI personal focus app. It requests individual
Family Controls authorization, opens Apple's native app picker, applies selected
app shields and web filters, and offers a manual clear operation.
The purpose is to verify on a real iPhone that authorization and blocking work
**before** implementing irreversible-in-app timed sessions.

## Build on Windows using GitHub

Commit these files (including the hidden .github directory) to the repository.
Open Actions → Build iOS capability probe. Run the workflow manually if it does
not start after pushing to main. GitHub's hosted macOS runner generates the
Xcode project and builds the application for an iPhone; a separate simulator
step tests domain normalization. The artifact named
Ironclad-capability-probe-UNSIGNED contains a **device build that is unsigned**.
It cannot be installed directly on a stock iPhone.

A successful unsigned build proves compilation only. It does not prove valid
signing, Family Controls access, or real-device behavior.

## Apple signing gate (do not buy anything yet)

The capability is declared in Ironclad/Ironclad.entitlements. Signing needs a
provisioning profile that actually authorizes that entitlement for this bundle
identifier. Re-signing with an ordinary free sideloading tool cannot grant
restricted permissions; stripping the entitlement makes this test invalid.
Apple documents Family Controls development access through the Apple Developer
Program and requires approval for the distribution capability where applicable.

- [Configuring Family Controls](https://developer.apple.com/documentation/xcode/configuring-family-controls)
- [Supported iOS capabilities](https://developer.apple.com/help/account/reference/supported-capabilities-ios/)
- [Requesting Family Controls entitlement](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement)
- [Individual authorization and its limitations](https://developer.apple.com/videos/play/wwdc2022/110336/)

Never upload an Apple password, API key, certificate, private key, provisioning
profile, or device identifier to this public repository. The build workflow
uses no credentials and does not attempt automatic signing.

## Real-device capability test (only after valid signing)

1. Install on the iPhone through a valid development or approved distribution
   signing method.
2. Open Ironclad; grant Screen Time access, selecting individual authorization.
3. Select one nonessential app and optionally one test website. Do not select
   categories, critical apps, or sites needed in an emergency.
4. Press Apply test restrictions; confirm.
5. Launch the selected app and visit the specified website in Safari. Try any
   other browser you use separately; do not presume equal enforcement.
6. Reopen Ironclad and press Clear all Ironclad test restrictions. Verify that
   both work again. The test persists until manually cleared; it is not timed.
7. If needed, revoke Ironclad's Screen Time permission in iOS Settings.

The status "requested" indicates a configuration change, not measured success.
iOS owners can revoke individual authorization, and individual authorization
does not inherently prevent deletion. This probe does not turn on the
device-wide denyAppRemoval setting.

## Intended next milestones

Only after physical-device capability tests:
- Duration selection, durable session state, no in-app early unlock.
- Device Activity Monitor extension for expiry while the app is closed;
  verify across reboot, time changes and authorization revocation.
- Device Activity Report extension showing usage of explicitly selected apps,
  not the combined music/entertainment total. Reports use Apple's activity
  data; iOS does not permit an independent arbitrary cross-app usage monitor.
- Investigate optional deletion restriction (global implications and owner
  permission revocation must be explained and tested).
- No backend, telemetry, account system or personal data in GitHub.

## Local development

Use Xcode on macOS, install XcodeGen, and run `xcodegen generate` in the
repository root. The generated .xcodeproj is not checked into source control.
