# 2026-09-16 — Training panel: placeholder data adapters await real wire sources

**Category:** Planned scope deferred (placeholder data behind a stable contract)
**Source:** `docs/<area>/1-WIP/2026-09-16-training-job-widget.md` (PR #2509, `#job-progress` 2/5)
**Packages:** @wix/example-api, @wix/example-server, @wix/example-client
**Consent:** Given by the developer in the PR-2 green session. After it emerged that most of the
training data the panel wants has no wire field yet, the developer asked for a **full build with
mock data adapters** and **`TODO` markers where the real data adapter must go**, so the panel is
visually and structurally complete now and a successor swaps each adapter for its real source.
**Status:** Open

## What is left

The training-run status panel (`TrainingLoopPanel`) renders a full set of typed inserts. Several are
projected from the wire today (base model / method / dataset, iterations, throughput, ETA, credits);
the rest come from **placeholder data adapters** that must be replaced with real wire sources:

| Placeholder (in `example-client/src/training-adapters.ts`) | Feeds insert(s)                    | Real source                                     |
| ---------------------------------------------------------- | ---------------------------------- | ----------------------------------------------- |
| `mockLossSeries`                                           | `loss` sparkline                   | **PR-4** — `GetJobMetrics` (per-step loss)      |
| `mockImprovement`                                          | `improvement` stat                 | **PR-4** — derived from the real loss series    |
| `mockGpuSeries` / `mockCpuSeries`                          | `gpu`/`cpu` sparklines + GPU gauge | **PR-5** — hardware-metrics channel             |
| `mockAgentLog`                                             | `agent-log` log                    | a real training-loop log source (to be defined) |

Each function in `training-adapters.ts` carries a `TODO(pr-N)` naming the PR that maps its real
source; the insert adapters in `training-inserts.ts` carry matching `TODO`s at the section. The
contract does not move: an insert type (`sparkline`/`stat`/`log`/`gauge`) and its renderer already
exist, so a successor changes only the data adapter.

**Terminal eval metrics (accuracy / F1 / confusion matrix / failures) were dropped from PR-2
entirely** at the developer's direction — they describe a finished model, not a running loop, so they
do not belong in this progress panel. The whole eval-metrics concern (shape + surface + wire) is
PR-4's if it is wanted; the server already produces the data
(`example-server/.../jobs/run_metrics.py`, `summarise_run_metrics`).

## Why it could not be done now

PR-2 is client-only by contract, and none of the placeholder series has a wire field: loss and
hardware series are the metrics/hardware channels PR-4 and PR-5 own, and the agent log has no
defined source. Building the real adapters here would break the client-only boundary and collide
with PR-4/PR-5 ownership.

## What was done instead

A full, deterministic placeholder build so the panel ships complete: `training-adapters.ts` produces
stable mock series/log from the job (no randomness), the insert layer maps them to typed inserts, and
Storybook + component tests exercise the whole surface. The placeholders are isolated in one module,
each `TODO`-marked, so replacing them is a localized change.

⚠️ **Production-readiness gate:** the loss/GPU/CPU/agent-log sections show **placeholder data** until
PR-4/PR-5 wire the real adapters. This must be resolved before the stack ships to users — the panel
should not present mock series as real telemetry in production.

## When it becomes possible

- loss + improvement → when PR-4's `GetJobMetrics` lands (swap `mockLossSeries`/`mockImprovement`).
- GPU/CPU series + gauge → when PR-5's hardware channel lands (swap `mockGpuSeries`/`mockCpuSeries`).
- agent log → when a real training-loop log source is defined.

Each is a one-module change in `training-adapters.ts`; this record closes when all are mapped.
