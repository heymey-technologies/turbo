# Module: `engagement`

Learner engagement: notification planner and templates, personal profile signals, next best action, milestones and surprise bonus.

| | |
|---|---|
| Build week (blueprint §43) | 5 |
| Coverage target (§44) | 90% |
| Founder approval on every change | No (normal review) |

## Owns (tables, in `packages/db/prisma/schema/engagement.prisma`)
- NotifyTemplate
- EngagementProfile
- Milestone

## Responsibilities
- pick at most one meaningful nudge per learner per day from real state
- next best action with reasons
- milestones and bounded Points surprise bonus (never Sparks)

## May depend on (public `index.ts` only)
Nothing. This module is a leaf.

## Publishes domain events
None yet.

## Layout
```
engagement/
├─ index.ts          PUBLIC API. The only file other modules / apps may import.
├─ module.json       Boundary metadata (read by dependency-cruiser in CI). Change via an ADR.
├─ domain/           Entities, value objects, pure rules. No I/O, no framework, no Prisma.
├─ application/      Use cases. Orchestrate domain + ports. One file per use case.
└─ infrastructure/   Port adapters (Prisma repositories, Valkey, queues). Only place that touches @heymey/db.
```

## AIDLC
Unit of work: see `aidlc/inception/units.md`. Design artefacts for this module live in
`aidlc/construction/units/engagement/` (domain-model.md, logical-design.md) once its first bolt starts.
