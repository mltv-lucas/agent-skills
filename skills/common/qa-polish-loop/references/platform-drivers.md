# Platform Drivers (Web, Android, iOS)

Auto-detect the target platform from the repository (`package.json`, `app.json`, `ios/`, `android/`, `vite.config.*`, `next.config.*`, `playwright.config.*`, etc.) and use the corresponding driver below.

---

## 1. Web Apps (Browser / Playwright)

### Auto-Detection Signals
- `next.config.*`, `vite.config.*`, `index.html`, `playwright.config.*`, `angular.json`, `nuxt.config.*`

### Driver Priority
1. **Built-in Browser Tool** (if available in the host agent): navigate, click, type, inspect console errors, capture full-page & viewport screenshots.
2. **Playwright** (`npx playwright` / Node script): ideal for deterministic multi-viewport + light/dark mode capture.

### Key Checks & Commands
- **Capture BOTH viewports** when responsive:
  - Desktop: `1440×900`
  - Mobile: `390×844` (iPhone-sized)
- **Test Light & Dark Mode**:
  - Playwright: `browser.newContext({ colorScheme: 'dark', viewport: { width: 1440, height: 900 } })`
  - Also test the in-app theme toggle if one exists.
- **Check Console & Network Errors**:
  - Fail/file a `P1-Bug` ticket on uncaught page errors (`pageerror`), console errors, or unexpected `4xx/5xx` API responses during normal user flows.
- **Screenshot Best Practices**:
  - Wait for network idle + loading spinners to settle before snapping.
  - Capture full-page screenshots for scrollable pages (`fullPage: true`) AND viewport screenshots for sticky headers/drawers/modals.

---

## 2. Android Emulator (React Native / Expo / Flutter / Native Android)

### Auto-Detection Signals
- `android/`, `app.json` (Expo), `pubspec.yaml` (Flutter), `build.gradle*`

### Reliable Automation Recipe (`adb`)
Android Emulator is the most reliable headless E2E driver on macOS/Linux because `adb` + `uiautomator` require no OS Accessibility permissions.

1. **Check / Boot Emulator**:
   ```bash
   adb devices
   # If none booted:
   emulator -list-avds
   emulator -avd <AVD_NAME> -no-window -no-audio -no-boot-anim
   adb wait-for-device
   ```
2. **Port Forwarding (for Metro / local dev servers)**:
   ```bash
   adb reverse tcp:8081 tcp:8081
   ```
3. **Inspect Live UI Hierarchy (find exact tap coordinates / text)**:
   ```bash
   adb exec-out uiautomator dump /dev/tty
   ```
4. **Interact as a Real User**:
   ```bash
   adb shell input tap <x> <y>
   adb shell input swipe <x1> <y1> <x2> <y2> 300
   adb shell input text "<ascii-text>"
   # For Unicode / CJK text when needed, prefer UI selection, clipboard/broadcast, or test hooks
   adb shell input keyevent KEYCODE_BACK
   ```
5. **Simulate Real-World Conditions**:
   - **GPS location** (note `geo fix` takes `<longitude> <latitude>` order!):
     ```bash
     adb emu geo fix <lon> <lat>
     ```
   - **Dark / Light system theme**:
     ```bash
     adb shell cmd uimode night yes   # dark
     adb shell cmd uimode night no    # light
     ```
   - **Screenshot & Video**:
     ```bash
     adb exec-out screencap -p > screenshots/r1-step.png
     adb shell screenrecord --time-limit 30 /sdcard/qa.mp4 && adb pull /sdcard/qa.mp4 screenshots/
     ```
6. **Check Crash / Runtime Logs**:
   ```bash
   adb logcat -d -s ReactNativeJS:E AndroidRuntime:E
   ```

---

## 3. iOS Simulator (React Native / Expo / Flutter / Native iOS)

### Auto-Detection Signals
- `ios/`, `*.xcodeproj`, `*.xcworkspace`, `Podfile`, `app.json` (Expo)

### Key Commands (`xcrun simctl`)
1. **Boot & Launch**:
   ```bash
   xcrun simctl list devices booted
   xcrun simctl boot "<DEVICE_NAME_OR_UUID>"
   xcrun simctl launch booted <BUNDLE_ID>
   ```
2. **Capture Screenshot & Video**:
   ```bash
   xcrun simctl io booted screenshot screenshots/r1-step.png
   xcrun simctl io booted recordVideo --codec=h264 screenshots/r1-flow.mp4
   ```
3. **Simulate Real-World Conditions**:
   - **GPS location** (`<lat>,<lon>` order!):
     ```bash
     xcrun simctl location booted set <lat>,<lon>
     ```
   - **Dark / Light system theme**:
     ```bash
     xcrun simctl ui booted appearance dark
     xcrun simctl ui booted appearance light
     ```
   - **Open Deep Link**:
     ```bash
     xcrun simctl openurl booted "<scheme>://..."
     ```
4. **UI Tap Automation Note**:
   - Use **Maestro**, **Detox**, **XCUITest**, or `idb` if installed.
   - Avoid macOS `System Events` AppleScript clicks if Accessibility permission is unavailable (`-1743`). For cross-platform React Native / Flutter apps, you can automate full interaction loops on Android Emulator and still capture iOS Simulator screenshots to verify iOS-specific layout, safe areas, and status bar legibility.

---

## 4. Cleanup Discipline

- Never leave orphaned headless emulators, dev servers, or `screenrecord` processes running after the QA loop completes unless the user already had them running beforehand.
- Record pre-existing running processes during Step 0 so you only tear down processes you started.
