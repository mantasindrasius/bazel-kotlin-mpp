---
name: deep-modules
description: >-
  Deep modules — a small interface over a large implementation (Ousterhout; Matt Pocock's codebase-design) — where each deep module is its own workspace package: an explicit interface (`__all__`, an index), declared dependencies that reach other deep packages only through their interfaces or contract packages, and a boundary test. Covers how packages nest inside hexagons (each deep package is a sub-hexagon; the app or server that wires them holds the composition root), and how deep packages fire domain events that other packages hook into (event port, listeners attached by the composition root, async delivery after commit). Use when drawing a package boundary or interface, judging whether a layer is deep, shallow or a pass-through, moving a directory module toward its own package, deciding between an event and a port call, mapping packages to the API services and handlers that expose them, or writing a deep package's README badge and its API section.
---

# Deep modules

A **deep** module gives its callers much more than its interface costs them. A **shallow** module
costs about as much to learn as it gives. A **pass-through** gives nothing: it forwards its
parameters to one other function. Every boundary decision in this skill is a judgement of depth.

**Here, a deep module is a separate workspace package**: the unit you can name, depend on, test at
its boundary and extract. A class or a directory can be deep in Ousterhout's sense, and depth still
guides its design, but it is an internal module of its package, not a deep module.

For ports, adapters, test doubles and events between services, the authority is the
[`hexagon-testable-architecture`](../hexagon-testable-architecture/SKILL.md) skill. This skill
adds depth, the package boundary, in-process domain events, and how the two nest. It is the same for
every language and codebase. A codebase that is moving toward deep modules keeps its own map and
rules in its migration plan (`docs/<area>/migrations/`).

## Vocabulary

| Word                 | Means here                                                                                                                                                                                                           |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Deep module**      | a workspace package that meets the five criteria of § _The README — badge and API section_                                                                                                                           |
| **Interface**        | everything a caller must know: types, invariants, order of calls, errors, configuration, performance, and the events it fires. In code, the package's `__all__` (Python) or its index and `exports` map (TypeScript) |
| **Internal module**  | a class, file or directory inside a package. Only its own package reaches it                                                                                                                                         |
| **Candidate**        | a directory module inside a larger package, with its own interface and boundary guard: on its way to a package, not a deep module yet                                                                                |
| **Contract package** | vocabulary, port types and event types that several packages share, with no behaviour of its own                                                                                                                     |
| **Wiring package**   | the app or server: configuration, composition root, transport edge, and no domain rule                                                                                                                               |
| **Depth**            | leverage per unit of interface. A property of the interface, not of the line count                                                                                                                                   |
| **Seam**             | a place where behaviour can change without editing the code at that place (Feathers) — in practice, a port                                                                                                           |
| **Port**             | an interface that the package owns: **primary** (driving) or **secondary** (driven — its event port included)                                                                                                        |
| **Adapter**          | an implementation of a port: production, in-memory, or another package's interface                                                                                                                                   |
| **Domain event**     | a past-tense fact the package owns, fired after its state change is committed                                                                                                                                        |

## Rules

1. **Depth is a property of the interface.** Make the interface smaller before you make the
   implementation smaller. Count what a caller must know, not the methods: one method that needs
   a call order and three flags is wider than four independent methods.
2. **The deletion test.** Delete the package in your head. If its complexity spreads into its
   callers, it is deep and earns its place. If the complexity disappears, it was a pass-through:
   delete it for real.
3. **The interface is the test surface.** Tests call the interface, with in-memory adapters on its
   secondary ports, and assert what it returns, the state it leaves and the events it fires.
   Interface tests **replace** unit tests of internals; they are not a second layer. This is the
   middle band of the repo's rhombus the profile's test-style section (`.agents/profile/tooling.md` § _Test style_).
4. **Two adapters make a real seam.** A port with one adapter is a hypothetical seam: it costs
   interface and gives nothing yet. Add a port when a second adapter exists — production plus
   in-memory counts.
5. **Choose the dependency handling by its kind:**

   | Dependency                                        | Handling                                                                          |
   | ------------------------------------------------- | --------------------------------------------------------------------------------- |
   | In-process (pure code, another deep package)      | call its interface directly, or through a port the composition root fills with it |
   | Local and substitutable (SQLite, the file system) | use the real one in tests                                                         |
   | Remote but owned (our own service, our storage)   | a secondary port; production adapter plus in-memory adapter                       |
   | True external (a third-party API)                 | a secondary port; a fake in tests                                                 |

6. **Design it twice.** For an interface that many callers will use, sketch two or three different
   interfaces before you choose one, and record why the chosen one is deeper.
7. **Cross-cutting concerns stay outside.** Tenancy, authentication, metering and transport
   mapping are applied by the wiring around the package, so its interface does not grow them.
8. **Dependencies are declared and go through interfaces.** The manifest (`pyproject.toml`,
   `package.json`) names every package it imports. It reaches another deep package only through
   that package's interface, or through a contract package. A dependency that would close a cycle
   is inverted: by a port the dependent owns, or by an event the other package fires.
9. **Fire a domain event when you need nothing back.** The package fires facts through its event
   port and never calls its listeners; the composition root attaches them. Use a port call when the
   caller needs the answer or must fail with the callee (`references/domain-events.md`).

## The way to a package

A wiring package, a contract package, a shared kit and a pass-through are packages, but not deep
modules. **Code that is a module in a directory today is on its way to a package, not a deep module
yet.** In order: give it an interface and a boundary guard in place (a candidate), move its callers
onto that interface, invert each dependency that would close a cycle, then extract it into its own
package, with a manifest and a boundary test. Only then is it measured for the badge.

## Branches

| When                                                                                                    | Read and run                                                                                           |
| ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| Placing packages inside a hexagon, the composition root, the two test levels, API services and handlers | `references/hexagons.md` § _The sub-hexagon is a package_, then § _Modules, API services and handlers_ |
| Firing or listening to a domain event, its delivery, or choosing between an event and a port call       | `references/domain-events.md` § _What a domain event is_, then the rest of the file                    |
| Writing or re-measuring a README's `## API` section                                                     | `references/readme-api.md` § _The API section_                                                         |

## The README — badge and API section

A package that **is** a deep module says so in its `README.md`. It qualifies when all five hold:

1. **A workspace package**: its own directory, manifest and tests. A candidate does not qualify.
2. **An interface**: an `__init__.py` whose `__all__` names the API (Python), or an index that
   exports it, with an `exports` map that publishes no internal path (TypeScript). An `__all__`
   that lists module names is not an interface.
3. **Declared dependencies** that reach other deep packages only through their interfaces or
   through contract packages (rule 8).
4. **A boundary test** that keeps the package off the code it must not import.
5. **The deletion test passes, through that interface**: production code outside the package
   reaches it mostly by the interface's names. A package whose callers import its internals is
   shallow today, however large.

The migration plan's module map records the verdict for each package. **The badge** goes directly
under the README's H1:

```markdown
[![deep module](https://img.shields.io/badge/module-deep-2e7d32)](../../.agents/skills/deep-modules/SKILL.md#the-readme--badge-and-api-section)
```

**The `## API` section** — `### Deep Exports`, `### Events` and `### Shallow Exports` — has its
format, measurement and upkeep in `references/readme-api.md`. A change that alters the interface,
the events, or a shallow export updates it during its Wrap (`pr-lifecycle/references/changeset.md`
§8, _Deep-module API_).

## Reviewing a design — the checklist

Apply every item to each package the change creates or edits:

- [ ] It is its own workspace package, or the change moves a candidate toward one.
- [ ] The deletion test passes: deleting it would spread complexity into its callers.
- [ ] Its interface lists types, invariants, order of calls, errors, configuration and events, and
      is smaller than the alternative designs considered.
- [ ] Nothing outside it imports its internals. It reaches other deep packages only through their
      interfaces or contract packages, and its manifest declares each.
- [ ] Each port has two adapters, or the second is planned in the same change.
- [ ] Its tests call the interface with in-memory adapters, and assert the events it fires through
      an in-memory recorder. No new unit test reaches an internal.
- [ ] Each event is a past-tense fact it owns, exported and fired after commit. It names none of its
      listeners; the composition root attaches them.
- [ ] Cross-cutting concerns come from the wiring, not from its interface.
- [ ] Its API handlers, if any, are adapters only, and the wiring mounts them.
- [ ] Any new layer that only forwards parameters is deleted.
- [ ] A badged package: its README's `Deep Exports`, `Events` and `Shallow Exports` match the code
      after the change.

## Related

- [`hexagon-testable-architecture`](../hexagon-testable-architecture/SKILL.md) — ports, adapters,
  test doubles, Greyhound consumers and coordinators
- [`planning/references/migration-plan.md`](../planning/references/migration-plan.md) — how a
  codebase moves toward a target architecture, one proportional step per change
- Sources: John Ousterhout, _A Philosophy of Software Design_, ch. 4; Matt Pocock,
  [`codebase-design`](https://github.com/mattpocock/skills/blob/main/skills/engineering/codebase-design/SKILL.md)
  and `improve-codebase-architecture` (DEEPENING.md)
