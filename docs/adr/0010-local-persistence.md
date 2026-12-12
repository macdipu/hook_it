# ADR-0010: Local persistence via a repository over SharedPreferences

- **Status:** Accepted
- **Date:** 2026-12-12

## Context
The MVP stores level results, coins, owned cosmetics, the loadout and settings, all under 50 KB with no relational queries. Cloud save is post-MVP.

## Decision
- `ProgressRepository`, `SettingsRepository` and `WalletRepository` interfaces.
- Implementation: one JSON blob per repository in `SharedPreferences`, with a `schemaVersion` and migrations.
- Corrupted data gets backed up and reset rather than crashing the app.

## Consequences
- ✅ Simple and fast; no native database setup.
- ✅ Can be swapped later for Drift or cloud sync without touching features.
- ⚠️ Full rewrite on each save. That's fine at this size.
- ⚠️ No transactional coin spending across repositories. Spending coins and granting the item happen in one repository method that writes once.

## Alternatives considered
| Option | Why not |
|---|---|
| Drift / SQLite | Overkill for MVP data |
| Hive | Extra dependency for no real benefit here |
| Cloud-first | Needs a backend and accounts; post-MVP |
