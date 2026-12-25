# Sprig

A guest can inspect a bike-demand forecast, change its inputs and compare two locally fitted models. The M1 lesson, fonts and observations ship inside the app. The original fit remains available throughout the session.

## Run

Use Flutter **3.41.4** (stable, revision `ff37bef603`) with Dart **3.11.1**. Android and iOS are the supported targets. Install dependencies once on a connected development machine. An iOS build requires macOS and Xcode.

```sh
cd apps/mobile
flutter pub get
flutter devices
flutter run -d <device-id>
```

Open **Try the forecast**, rewind the observation clock to 09:00 and inspect either final count. Make or skip a prediction, remove both late inputs and run the variation locally. Scrub the matched observations to compare predictions for the same day. The book button opens the calculation and data source at every step.

## Calculation

[The fixture](lessons/bike/observations.csv) contains 70 synthetic days. Day zero is Monday, 1 January 2024, an illustrative calendar origin. Each observation covers 09:00–10:00. Weekend follows the seven-day cycle. Casual and registered follow the integer formulas in Section 10 of [SPRIG.md](SPRIG.md), and their sum is the target.

[The model](apps/mobile/lib/experiment.dart) fits an intercept, weekend and the selected counts using Householder QR from the pinned Dart `data` library. Days 0–55 train the model. Both results use days 56–69 in the same order. Mean absolute error uses full-precision estimates. The UI rounds to two decimals. These local teaching results are synthetic and independently unverified. This exercise has no reserved final holdout.

## Checks

Run from `apps/mobile`.

```sh
dart format --output=none --set-exit-if-changed lib test ../../packages/design/lib
flutter analyze
flutter test --reporter expanded
flutter build apk --debug
```

The model tests check the fixture row by row, the observation-time boundary, paired evaluation IDs and all four feature selections against independent least-squares reference values. The widget tests run the guest journey in both themes at 360, 390 and 768 logical pixels and exercise undo, keyboard and drag interaction, reduced motion and 200% text. To capture opening and comparison screens during the tests, set `SPRIG_SCREENSHOTS` to an output directory.

## Project map

| Location | M1 responsibility |
| --- | --- |
| `apps/mobile/lib` | Flutter entry point, lesson state, local fitting, technical drawing and theme |
| `apps/mobile/test` | Numerical and interaction regression checks |
| `apps/mobile/assets/fonts` | Bundled Fraunces, Manrope, Inter and JetBrains Mono with OFL notices |
| `apps/mobile/android`, `apps/mobile/ios` | Mobile platform projects |
| `lessons/bike` | Version-controlled synthetic data, packaged as a local Flutter asset dependency |
| `packages/design` | Botanical Paper light and dark colour pairs |

## Next acceptance test

### M1 verification

On Windows 11 with the pinned Flutter SDK, formatting and static analysis passed and all 14 automated tests passed. Opening and comparison screens were rendered and inspected in light and dark themes at all three specified widths.

The Android debug APK ran on a Pixel 5 profile with an x86-64 Android 36.1 system image. With airplane mode enabled and Wi-Fi disabled before launch, a guest rewound the clock, predicted a rise, removed both late counts and ran the variation. The comparison showed a measured increase of 5.86 rentals/hour. Physical Android and iOS devices, TalkBack and VoiceOver still require hands-on verification. The iOS target has not been compiled on macOS.

To repeat the device check, install the debug APK on an Android test device, enable airplane mode, switch Wi-Fi off and follow the lesson from a fresh launch. The clock should hide both final counts at 09:00. After the variation, the matched-row slider should change the day for both models together.

### M2 recovery

M1 holds the variation, undo history, prediction and selected observation in memory. M2 begins with process-death recovery. Change the features and enter a prediction, kill the app, reopen it and verify the exact branch revision and prediction are restored.
