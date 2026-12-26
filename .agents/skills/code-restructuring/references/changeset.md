# Step 4 — the changeset

## 4. Write the changeset — the plan belongs in a document, in plain language

A twenty-file split is not reviewable after the fact: by then the diff is thousands of lines and the
seams are already chosen. Everything steps 1–3.5 produced — the recorded baseline, the dead code
found, the layout, the callers, the hand seams — goes into a **Type: Refactor** changeset _before_
anything is generated. The layout says **what** moves, in words a reviewer reads: every file and
symbol that moves, from where to where, in dependency order (step 3). It names no anchors and no
coordinates — the Restructure row derives those (step 6). The changeset is started per
the `pr-lifecycle` skill: `.agents/skills/pr-lifecycle/references/start-changeset.md` § _Start a changeset_ with the restructure
preset and Plan ⏳. Entered from `/pr-wrap` step 4 or `/green` step 0.5, there is no changeset of
its own and no rows to write.
State A is distilled from the companion — do not dump LSP / Grep traces into the changeset. `/wrap-context-docs`
deletes the companion with the changeset.

Put the layout on one screen: each target module, the symbols going into it, its projected size, and
every edge that crosses a boundary.

```
svg-pdf-generation.ts    7 symbols  ~350 lines   → text-layout-pdfs
text-layout-pdfs.ts      8 symbols  ~110 lines   → svg-pdf-generation
layer-test-pdf.ts        1 symbol   ~780 lines   ⚠ over budget, single function
```

Beside it, the caller inventory from step 3.5 — what the restructure rewrites _outside_ the target —
and the hand seams:

```
external importers   14 files across @wix/example, @wix/pdf-mcp-server
string references    2 — vi.mock('../pdf/PdfHelper') in @wix/example, one config path
facade               none (TypeScript; reexport is Rust-only)
hand seams           the vi.mock path; package.json "exports" entry
```

Then close the Plan row: commit the changeset and its discovery companion. The Plan row commits no
`plan.jsonl`.

Three things this surfaces that nothing later will:

- **Outliers no reordering can fix.** A single 780-line function busts any line budget and no
  `move_symbol` shrinks it — splitting it is behaviour work. Record it in `## Decisions & Trade-offs`
  _before_ you build around it, and list it under **Decided without review** — not as a caveat buried
  in your closing summary.
- **Seams that do not hold.** If most modules still import each other, the clustering is wrong, and
  saying so here costs a paragraph instead of a regeneration.
- **Caller churn nobody agreed to.** Fourteen importers rewritten is fourteen files a reviewer has to
  read past to reach the actual split. If that number is larger than the layout would suggest, weigh
  the three options from step 3 _now_ and record why the one taken won — it is the cheapest moment to
  pick a different seam.

### Derive the wrap-time doc work now, while you still hold both names

**A restructure's documentation debt is knowable at plan time**, and it is narrow. Behaviour did not
change, so nothing in the docs that describes behaviour became wrong. What a restructure falsifies is
documentation of _internal structure_: file and module maps, "add a new X here" instructions, listings
of a class's members, code examples carrying an import path, diagrams that name files. Find those by
grepping the package's docs for every path and symbol the plan touches:

```bash
grep -rn -e 'PdfHelper' -e 'src/pdf/PdfHelper' \
  common-testing/pdf-test-helpers/README.md common-testing/pdf-test-helpers/AGENTS.md
```

Each hit the restructure makes untrue becomes one TODO under the Wrap row, named down to the file and
section — those TODOs are what `/wrap-context-docs` executes. A hit that stays true is **not** an item:
a facade that kept `PdfHelper.convertSvgToPdf` reachable leaves the README example running exactly as
written. **Zero applicable hits is a complete answer**, leaving the changelog entry as the only item;
manufacturing doc churn to look thorough is worse than leaving accurate docs alone.

Run the grep here rather than at wrap time, because here is where you hold the old names _and_ the new
ones. The executor never touches prose, so after apply the docs still say the old thing, and you would
be reverse-engineering which of it had ever been true.
