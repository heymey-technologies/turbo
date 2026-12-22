## Traceability
`§__ → INT-___-S__ → U-_____ → BOLT-____`

**Risk tier:** T0 / T1 / T2   ·   **Bolt file:** `aidlc/construction/bolts/BOLT-____-*.md`

## What changed

## Evidence
- `pnpm verify`:
- Flutter (`flutter analyze`, tests, goldens):
- Coverage of touched modules:
- Screenshots / recording (UI work):

## Definition of done (CLAUDE.md section 10)
- [ ] Contract updated and Dart client regenerated
- [ ] Failing tests written first, then passing
- [ ] `pnpm verify` green
- [ ] `pnpm firewall:check` green
- [ ] Coverage at least 90% for money, economy and games code, at least 80% elsewhere
- [ ] Golden tests for new screens
- [ ] Security and compliance review notes in this PR
- [ ] Deployed to staging and smoke-tested
- [ ] Short screen recording attached (UI work)
- [ ] `aidlc/status` updated

## Reviews
- [ ] qa  ·  T2 only: [ ] security  [ ] compliance  [ ] founder
