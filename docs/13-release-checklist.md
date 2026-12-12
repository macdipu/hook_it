# 13 — Release & Store Checklist

## Build
- [ ] `applicationId` final (cannot change after publishing)
- [ ] Version name/code bumped (`pubspec.yaml` `x.y.z+n`)
- [ ] Release signing key in a secure store; Play App Signing enabled
- [ ] `minSdk` / `targetSdk` meet current Play requirements
- [ ] App bundle (`flutter build appbundle --release --obfuscate --split-debug-info=build/symbols`)
- [ ] Debug symbols uploaded (Crashlytics)
- [ ] `DEBUG_TOOLS` off; no debug overlay reachable
- [ ] ProGuard/R8 rules for ads/firebase if needed
- [ ] APK/AAB size within budget

## Quality
- [ ] All replay tests green; fuzz ≥ 80% on every level
- [ ] Manual test pass (10-testing-strategy.md §7)
- [ ] 60 fps on reference mid-range device; no frame spikes on reset
- [ ] Cold start under 3 s on low-end device
- [ ] Ads: test IDs replaced with production IDs; consent form verified in EEA mode
- [ ] Offline play works fully

## Store listing
- [ ] Name availability checked; final title and short description
- [ ] 512 px icon, 1024×500 feature graphic
- [ ] 6–8 portrait screenshots (show the hook mechanic clearly in the first two)
- [ ] 15–30 s gameplay preview video
- [ ] Content rating questionnaire
- [ ] Target audience & content (if under-13 targeting is selected, Families policy and ad SDK requirements apply — decide deliberately)
- [ ] Data safety form
- [ ] Privacy policy URL
- [ ] Contains ads: yes

## Rollout
- [ ] Internal testing → closed testing (≥ the number of testers and days the Play Console currently requires for new personal accounts) → production
- [ ] Staged rollout 10% → 50% → 100% watching crash-free rate and ANRs
- [ ] Post-launch: monitor per-level drop-off dashboard in week 1
