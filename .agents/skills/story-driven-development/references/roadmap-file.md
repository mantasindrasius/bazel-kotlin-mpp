# Story-driven development — the Roadmap file

The live progress tracker and its update rules.

## `{FeatureName}Roadmap.mdx` — Live Progress Tracker

**Purpose**: The single source of truth for _what has shipped_. Every feature PR updates this file when it lands.

**Visible in Storybook as**: `{Package} / {FeatureName}`  
e.g. `PDF Vector Viewer / PDF Vector Viewer`

### Structure

```mdx
import { Meta } from '@storybook/blocks';
import { FeatureDemo } from './components/FeatureDemo.js';
import { DeferralTable, OpTable, ProgressTable, TaskTable } from './components/ProgressTable.js';

<Meta title="{Package}/{FeatureName}" />

# {FeatureName}

---

## Progress at a glance

<ProgressTable rows={[
  { id: 'F-1', status: 'done',    href: '#f-1--...', feature: '...' },
  { id: 'F-2', status: 'done',    href: '#f-2--...', feature: '...' },
  { id: 'F-3', status: 'planned', href: '#f-3--...', feature: '...' },
  ...
]}/>

---

## {Feature section heading}

{Prose describing the feature in final-state language.}

<FeatureDemo
  examples={[{ label: '...', fixture: '...' }]}
  rows={[
    { done: true,  task: '...' },
    { done: false, task: '...' },
    ...
  ]}
/>
```

### Key components

| Component       | Purpose                                                                                                                                                                                     |
| --------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `ProgressTable` | "Progress at a glance" summary. Each row has an `id`, a `status` (`'done'` / `'partial'` / `'planned'`), and a link to the feature section.                                                 |
| `FeatureDemo`   | Per-feature task list + live demo panel. The `rows` prop drives the header badge: all `done: true` → `'implemented'`; mix → `'partially implemented'`; all false → `'not yet implemented'`. |
| `OpTable`       | Compact table of PDF operators and their meanings.                                                                                                                                          |
| `TaskTable`     | Non-demo task lists (e.g. infrastructure items).                                                                                                                                            |
| `DeferralTable` | Tracks work explicitly deferred to a future PR.                                                                                                                                             |

### Update rules

Two things **must** be updated when a feature PR is set **ready for review** (enforced by
`wrap-context-docs`, which runs at that point — not while the PR is a draft, and not after merge):

1. **`FeatureDemo` task rows** — flip each completed task to `done: true`. The badge updates automatically.
2. **`ProgressTable` row `status`** — set to `'done'` when all tasks are complete, `'partial'` when some are.

These are tracked explicitly as TODOs under the changeset's Wrap row.
