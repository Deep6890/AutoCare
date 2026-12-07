# AutoCare Workspace Rules

When creating, modifying, or refactoring any UI code (`app/lib/theme/`, `app/lib/shared/`, `app/lib/features/*/widgets/`, `layouts/`, `screens/`), **activate and follow the `strict-ui-architecture` skill** at `.agents/skills/strict-ui-architecture/SKILL.md`.

When creating, modifying, or registering any SQLite data models, schemas, repositories, or feature services (`app/lib/core/database/`, `app/lib/features/*/models/`, `data/`, `services/`), **activate and follow the `feature-sqlite-architecture` skill** at `.agents/skills/feature-sqlite-architecture/SKILL.md`.

Key invariants:
- **Inspect first:** Check `app/lib/theme/`, `app/lib/shared/widgets/`, `app/lib/core/database/`, and `app/lib/features/` before creating anything.
- **Theme single source of truth:** All visual tokens must come from `app/lib/theme/` (`package:app/theme/theme.dart`).
- **Feature-based structure:** Place feature code strictly inside `app/lib/features/<feature_name>/{models,data,services,widgets,layouts,screens}/` — never place files directly in `features/` or at a feature root.
- **UI / Data separation:** Keep SQLite/data (`core/database/`, `models/`, `data/`, `services/`) completely separated from UI (`theme/`, `shared/widgets/`, `widgets/`, `layouts/`, `screens/`).
- **No assumed schemas:** Never invent SQLite tables or data models until specified.
- **Reuse & compose:** Reuse `shared/widgets/` first; follow `Widgets → Layouts → Screens` and one class per file.
- **Design spec:** Refer to `app/degine.md` when implementing the AutoCare mobile screens.
