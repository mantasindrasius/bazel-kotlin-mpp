# The README's API section — format and measurement

A package that carries the deep-module badge (`.agents/skills/deep-modules/SKILL.md` § _The README — badge and API section_)
lists what it exports in an `## API` section of its `README.md`. The section is a measurement of the
code, like a module map: it is written from the tree, not from memory.

## The API section

`## API` holds up to three Markdown headings, each over its own code block in the package's
language:

- `### Deep Exports` — the interface: each name of `__all__` (or of the TypeScript index), grouped
  under a `# <module>` comment for each interface module, with its exact signature. A class is
  listed with its public fields, and its public methods indented under it. The event port
  (`DatasetEvents`) is listed here.
- `### Events` — every domain event the package fires (`domain-events.md`): each event type with
  its fields, preceded by a `# fired when: <the operation and the committed change>` comment, then
  the union type. Write `None.` in place of the code block when the package fires no event. A
  package whose delivery differs from the default (`.agents/skills/deep-modules/references/domain-events.md`
  § _Delivery semantics — the default_) says how in one line under the heading.
- `### Shallow Exports` — every name that code outside the package imports **other than through the
  interface**, grouped under a `# <module>` comment for each module it is imported from. Each name is
  preceded by a `# imported by: <packages>` comment, with `(tests only)` when only tests import it.

```python
# fired when: freeze() has committed a new dataset version
@dataclass(frozen=True)
class DatasetFrozen:
    dataset_id: str
    tenant_id: str
    version: int
    frozen_at: datetime


DatasetEvent = DatasetFrozen | DatasetDeleted
```

Write the code as source is written: one blank line between code units (each function, class or
constant). A signature longer than 88 characters (the ruff/black line) takes one parameter per line,
with a trailing comma, and the closing parenthesis goes on its own line with the return type:

```python
def credits_over(
    *,
    ledger_store: LedgerStore,
    usage_store: UsageStore,
    billing: bool,
) -> Credits: ...
```

## What makes a name shallow

A name is **shallow** when:

- an outside import reaches it by an internal module path (even when the interface exports it too);
- it is private (`_name`);
- it is a helper, constant or testkit name that the interface does not export;
- or an outside import takes a whole internal module.

Find them from the code, not from memory: every `from <pkg_module>.… import` and
`import <pkg_module>.…` outside the package, in production code and in tests. For TypeScript, every
deep import past the index, and every `exports` map entry other than the index and
`./package.json`.

## Keep it current

A change that alters the interface, fires a new event or stops firing one, or adds, removes or
closes a shallow export updates the section during its Wrap. The changeset names the update
(`pr-lifecycle/references/changeset.md` §8, _Deep-module API_). Each shallow export is a leak.
Closing it — moving the caller onto the interface, or moving the name into the caller — shortens the
list. A package that starts to qualify gets the badge and the section. A package that stops
qualifying loses both.
