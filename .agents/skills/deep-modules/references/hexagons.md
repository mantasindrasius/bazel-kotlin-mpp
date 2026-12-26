# Hexagons and deep packages — they nest

A hexagon and a deep package have the same shape at two scales: a core behind ports, reached only
through its interface. Ports, adapters and test doubles:
[`hexagon-testable-architecture`](../../hexagon-testable-architecture/SKILL.md).

## The sub-hexagon is a package

- **A hexagon is a deployable unit**: a service, a process, an app. In code it is a **wiring
  package** (the app or the server) plus the deep packages it depends on. Its primary ports are its
  API and its event consumers. Its secondary ports are storage, queues and other services.
- **A deep package is a sub-hexagon.** Its interface is its primary port. What it needs from
  outside — another package, storage, an external API — is a secondary port that it owns, and so
  is its event port (`domain-events.md`). Its adapters are the API handlers on the driving side,
  and the production and in-memory implementations on the driven side.
- **The composition root lives in the wiring package**, the app or server that wires the packages.
  It loads the configuration, builds each package once from its part of that configuration, fills
  each package's ports with another package's interface or an adapter, and attaches listeners to
  event ports. A deep package never builds another deep package, and never holds a composition
  root.
- **Packages meet through ports, filled by the composition root.** Package A's secondary port is
  filled by package B's interface: an in-process adapter, no network. A never imports B's
  internals. When B must tell A something and A already depends on B, B fires an event and the
  composition root attaches A's listener.
- **A candidate** — a directory module inside a larger package, with its own interface and a
  boundary guard — is a sub-hexagon on its way to becoming a package. Its ports are drawn the same
  way. Extraction moves its directory into a package with a manifest, and its interface does not
  change.
- **When a package is extracted into its own service,** the sub-hexagon becomes a hexagon of its
  own, and the port between the two gets a remote adapter. Its in-process events become Greyhound
  messages (`.agents/skills/deep-modules/references/domain-events.md` § _Events across processes_). The interface does not change; that is
  the test of a good boundary.

```mermaid
flowchart LR
  subgraph hex["Hexagon: the server"]
    direction LR
    subgraph A["Deep package A (sub-hexagon)"]
      ia["interface"] --> ca["core"] --> pa["port: metering"]
      ca --> ea["event port"]
    end
    subgraph B["Deep package B (sub-hexagon)"]
      ib["interface"] --> cb["core"] --> pb["port: store"]
    end
    subgraph W["Wiring package (the server)"]
      root["composition root"]
    end
  end
  rpc["API clients"] -- "primary port (handlers)" --> ia
  pa -. "filled with B's interface" .-> ib
  ea -. "AFired → B's listener" .-> ib
  pb -- "secondary port" --> db[("storage")]
  root -. "builds A and B, fills ports, attaches listeners" .-> A
  root -.-> B
```

**Two test levels follow, with the same rule at each.** The hexagon's in-memory integration tests
call its primary ports with in-memory secondary adapters. A package's interface tests call its
interface with in-memory adapters on its ports. Neither level tests internals. Prefer the package
level for logic. Keep the hexagon level for the wiring, the flows across packages, and the listener
attachments.

## Modules, API services and handlers

The API services (RPC, REST, events) are the **contract** with clients. A deep package implements
part of that contract. Services and packages do not match one to one:

- **A package can own several services** when they share one hidden implementation: an accounting
  package behind a ledger API, a usage API and a billing API that share balances and rates.
  Services of one package that share nothing are two packages.
- **A service can be made from several packages.** Each package supplies the handlers for only its
  methods, and the wiring joins them into one service. The join must fail when a method has no
  handler, or has two. Split a service only where its methods share no invariant or call order.
- **A package can own no service.** It is reached only through its interface.

A handler is an **adapter**, so it is shallow on purpose. Handlers per method or per package keep
the package deep only when:

1. **Handlers adapt.** Each one maps the wire types to the package's types, calls the package's
   interface, and maps back. Logic in a handler spreads the package over N small functions.
2. **The wiring mounts them.** The package supplies typed handlers for its methods. The wiring
   mounts them on the transport and adds the cross-cutting concerns (`SKILL.md` rule 7). A package
   that builds its own transport objects must know the transport and the cross-cutting concerns.
3. **The wiring sees one call per package** — `handlers_for(package)` — not one per handler, and the
   factory gets only that package, not the whole application context.
