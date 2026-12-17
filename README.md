# streak-kit

[![CI](https://github.com/lazy-ants/streak-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/lazy-ants/streak-kit/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

One habit-streak algorithm, three mobile-ready implementations that share a single spec and the same test cases:

| Platform | Directory | Language | Test command |
|---|---|---|---|
| iOS / macOS | [`swift/`](swift) | Swift Package | `swift test` |
| Flutter | [`dart/`](dart) | Pure Dart package | `dart test` |
| Android | [`kotlin/`](kotlin) | Pure Kotlin (JVM) module | `gradle test` |

Given completion days and a `today`, each returns the **current** streak (the run ending today, or
yesterday if today is not done yet), the **longest** streak, and `atRisk` (alive, but today is not
done yet: the moment to send a reminder). Dates are plain `YYYY-MM-DD` strings
converted with a civil-from-days algorithm, so results never depend on the device time zone or DST.
The full contract and reference cases are in [SPEC.md](SPEC.md).

```swift
let r = try Streak.compute(completions: ["2026-03-09", "2026-03-10"], today: "2026-03-10")
// StreakResult(current: 2, longest: 2)
```

```dart
computeStreak(['2026-03-09', '2026-03-10'], today: '2026-03-10');
```

```kotlin
computeStreak(listOf("2026-03-09", "2026-03-10"), today = "2026-03-10")
```

The modules contain only the domain logic. UI (SwiftUI, Flutter widgets, Compose) is intentionally
left to the host app.

## License

MIT © Lazy Ants
