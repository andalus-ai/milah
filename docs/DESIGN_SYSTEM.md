# Milah Flutter design system

Milah uses a token-based Material 3 design system. Keep visual decisions centralized and compose screens from small reusable widgets.

## Tokens
- `AppColors`: semantic brand, surface, text, outline, and status colors.
- `AppSpacing`: four-point spacing scale.
- `AppRadii`: shared component corner radii.
- `AppTheme.light`: Material 3 typography, inputs, cards, chips, and buttons.

## Component conventions
- Cross-feature primitives live in `lib/shared/widgets/`.
- Feature-specific compositions live in `lib/features/<feature>/presentation/widgets/`.
- Prefer composition and constructor-injected callbacks over hidden dependencies.
- Keep widgets focused on one visual responsibility.
- Keep state and business logic in Riverpod providers/controllers.
- Use immutable regular Dart classes for domain and view-state models.

## Structure
```text
lib/
  core/theme/                 # design tokens and ThemeData
  features/map/presentation/  # map screen and map-specific widgets
  models/                     # plain Dart model classes
  providers/                  # Riverpod controllers/providers
  shared/widgets/             # cross-feature reusable components
```

Use existing tokens and ThemeData before introducing one-off styling. Add widget tests for behavior and semantics when practical.
