# Contributing

## Validate the workspace

Run these commands from the repository root before opening a pull request:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Each package is also analyzed independently in GitHub Actions. This catches
missing package-local dependencies that can be hidden by the root application's
dependency graph.

## Package boundaries

- `milah_core` contains SDK-neutral domain models and contracts. Do not add
  Flutter map-renderer SDKs, HTTP clients, or provider-specific payloads here.
- Backend adapters implement core backend contracts and own network protocols.
- Renderer adapters implement core renderer contracts and own map SDK widgets.
- `milah_design_system` owns reusable presentation primitives and theme tokens.
- The root application is the composition root: it chooses adapters, configures
  endpoints, and wires Riverpod providers and feature screens.

A backend choice must not force a renderer choice, and a renderer choice must
not force a backend choice. Keep provider credentials and deployment-specific
URLs in app configuration, never in reusable package defaults.
