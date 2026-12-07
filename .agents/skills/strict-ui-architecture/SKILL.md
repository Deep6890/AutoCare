---
name: strict-ui-architecture
description: >-
  Enforces strict UI architecture, theme single-source-of-truth, shared widget
  reuse, atomic Widgets -> Layouts -> Screens composition, and
  anti-overengineering rules. Use whenever creating, modifying, or refactoring
  any UI code, widgets, layouts, themes, or screens in this project.
---

# Strict UI Architecture & Development Rules

Mandatory architectural constraints for creating, modifying, or refactoring any UI code in this project. Follow these rules strictly on every UI task.

> **Core Principle:** Reuse first. Compose second. Create only when necessary. Keep everything atomic. Follow the existing theme. Never overengineer.

If a requirement cannot be implemented within these constraints, explain the specific architectural limitation to the user before making structural changes.

---

## Project Mapping (AutoCare Flutter App)

*   **Theme (Single Source of Truth):** `app/lib/theme/` (`package:app/theme/theme.dart`)
*   **Shared Widgets:** `app/lib/shared/widgets/`
*   **Core SQLite Data Layer (UI-free):** `app/lib/core/database/` (`package:app/core/database/database.dart`)
*   **Feature Modules (Core Architecture):** `app/lib/features/<feature_name>/`
    *   `models/` — Feature data models (`DataModel`, pure Dart)
    *   `data/` — Feature `TableSchema` and SQLite repository/DAO (pure Dart + `core/database/`)
    *   `services/` — Feature business logic / services (pure Dart)
    *   `widgets/` — Feature-specific atomic widgets (only when not reusable across features)
    *   `layouts/` — Feature layouts composing shared & feature widgets
    *   `screens/` — Feature screens composing layouts
*   **Design Specification (if referenced):** `app/degine.md`

### Feature-Based & Layer Separation Rules

*   **No loose files in `features/`:** Never place screens, layouts, widgets, services, data classes, or models directly inside `app/lib/features/` or directly at `app/lib/features/<feature_name>/`. Every file must live in its proper subfolder (`models/`, `data/`, `services/`, `widgets/`, `layouts/`, `screens/`).
*   **Strict UI / Data separation:** Never import `sqflite` or `app/lib/core/database/` in `widgets/`, `layouts/`, `screens/`, or `theme/`. Never import Flutter UI (`material.dart`, `widgets.dart`, `theme/`) in `core/database/`, `models/`, `data/`, or `services/`.
*   **Coordinate with `feature-sqlite-architecture`:** When adding or modifying feature models, SQLite schemas, repositories, or services, also activate `.agents/skills/feature-sqlite-architecture/SKILL.md`.

---

## Required Development Workflow

Follow this exact sequence for every UI implementation or modification:

