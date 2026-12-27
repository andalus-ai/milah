# Milah Flutter design system

Milah uses a small token-based Material 3 design system. Keep visual decisions centralized and build screens from reusable widgets.

## Tokens

- `AppColors`: semantic brand, surface, text, outline, and status colors.
- `AppSpacing`: four-point spacing scale.
- `AppRadii`: shared component corner radii.
- `AppTheme.light`: Material 3 theme, typography, inputs, cards, chips, and buttons.

## Component conventions

- Put cross-feature primitives in `lib/shared/widgets/`.
- Put feature-specific compositions in `lib/features/<feature>/presentation/widgets/`.
- Prefer composition and constructor-injected callbacks over hidden dependencies.
- Keep widgets focused on one visual responsibility.
- Keep state and business logic in Riverpod providers/controllers, not presentation widgets.
- Use immutable regular Dart classes for domain and view-state models.

## Feature layout

```text
lib/
  core/theme/                 # design tokens and ThemeData
  features/map/presentation/  # map screen and map-specific widgets
  models/                     # plain Dart model classes
  providers/                  # Riverpod controllers/providers
  shared/widgets/             # cross-feature reusable components
```

## Adding a component

1. Check whether an existing shared widget can be composed.
2. Add reusable primitives to `shared/widgets`; keep map-only compositions inside the map feature.
3. Use tokens or ThemeData rather than hard-coded colors, spacing, and radii.
4. Inject callbacks and data through constructors.
5. Add widget tests for behavior and semantics when practical.
