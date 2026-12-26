# Apple Risk Guard — iOS starter project

A native SwiftUI starter app with a dark cybersecurity dashboard. The scan runs locally and does not transmit device data.

## Open in Xcode
1. On a Mac, install a current version of Xcode.
2. Create a new iOS App project named `AppleRiskGuard` (Interface: SwiftUI, Language: Swift).
3. Replace the generated app entry point and `ContentView.swift` with the files in this folder, and add `SecurityScanner.swift` to the app target.
4. Set the deployment target to iOS 16.0 or later.
5. In Signing & Capabilities, select your Apple Developer Team and use a unique Bundle Identifier.
6. Build and run on a physical iPhone for device testing.

## TestFlight
1. Enroll in the Apple Developer Program.
2. In Xcode, select Any iOS Device (arm64), then Product → Archive.
3. In Organizer, choose Distribute App → App Store Connect → Upload.
4. In App Store Connect, complete the app record and TestFlight information, then add internal testers. External testing may require Beta App Review.

## Important iOS limitations
- A normal App Store app cannot enumerate all installed configuration profiles, read the full system certificate store, inspect other apps' private data, or run a full-device antivirus scan.
- The jailbreak check uses common filesystem indicators. A clean result does not prove the device is not jailbroken; jailbreaks can hide these indicators.
- The score is a heuristic for the checks implemented here, not an Apple security certification.
- Profile and certificate review is therefore shown as a manual check in Settings.
- This starter project does not include an Apple Developer signing identity, provisioning profile, App Store Connect record, or uploaded TestFlight build.
