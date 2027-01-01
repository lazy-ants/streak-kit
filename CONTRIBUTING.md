# Contributing

Bug reports and focused pull requests are welcome.

## Layout

The library is implemented three times, once per language, and all three follow `SPEC.md`:

- `swift/`: tested with `swift test` from the repository root, where `Package.swift` has to be.
- `dart/`: checked with `dart pub get`, `dart analyze` and `dart test`.
- `kotlin/`: tested with `gradle test`.

CI runs each of these on every push and pull request; run the one for the language you touched
before you open a pull request.

## Guidelines

- `SPEC.md` is the source of truth. A behaviour change updates the spec first, then all three
  implementations, each with tests, so the ports never drift apart.
- Please do not add dependencies.
- Keep commits focused, with a short imperative subject in the `type(scope): summary` style.
- Security issues: do not open a public issue; use GitHub's private vulnerability reporting
  on the repository.