1.  **Inspect:** Inspect `app/lib/` (`theme/`, `shared/`, `features/`, `core/`) to understand the project structure and how components connect.
2.  **Identify:** Locate existing theme tokens, shared widgets, layouts, and screens.
3.  **Reuse:** Select and configure existing theme tokens, shared widgets, and layouts before creating anything new.
4.  **Create:** Add only genuinely missing reusable widgets or missing theme tokens.
5.  **Compose:** Combine widgets into layouts.
6.  **Integrate:** Combine layouts into the required screen.
7.  **Style:** Apply existing theme tokens consistently across all spacing, colors, typography, radii, and elevations.
8.  **Verify:** Check the implementation for duplication, hardcoded styling, architectural violations, and run the [Final Enforcement Checklist](#final-enforcement-checklist).

---

## 1. Inspect Before Implementing

Before writing or modifying any UI code:

1.  Inspect the existing project folder structure.
2.  Identify `theme/` and read all existing design tokens.
3.  Inspect `shared/` (`shared/widgets/`) and catalog all reusable widgets.
4.  Inspect existing layouts and screens to understand established patterns.
5.  Search for an existing widget before creating a new one.
6.  Understand how existing components are connected.

Never create something before checking whether it already exists. Do not introduce a new architecture or replace the existing implementation unnecessarily.

---

## 2. Theme Management — Single Source of Truth

The `theme/` folder is the **ONLY** source for application-wide visual styling:

*   Colors and color palettes
*   Typography and font styles
*   Font sizes and weights
*   Spacing and dimensions
*   Border radii
*   Shadows and elevations
*   Other shared visual properties

**Strict rules:**

*   Never manually define theme colors inside widgets or layouts.
*   Never introduce arbitrary font sizes, spacing, or dimensions when corresponding theme tokens exist.
*   Never create duplicate theme constants or another theme configuration.
*   Never override existing theme values unnecessarily.
*   If a required theme token is missing, add it to the appropriate existing file in `theme/` rather than hardcoding it in a component.

---

## 3. Shared Widgets — Reuse Before Creation

The `shared/` folder is the central location for reusable UI widgets.

Before creating any widget:

1.  Search existing shared widgets.
2.  Check whether an existing widget already provides the required functionality.
3.  Reuse and configure that widget wherever possible.
4.  Extend an existing widget only when necessary.
5.  Create a new shared widget only when no suitable existing widget exists.

Do not create duplicate buttons, cards, input fields, containers, or other common UI components. Widgets should act as thin, reusable wrappers around framework primitives, exposing consistent styling and configuration through the existing design system. Avoid unnecessary abstraction and extra layers.

---

## 4. Strict Component Composition

Enforce the hierarchy: **Widgets → Layouts → Screens**

### Level 1: Widgets
*   Smallest reusable UI building blocks with one clear responsibility.
*   Use existing shared widgets wherever possible and obtain all styling from `theme/`.
*   Do not place screen-level composition or unrelated business logic inside reusable widgets.

### Level 2: Layouts
*   Combine multiple widgets into a meaningful section.
*   Control arrangement, alignment, spacing, sizing, and composition using theme tokens.
*   Reuse existing layouts when appropriate; do not duplicate widget implementations inside layouts.

### Level 3: Screens
*   Combine layouts to construct the complete application screen.
*   Handle screen-level composition only; keep screen code clean and readable.
*   Do not implement reusable components directly inside screens, and avoid excessive UI implementation or unrelated logic in screen files.

---

## 5. Atomic Code Structure

*   **One class per file.**
*   **One primary responsibility per class.**
*   Keep files small, focused, and readable with meaningful, consistent naming.
*   Avoid unnecessary inheritance and abstraction, giant widget files, and putting multiple unrelated classes in one file.
*   Do not create additional folders or files without a clear requirement.
*   If a class takes on multiple unrelated responsibilities, split them into appropriate files.

---

## 6. Styling and Visual Consistency

1.  Understand the required visual hierarchy.
2.  Identify the required reusable widgets.
3.  Compose those widgets into layouts.
4.  Apply spacing, alignment, dimensions, and styling strictly through `theme/` tokens.
5.  Compose layouts into the final screen.
6.  Verify consistency with the existing application (no random colors, arbitrary dimensions, inconsistent radii, or new styling systems).

---

## 7. Strictly Avoid Overengineering

Do **NOT**:

*   Create widgets that are already available.
*   Create unnecessary wrapper components or additional architectural layers.
*   Add unnecessary packages or dependencies.
*   Create duplicate theme files or add excessive configuration/abstraction.
*   Refactor unrelated files or change existing working functionality without a requirement.
*   Add features that were not requested or complicate simple UI requirements with unnecessary logic.

Choose the simplest implementation that respects the existing architecture.

---

## Final Enforcement Checklist

Before finishing any UI task, verify every item:

- [ ] Existing project architecture has been preserved.
- [ ] `theme/` is the only source of styling tokens.
- [ ] No unnecessary hardcoded colors or dimensions exist.
- [ ] `shared/` widgets have been checked and reused.
- [ ] No duplicate common widgets have been introduced.
- [ ] All feature files live in `features/<feature_name>/{models,data,services,widgets,layouts,screens}/` (no loose files directly in `features/`).
- [ ] UI (`widgets/`, `layouts/`, `screens/`) is strictly separated from SQLite/data (`core/database/`, `models/`, `data/`, `services/`).
- [ ] Widgets are composed into layouts (`Widgets -> Layouts -> Screens`).
- [ ] Layouts are composed into screens.
- [ ] Each class has its own file.
- [ ] Each class has a clear, single responsibility.
- [ ] No unnecessary files, packages, or abstractions were added.
- [ ] Existing functionality has not been broken.
- [ ] Static checks pass (`flutter analyze` / relevant tests in `app/`).
