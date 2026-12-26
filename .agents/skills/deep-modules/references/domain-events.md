# Domain events — deep packages fire them, other packages hook in

A deep package announces what has happened to it by firing **domain events**. Other packages
react to them without the emitter knowing them. This is how two deep packages of one hexagon talk
when the emitter needs nothing back. Events between services are the
[`hexagon-testable-architecture`](../../hexagon-testable-architecture/SKILL.md) skill's ground
(§ _Events across processes_ below).

## What a domain event is

A **domain event** is a past-tense fact that the package owns: something has happened to state that
only this package changes — `DatasetFrozen`, `EscrowOverdue`, `ModelTrained`.

- **Past tense, a fact.** It names what happened, not what someone should do. `SendWelcomeEmail` is
  a command: make it a port call to the package that sends email.
- **Owned.** Only the package that made the change fires it. No other package fires it on that
  package's behalf, and a listener never fires it again.
- **An immutable value.** It carries the ids and the facts a listener needs, as they were at that
  moment: who, what, when, the new values. It is a projection, never the package's internal
  aggregate or a live object.
- **Only for a change that has happened.** It is fired after the state change is committed, never
  for a change that can still roll back.

## Part of the exported interface

The events a package fires are part of its interface, like its functions, and are exported the same
way (`__all__`, the index):

- **The event types** — one type per event, plus a union of all of them (`DatasetEvent`).
- **The event port** — the secondary port the package fires through (`DatasetEvents`). The
  composition root fills it, so this port is the way to subscribe. The package has no
  `subscribe()` method.
- **The listener shape** — a listener of event `E` is an async function `(E) -> None`.

```python
# exported from the package's __all__
@dataclass(frozen=True)
class DatasetFrozen:
    dataset_id: str
    tenant_id: str
    version: int
    frozen_at: datetime


DatasetEvent = DatasetFrozen | DatasetDeleted


class DatasetEvents(Protocol):
    def fire(self, event: DatasetEvent) -> Delivery: ...
```

`Delivery` is the handle type of the shared delivery kit. Every emitter and every composition root
uses the same type. The README lists the events under `### Events`
([`readme-api.md`](readme-api.md) § _The API section_).

## The emitter never knows its listeners

- The emitter takes its event port in its factory, like any secondary port, and fires to it. It
  imports no listener package, names none, and does not know how many listeners there are. Zero is
  normal.
- **The composition root attaches the listeners.** It lives in the app or server that wires the
  packages (`.agents/skills/deep-modules/references/hexagons.md` § _The sub-hexagon is a package_). It builds the listening packages, then
  fills each emitter's event port with a delivery adapter over the listeners it chooses for each
  event type:

  ```python
  datasets = build_datasets(
      store=dataset_store,
      events=deliver(
          {DatasetFrozen: [billing.on_dataset_frozen, search.on_dataset_frozen]},
          failures=failure_sink,  # required, never a no-op
      ),
  )
  ```

- **A listener is a function of the listening package's interface** (`on_dataset_frozen`). It is a
  primary-port entry like any other, and it maps the event onto the package's own call.
- **One delivery adapter per language**, kept in a kit and used by every composition root. A package
  never builds its own dispatcher. In tests, an in-memory recorder fills the port.

## Delivery semantics — the default

The developer decided this default on 2026-12-06. A package that needs other semantics says so under
its README's `### Events`, and the composition root fills its port with a different adapter. The
emitter's code does not change.

| Aspect             | Default                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| ------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Where              | **In the process.** Across processes, an event is a Greyhound message (§ _Events across processes_)                                                                                                                                                                                                                                                                                                                                                                                                                                |
| Sync or async      | **Async.** `fire` schedules the delivery and returns at once. The emitter's call does not wait for its listeners                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Timing             | **After the emitter's own state change is committed**, outside the transaction, never inside it. An in-memory emitter fires after it has updated its state                                                                                                                                                                                                                                                                                                                                                                         |
| Ordering           | **Per listener, in the order fired.** Each listener gets one emitter's events in fired order, from one sequential queue per listener. Nothing is promised across listeners or across emitters                                                                                                                                                                                                                                                                                                                                      |
| A failing listener | **The error propagates through the delivery handle.** An interface operation that fires returns its `Delivery` with its result. A caller that awaits it gets the first listener error; the other listeners still run. An error that no caller awaits goes to the composition root's failure sink when the delivery ends. The sink is a required argument of the adapter and must not drop: a no-op or optional sink (one that does nothing when unset) is refused at wiring. The adapter never swallows an error and never retries |
| A slow listener    | It does not block the emitter's caller, but it delays its own later events (its queue). A listener with long work hands that work off, for example by scheduling a job, and returns                                                                                                                                                                                                                                                                                                                                                |
| Durability         | **None.** Events that are still being delivered are lost when the process stops, including after the state change has committed. An event that must survive a crash is not delivered through this adapter. It is recorded **atomically with the state change** (an outbox row in the same transaction, which a relay publishes at least once to the coordinator or to Greyhound), and its consumers are idempotent                                                                                                                 |

A caller awaits the delivery when the reactions are part of its own outcome: a test always does, and
so does a handler whose response depends on them. Every other caller ignores the handle.

## An event or a port call

| Use                | When                                                                                                                                                                                                                                                                                               |
| ------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **A domain event** | The emitter needs nothing back. Any number of packages may react, including none. The reaction is not part of the emitter's invariant. Or a call would close a cycle: A depends on B, and B must tell A something. Then B fires, the composition root attaches A's listener, and B never imports A |
| **A port call**    | The caller needs the answer (a quote, a permission, a validation). The caller must fail or roll back when the callee fails. Exactly one implementer must act. Or the order of the two effects is part of the caller's invariant                                                                    |
| **Neither**        | A command named as an event (`RecalculateRequested`), or a query sent as an event. Both are port calls                                                                                                                                                                                             |

If the emitter would wait for the delivery to decide what it does next, use a port call.

## Testing

- **The emitter: interface tests assert the events it fires.** Build the package with an in-memory
  recorder on its event port, call its interface, and assert the recorded events (type, fields,
  order). They are an outcome of the call, beside its return value and its state. The recorder's
  delivery completes at once. Asserting that no event was fired is a test too: a refused or failed
  operation fires nothing.
- **A listener: feed it events.** Build events from the emitter's exported types and call the
  listener through its package's interface, with in-memory adapters, then assert its effect. No
  emitter is built.
- **The wiring: one flow per attachment.** The hexagon's in-memory integration test proves that the
  composition root attached the listener: it calls the emitter's primary port, awaits the delivery
  and asserts the listener's effect.
- **The delivery adapter** — ordering, error propagation, the failure sink — is tested once, in its
  kit, and not again in each package.

## Events across processes

In-process domain events stay inside one hexagon. When a fact **may** reach another service on a
best-effort basis, the composition root can attach a listener that is a Greyhound producer adapter,
and that listener publishes the fact (`hexagon-testable-architecture/references/backend.md` §
_Backend Adapters (Secondary Ports)_). That path is **best-effort**: a crash after the commit and
before the listener runs loses the message. A fact another service **must** receive is not an
in-process event. It is written atomically with the state change (the outbox row of § _Delivery
semantics — the default_) and published from there. The consuming service's Greyhound consumer sits **outside** that service's
hexagon and calls one of its service ports. An in-process listener is never a Greyhound consumer,
and a Greyhound consumer is never attached to an event port. Async work inside one service that
must be durable uses the coordinator pattern (`hexagon-testable-architecture/references/patterns-coordinator.md`),
fed from that same atomic record.
