---
name: hexagon-testable-architecture
description: Apply hexagonal (ports & adapters) architecture for testable frontend React components and backend services. Frontend hexagons isolate via props/imports with Cypress testing. Backend hexagons use gRPC ports with Greyhound consumers outside hexagon boundaries. Use when designing testable components, implementing services, or when the user mentions hexagonal architecture, ports and adapters, testability, or clean architecture.
---

# Hexagonal (Ports & Adapters) Architecture

## Overview

**Hexagonal Architecture** places business logic at the center, isolated from external dependencies through **ports** (interfaces) and **adapters** (implementations). This repo uses distinct patterns for frontend and backend.

### Main Benefit

**Replace slow, expensive E2E tests with fast in-memory integration tests while maintaining high production confidence.**

This is what makes the repo's target test balance — the **rhombus** — achievable at all: a wide
middle band of in-memory integration tests is only possible when every external dependency sits
behind a port a test can replace. Hexagonal architecture is therefore the **preferred structure for
new code** here, and "this behaviour cannot be tested in memory" is a design finding before it is a
testing problem. See
the profile's test-style section (`.agents/profile/tooling.md` § _Test style_).

By injecting test doubles (in-memory implementations) instead of real databases, APIs, and external services, you can:

- Run full integration tests in milliseconds instead of minutes
- Test complex business logic with 100% reliability (no flaky tests)
- Get production-level confidence without production infrastructure
- Run thousands of test scenarios in the time it takes to run one E2E test

### Core Principle

Business logic should not depend on frameworks, databases, or external services. It defines contracts (ports) that external systems adapt to.

## Branches

Read and run the one reference that matches the work; read two when the work crosses both.

| When                                                                                                                                                               | Read and run                                                                                                                                           |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Designing or testing a React component: props as ports, import stubbing, Cypress component tests                                                                   | `.agents/skills/hexagon-testable-architecture/references/frontend.md` § _Frontend Hexagons (React Components)_                                         |
| Designing a service: primary and secondary ports, backend adapters, external Greyhound consumers, internal Greyhound topics, backend testing strategy              | `.agents/skills/hexagon-testable-architecture/references/backend.md` § _Backend Hexagons (Services)_                                                   |
| Events between the deep packages of one service (in process): event port, listeners, delivery, event or port call                                                  | `.agents/skills/deep-modules/references/domain-events.md` § _What a domain event is_                                                                   |
| Choosing between stubs, mocks and fakes for a port                                                                                                                 | `.agents/skills/hexagon-testable-architecture/references/test-doubles.md` § _Test Doubles (Stubs, Mocks, Fakes)_                                       |
| Laying out directories for a hexagon                                                                                                                               | `.agents/skills/hexagon-testable-architecture/references/file-structure.md` § _File Structure_                                                         |
| Reviewing a design for common mistakes (logic in consumers, production adapters in components, real Greyhound for internal topics, leaking implementation details) | `.agents/skills/hexagon-testable-architecture/references/pitfalls.md` § _Common Pitfalls_                                                              |
| Needing the case for hexagonal architecture over layered, or the E2E vs integration testing ROI                                                                    | `.agents/skills/hexagon-testable-architecture/references/theory.md` § _Theoretical Foundation_                                                         |
| Writing a service client, HTTP client, repository or event publisher                                                                                               | `.agents/skills/hexagon-testable-architecture/references/patterns-clients-and-data.md` § _Advanced Patterns_                                           |
| Writing an internal job coordinator (internal Greyhound topics)                                                                                                    | `.agents/skills/hexagon-testable-architecture/references/patterns-coordinator.md` § _5. Internal Job Coordinator Pattern (Internal Greyhound Topics)_  |
| Wiring service-to-service communication                                                                                                                            | `.agents/skills/hexagon-testable-architecture/references/patterns-service-communication.md` § _6. Service-to-Service Communication_                    |
| Following a complete use case, with its in-memory tests                                                                                                            | `.agents/skills/hexagon-testable-architecture/references/complex-example.md` § _Complex Business Logic Example_                                        |
| Reviewing tests for anti-patterns (adapters under test, real dependencies, partial mocking, no side-effect assertions)                                             | `.agents/skills/hexagon-testable-architecture/references/anti-patterns.md` § _Testing Anti-Patterns_                                                   |
| Choosing a dependency-injection strategy, or migrating existing code to a hexagon                                                                                  | `.agents/skills/hexagon-testable-architecture/references/di-and-migration.md` § _Dependency Injection Strategies_, § _Migration Strategy_, § _Summary_ |

## Checklist

When implementing hexagonal architecture:

### Frontend

- [ ] Component receives dependencies via props
- [ ] No direct imports of production adapters
- [ ] Cypress component tests use stubbed props
- [ ] Business logic separated from React lifecycle

### Backend

- [ ] Services define clear port interfaces
- [ ] External Greyhound consumers are one-liners calling service ports
- [ ] Internal Greyhound topics use coordinator pattern (inside hexagon)
- [ ] Facts between the service's own deep packages are in-process domain events, not Greyhound (`deep-modules`)
- [ ] Service clients, fetch, and Greyhound producers are adapters
- [ ] Business logic in services, not consumers
- [ ] Tests use in-memory/mock implementations

### Testing

- [ ] Test doubles (stubs, mocks, fakes) implement port interfaces
- [ ] No real databases, APIs, or external services in tests
- [ ] Integration tests run in <1 second (not minutes like E2E)
- [ ] Tests are deterministic and reliable (not flaky)
- [ ] High production confidence without real infrastructure
