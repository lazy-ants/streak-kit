# streak-kit

[![CI](https://github.com/lazy-ants/streak-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/lazy-ants/streak-kit/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

One habit-streak algorithm, three mobile-ready implementations that share a single spec and the same test cases:

| Platform | Directory | Language | Test command |
|---|---|---|---|
| iOS / macOS | [`swift/`](swift) | Swift Package | `swift test` (in the root) |
| Flutter | [`dart/`](dart) | Pure Dart package | `dart test` |
| Android | [`kotlin/`](kotlin) | Pure Kotlin (JVM) module | `gradle test` |

Given completion days and a `today`, each returns the **current** streak (the run ending today, or
yesterday if today is not done yet), the **longest** streak, and `atRisk` (alive, but today is not
done yet: the moment to send a reminder). Dates are plain `YYYY-MM-DD` strings
converted with a civil-from-days algorithm, so results never depend on the device time zone or DST.
The full contract and reference cases are in [SPEC.md](SPEC.md).

```swift
let r = try Streak.compute(completions: ["2026-03-09", "2026-03-10"], today: "2026-03-10")
// StreakResult(current: 2, longest: 2, atRisk: false)
```

```dart
computeStreak(['2026-03-09', '2026-03-10'], today: '2026-03-10');
```

```kotlin
computeStreak(listOf("2026-03-09", "2026-03-10"), today = "2026-03-10")
```

### Install

Nothing is published to a package registry; each platform takes the code from this repository.

Swift, in `Package.swift` or in Xcode under *Add Package Dependencies*:

```swift
.package(url: "https://github.com/lazy-ants/streak-kit.git", from: "0.2.0")
```

Flutter and Dart, in `pubspec.yaml`:

```yaml
dependencies:
  streak_kit:
    git:
      url: https://github.com/lazy-ants/streak-kit.git
      path: dart
      ref: v0.2.0
```

Android: copy [`Streak.kt`](kotlin/src/main/kotlin/dev/lazyants/streakkit/Streak.kt) into your
project. It is one file without dependencies.

### Getting `today`

Use `isoDay` rather than a localised formatter. A device set to the Buddhist calendar formats 2026 as
2569, and one with Arabic numerals produces digits that are not ASCII: the streak then drops to 0 or
the date is rejected.

```swift
Streak.isoDay(Date())                  // device time zone; pass `in:` for another
```

```dart
isoDay(DateTime.now());
```

```kotlin
isoDay(System.currentTimeMillis())     // device time zone; pass `timeZone` for another
```

Store the day string at the moment of completion. Converting an old timestamp later, in another time
zone, can move it to a different day.

The modules contain only the domain logic. UI (SwiftUI, Flutter widgets, Compose) is intentionally
left to the host app.

## License

MIT © Lazy Ants
