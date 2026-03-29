# BASIL - Bureaucratically-Accurate Software Implemented by LLMs

A formal software engineering process using Claude Code agents following a gated model. Covers the full lifecycle from requirements engineering through implementation and release, organized into two phases with 12 gates.

## Quick Start

### Phase 1: Requirements Engineering (Gates 0-7)

```bash
# Initialize a new requirements project
./init-requirements.sh ~/projects/my-project "My Project"

# Start Claude Code in the project directory
cd ~/projects/my-project
claude

# Begin the requirements process
> Start the requirements engineering process for My Project
```

### Phase 2: Implementation (Gates 8-12)

```bash
# After requirements are complete (Gate 7 passed), add the implementation team
./init-implementation.sh ~/projects/my-project ~/projects/my-project "My Project"

# Start Claude Code
cd ~/projects/my-project
claude

# Begin implementation
> Start implementing the requirements
```

**Always invoke the orchestrator first. Never call specialist agents directly.**

## Gate Sequence

```
Phase 1: Requirements Engineering
==================================

Gate 0: Intake & Alignment
    |   Vision, scope, constraints, glossary-v0, success metrics
    v
Gate 1: Discovery Complete
    |   Stakeholder map, actors, workflows, unknowns log
    v
Gate 2: Requirements Elicited
    |   Requirements catalog, business rules, priorities
    v
Gate 3: Requirements Baseline
    |   Use cases, acceptance criteria, glossary-v1, RTM skeleton
    v
Gate 4: Models Complete
    |   Context, domain, sequence, state models
    v
Gate 5: Architecture Complete
    |   Architecture overview, ADRs, interfaces, security/ops
    v
Gate 6: Detailed Design Complete
    |   Detailed design, API specs
    v
Gate 7: Test Planning Complete
    |   Test strategy, acceptance tests, full RTM
    v

Phase 2: Implementation
========================

Gate 8: Development Readiness
    |   Slice plans, contract baseline, dev environment ready
    v
Gate 9: Slice Complete (per slice)
    |   Code implemented, tests passing, PR merged
    v
Gate 10: Integrated System Complete
    |   All slices integrated, E2E tests passing, trunk stable
    v
Gate 11: Release Readiness
    |   Deployment plan, runbooks, monitoring, security sign-off
    v
Gate 12: Post-Release Validation
        Production verified, metrics within SLOs, feedback loop
```

## Agent Teams

### Phase 1: Requirements Engineering

| Agent | Role | Primary Gates |
|-------|------|---------------|
| **orchestrator** | Process coordinator - enforces sequencing | All |
| **elicitor** | Discovery - stakeholders, actors, workflows | 0, 1, 2 |
| **analyst** | Analysis - requirements, priorities, conflicts | 2, 3 |
| **spec-writer** | Specification - use cases, acceptance criteria | 3, 6 |
| **validator** | Quality - ambiguity detection, testability | 3, 4, 6, 7 |
| **modeler** | Modeling - context, domain, sequence, state | 3, 4 |
| **architect** | Architecture - ADRs, interfaces, security/ops | 5, 6 |
| **test-strategist** | Test planning - strategy, test cases | 7 |
| **traceability** | Traceability - RTM, coverage, drift | 3, 7 |

### Phase 2: Implementation

| Agent | Role | Primary Gates |
|-------|------|---------------|
| **orchestrator** | Implementation coordinator - enforces sequencing | All |
| **builder** | Component implementer - writes code for slices | 9, 10 |
| **test-implementer** | TDD enforcer - writes tests before/with code | 9, 10 |
| **contract-schema** | API/event contract steward | 8, 9, 10 |
| **integrator** | Trunk guardian - manages merges, CI | 9, 10 |
| **refactorer** | Structure improver - maintainability | 9, 10 |
| **security-quality** | SAST-style reviewer - security checks | 9, 10, 11 |
| **performance-reliability** | NFR verifier - perf/reliability | 10, 11, 12 |
| **release-engineer** | Deployment specialist - releases | 11, 12 |
| **bug-triage** | Defect handler - bug fixes | 9, 10, 11, 12 |
| **traceability** | RTM maintainer - links code to requirements | 9, 10, 11, 12 |

## Artifact ID Conventions

| Type | Format | Example | Phase |
|------|--------|---------|-------|
| Requirement | REQ-### | REQ-001 | 1 |
| Business Rule | BR-### | BR-001 | 1 |
| Use Case | UC-### | UC-001 | 1 |
| Acceptance Criterion | AC-### | AC-001 | 1 |
| Actor | ACT-### | ACT-001 | 1 |
| Stakeholder | STK-### | STK-001 | 1 |
| Acceptance Test | AT-### | AT-001 | 1 |
| Architecture Decision | ADR-### | ADR-001 | 1 |
| Slice | SL-### | SL-001 | 2 |
| Pull Request | PR-### | PR-001 | 2 |
| Bug | BUG-### | BUG-001 | 2 |
| Hotfix | HF-### | HF-001 | 2 |

## How It Works

### Orchestrator Controls Flow

Each phase has its own orchestrator that reads `project-state.yaml` to understand current gate status, existing artifacts, blockers, and which agent should run next.

### Prerequisite Checks

Every specialist agent verifies prerequisites before working. If prerequisites fail, the agent stops and reports what's missing.

### Gate Transitions

Gates must be completed in sequence. A gate passes when all required artifacts exist, quality checks pass, and no critical blockers remain.

### Traceability

Links are maintained throughout: REQ <-> UC <-> AT <-> SL <-> Code <-> PR. Orphan detection and drift tracking ensure nothing is lost between phases.

### Phase Transition

When `init-implementation.sh` runs, it:
1. Validates the requirements project reached at least Gate 7
2. Links to the requirements artifacts
3. Installs implementation agents (replacing requirements agents)
4. Creates the implementation state file starting at Gate 8
5. Extends the RTM with implementation tracking columns

## Repository Structure

```
basil/
├── README.md                          # This file
├── init-requirements.sh               # Phase 1 initializer
├── init-implementation.sh             # Phase 2 initializer
├── requirements/                      # Phase 1 agent definitions
│   ├── agents/                        # 9 requirements agents
│   ├── schemas/artifacts.yaml         # Requirements artifact schemas
│   └── project-state.template.yaml    # Requirements state template
└── implementation/                    # Phase 2 agent definitions
    ├── agents/                        # 11 implementation agents
    ├── schemas/artifacts.yaml         # Implementation artifact schemas
    └── project-state.template.yaml    # Implementation state template
```

## Key Principles

1. **Never skip gates** - Each gate builds on the previous one
2. **Measure everything** - Success metrics and NFRs must be quantifiable
3. **Explicit unknowns** - Track assumptions, don't hide them
4. **Testable requirements** - If you can't test it, rewrite it
5. **Test-first** - No code without failing tests
6. **Small batches** - One slice per PR
7. **Trunk stability** - Green CI required for merge
8. **Continuous traceability** - Every artifact links to its source
