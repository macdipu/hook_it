# Contributing

## Branches
- `main`: always releasable; protected; CI must pass.
- Feature branches: `feat/<short-name>`, `fix/<short-name>`, `level/<levelId>`, `art/<asset>`, `chore/<task>`.

## Commits (Conventional Commits)
```
feat(rope): add retarget transition
fix(win): reset settle counter when payload leaves target
level(w1_007): add Gatekeeper with solution
art(payloads): re-render rubber ball with new rim light
docs(adr): ADR-0017 rope wrapping
chore(deps): pin flame_forge2d
```

## Pull request checklist
- [ ] `dart format .` and `flutter analyze` are clean
- [ ] `flutter test` passes, **including `test/replay`**
- [ ] New or changed levels include the JSON, `.solution.json` and a brief in `levels/briefs/`
- [ ] `dart run tool/validate_levels.dart` passes
- [ ] Physics constant changes: fuzz results before and after are in the PR description
- [ ] Docs updated; ADR added if this is an architectural decision
- [ ] Screenshots or a short video for visual changes

## Versioning
`pubspec.yaml` version `MAJOR.MINOR.PATCH+BUILD`. Bump BUILD for every Play upload. Record changes in `CHANGELOG.md`.
