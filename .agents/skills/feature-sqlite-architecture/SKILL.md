---
name: feature-sqlite-architecture
description: >-
  Enforces feature-based SQLite data architecture, atomic file separation,
  UI/data decoupling, and strict non-assumption of unrequested schemas. Use
  whenever creating, modifying, or registering data models, SQLite table
  schemas, repositories, database configuration, or feature services.
---

# Feature-Based SQLite & Service Architecture

Mandatory rules for all local SQLite persistence, data models, schemas, repositories, and feature services in the AutoCare project.

> **Core Principle:** Never assume unrequested tables or models. Keep data strictly separated from UI. Organize everything by feature inside dedicated atomic subfolders.

---

## Architecture Layout

### 1. Core Database Infrastructure (`app/lib/core/database/`)
Shared, feature-agnostic SQLite infrastructure:
*   `database_config.dart` (`DatabaseConfig`) — Database filename, version, connection flags.
*   `data_model.dart` (`DataModel`) — Minimal `toMap()` contract for persisted models.
*   `table_schema.dart` (`TableSchema`) — Base contract for feature-owned table DDL, indexes, and version upgrades.
*   `database_schema.dart` (`DatabaseSchema`) — Central registry (`tables`) executing `createAll` and `upgradeAll`.
*   `database_connection.dart` (`DatabaseConnection`) — Singleton SQLite connection lifecycle (`database`, `close()`, `PRAGMA foreign_keys = ON`).
*   `database.dart` — Barrel export for `package:app/core/database/database.dart`.

### 2. Feature Module Structure (`app/lib/features/<feature_name>/`)
When a feature is added (especially across multiple models), place every file strictly inside its designated subfolder:

*   `models/` — Immutable feature model classes implementing `DataModel` (`toMap()`, `fromMap()` factory, `copyWith()` if needed).
*   `data/` — Feature `<feature>_schema.dart` (extending `TableSchema`) and `<feature>_repository.dart` (SQLite CRUD using `DatabaseConnection`).
*   `services/` — Feature business logic / orchestration consuming `data/` repositories (never raw SQL in services or UI).
*   `widgets/` — Feature-specific UI widgets (follow `strict-ui-architecture`).
*   `layouts/` — Feature layouts (follow `strict-ui-architecture`).
*   `screens/` — Feature screens (follow `strict-ui-architecture`).

---

## Mandatory Rules

1.  **Never assume schemas or models:** Do not invent tables, columns, or domain models until the user provides the exact specification.
2.  **Never place files loosely:** Never put `.dart` files directly in `app/lib/features/` or directly in `app/lib/features/<feature_name>/` without using the proper subfolder (`models/`, `data/`, `services/`, `widgets/`, `layouts/`, `screens/`).
3.  **Strict UI / Data separation:**
    *   `core/database/`, `models/`, `data/`, and `services/` must **never** import `package:flutter/material.dart`, `package:flutter/widgets.dart`, or `app/lib/theme/`.
    *   `widgets/`, `layouts/`, and `screens/` must **never** import `package:sqflite/sqflite.dart` or `app/lib/core/database/`, or write SQL queries.
4.  **Atomic files:** One class per file, one clear responsibility per class.
5.  **Schema registration:** Every new feature `TableSchema` must be registered in `DatabaseSchema.tables` in `app/lib/core/database/database_schema.dart`, and any schema change on an existing database must increment `DatabaseConfig.databaseVersion` and implement `onUpgrade`.
6.  **No overengineering:** Keep repositories and services thin and direct over `sqflite`; do not add unrequested ORMs, code generators, or unnecessary abstraction layers.

---

## Workflow When Adding a New Feature Model & Table

1.  **Inspect:** Check `app/lib/core/database/` and existing `app/lib/features/` folders to reuse conventions and avoid duplicate models/tables.
2.  **Define Model:** Create `app/lib/features/<feature>/models/<entity>.dart` implementing `DataModel` based strictly on user-provided fields.
3.  **Define Schema:** Create `app/lib/features/<feature>/data/<entity>_schema.dart` extending `TableSchema`.
4.  **Register Schema:** Add the schema instance to `DatabaseSchema.tables` in `app/lib/core/database/database_schema.dart`.
5.  **Create Repository:** Create `app/lib/features/<feature>/data/<entity>_repository.dart` using `DatabaseConnection.instance.database`.
6.  **Create Service:** Create `app/lib/features/<feature>/services/<feature>_service.dart` delegating persistence to the repository.
7.  **Verify:** Ensure zero UI imports in data/service files, one class per file, and `flutter analyze` passes.
