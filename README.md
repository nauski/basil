# BASIL - Bureaucratically-Accurate Software Implemented by LLMs

## Requirements Engineering Agent Team

A formal software engineering process using Claude Code agents following a gated waterfall model. This system enforces phase gates to eliminate ambiguity early in the development lifecycle.

## Quick Start

**Always invoke the orchestrator first. Never call specialist agents directly.**

```
"Start a new requirements engineering project for [your project description]"
```

The orchestrator will:
1. Create the project state file
2. Set up the directory structure
3. Guide you through each gate in sequence
4. Invoke specialist agents as needed

## Agent Team

| Agent | Role | Primary Gates |
|-------|------|---------------|
| **orchestrator** | Process coordinator - enforces sequencing | All |
| **elicitor** | Discovery - stakeholders, actors, workflows | 0, 1, 2 |
| **analyst** | Analysis - requirements, priorities, conflicts | 2, 3 |
| **spec-writer** | Specification - use cases, acceptance criteria | 3, 6 |
| **validator** | Quality - ambiguity detection, testability | 3, 4, 6, 7 |
| **modeler** | Modeling - context, domain, sequence, state | 3, 4 |
| **architect** | Architecture - ADRs, interfaces, security/ops | 5, 6 |
| **test-strategist** | Test planning - strategy, test cases | 7, 9 |
| **traceability** | Traceability - RTM, coverage, drift | 3, 7, 9, 11 |

## Gate Sequence

```
Gate 0: Intake & Alignment
    │   └─ Vision, scope, constraints, glossary-v0, success metrics
    ▼
Gate 1: Discovery Complete
    │   └─ Stakeholder map, actors, workflows, unknowns log
    ▼
Gate 2: Requirements Elicited
    │   └─ Requirements catalog, business rules, priorities
    ▼
Gate 3: Requirements Baseline
    │   └─ Use cases, acceptance criteria, glossary-v1, RTM skeleton
    ▼
Gate 4: Models Complete
    │   └─ Context, domain, sequence, state models
    ▼
Gate 5: Architecture Complete
    │   └─ Architecture overview, ADRs, interfaces, security/ops
    ▼
Gate 6: Detailed Design Complete
    │   └─ Detailed design, API specs
    ▼
Gate 7: Test Planning Complete
    │   └─ Test strategy, acceptance tests, full RTM
    ▼
Gate 9: Test Readiness Review
    │   └─ Coverage report, readiness snapshot
    ▼
Gate 11: Release Readiness
        └─ Final RTM, drift report, release snapshot
```

## Directory Structure

```
project/
├── project-state.yaml          # Orchestrator maintains this
├── docs/
│   ├── gate-0-intake/
│   │   ├── vision.md
│   │   ├── scope.md
│   │   ├── constraints.md
│   │   ├── glossary-v0.md
│   │   └── success-metrics.md
│   ├── gate-1-discovery/
│   │   ├── stakeholder-map.md
│   │   ├── actors.md
│   │   ├── workflows.md
│   │   └── unknowns-log.md
│   ├── gate-2-requirements/
│   │   ├── requirements-catalog.md
│   │   ├── business-rules.md
│   │   ├── priorities.md
│   │   └── data-requirements.md
│   ├── gate-3-baseline/
│   │   ├── use-cases/
│   │   ├── acceptance-criteria.md
│   │   ├── glossary-v1.md
│   │   └── validation-report.md
│   ├── gate-4-models/
│   │   ├── context-diagram.md
│   │   ├── domain-model.md
│   │   ├── sequences/
│   │   ├── state-machines/
│   │   ├── model-findings.md
│   │   └── validation-report.md
│   ├── gate-5-architecture/
│   │   ├── architecture-overview.md
│   │   ├── adrs/
│   │   ├── interfaces.md
│   │   ├── security-design.md
│   │   ├── ops-design.md
│   │   └── risks.md
│   ├── gate-6-design/
│   │   ├── detailed-design.md
│   │   ├── interfaces/
│   │   └── validation-report.md
│   └── gate-7-test/
│       ├── test-strategy.md
│       ├── acceptance-tests/
│       ├── environment-plan.md
│       └── validation-report.md
├── traceability/
│   ├── rtm.yaml
│   ├── orphan-report.md
│   ├── coverage-report.md
│   ├── drift-report.md
│   └── readiness-snapshot.md
└── schemas/
    └── artifacts.yaml
```

## Artifact ID Conventions

| Type | Format | Example |
|------|--------|---------|
| Requirement | REQ-### | REQ-001 |
| Business Rule | BR-### | BR-001 |
| Use Case | UC-### | UC-001 |
| Acceptance Criterion | AC-### | AC-001 |
| Acceptance Test | AT-### | AT-001 |
| Architecture Decision | ADR-### | ADR-001 |
| Actor | ACT-### | ACT-001 |
| Stakeholder | STK-### | STK-001 |

## How It Works

### 1. Orchestrator Controls Flow

The orchestrator reads `project-state.yaml` to understand:
- Current gate number
- Which artifacts exist
- What's blocking progress
- Which agent should run next

### 2. Prerequisite Checks

Every specialist agent verifies prerequisites before working:
- Required input artifacts must exist
- Previous gate must be passed
- If prerequisites fail, the agent stops and reports what's missing

### 3. Output Verification

Every specialist agent verifies outputs before completing:
- All required artifacts created at correct paths
- IDs follow naming conventions
- Quality checks pass
- `project-state.yaml` updated

### 4. Validation Gates

The validator agent challenges artifacts at key gates:
- Gate 3: Requirements baseline
- Gate 4: Models
- Gate 6: Detailed design
- Gate 7: Test planning

Critical issues block gate passage until resolved.

### 5. Traceability

The traceability agent maintains links throughout:
- REQ ↔ UC ↔ AT mappings
- Design element references
- Orphan detection
- Coverage tracking

## Usage Examples

### Starting a New Project

```
"I want to build a customer portal for order tracking.
Start the requirements engineering process."
```

### Checking Current Status

```
"What's the current gate status?"
"What's blocking us from passing Gate 3?"
```

### Resuming Work

```
"Continue with the requirements engineering process."
"We finished the stakeholder interviews, process the discovery findings."
```

### Requesting Validation

```
"Validate the requirements baseline before we proceed."
"Check the use cases for ambiguity."
```

## Key Principles

1. **Never skip gates** - Each gate builds on the previous one
2. **Measure everything** - Success metrics and NFRs must be quantifiable
3. **Explicit unknowns** - Track assumptions, don't hide them
4. **Testable requirements** - If you can't test it, rewrite it
5. **Single source of truth** - Glossary prevents terminology drift
6. **Continuous traceability** - Every artifact links to its source

## Files Reference

| File | Purpose |
|------|---------|
| `project-state.yaml` | Current process state (orchestrator maintains) |
| `project-state.template.yaml` | Template for new projects |
| `schemas/artifacts.yaml` | Schema definitions for all artifact types |
| `agents/ORCHESTRATOR.md` | Orchestrator agent definition |
| `agents/ELICITOR.md` | Elicitor agent definition |
| `agents/ANALYST.md` | Analyst agent definition |
| `agents/SPEC-WRITER.md` | Spec writer agent definition |
| `agents/VALIDATOR.md` | Validator agent definition |
| `agents/MODELER.md` | Modeler agent definition |
| `agents/ARCHITECT.md` | Architect agent definition |
| `agents/TEST-STRATEGIST.md` | Test strategist agent definition |
| `agents/TRACEABILITY.md` | Traceability agent definition |
