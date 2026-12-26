# Step 0 — the executor

## 0. Build the executor and find the binary

The Restructure row starts here. The Plan row needs no executor: it reads the coverage table in
`references/plan-schema.md` and uses the LSP tool, search and `code-analysis`.

```bash
<the restructure tool's build>          # the profile names it: .agents/profile/tooling.md § Restructure
<the restructure tool> --help           # with the profile's None case: restructure by hand
```

Five plan commands: `apply`, `status`, `check`, `anchors`, `verify`. Three of them exist to be used
_before_ and _after_ an apply, and the workflow below says where. **The first command in a checkout
starts a background `restructure serve` for that repo** (one instance per git toplevel); later
commands reuse it, engines warm. Use `restructure daemon status` to see root, pid, idle time, and
in-flight count; `restructure daemon stop` ends the instance. Pass `--no-daemon` for an in-process run
with no socket.

What the instance means for a session:

- **It exits on its own** after 15 idle minutes (`RESTRUCTURE_IDLE_TIMEOUT=30m` before the command
  that spawns it changes that; a running instance keeps the timeout it started with), or when its
  checkout is deleted.
- **A rebuilt binary replaces it.** The instance is tied to the binary's fingerprint, so the first
  command after the restructure tool's build (`.agents/profile/tooling.md` § _Restructure_) stops the old instance and starts a new
  one — expect one cold index after every rebuild.
- **One instance per worktree.** Each checkout gets its own instance and its own engines, so N parallel
  worktrees hold N rust-analyzers. Run `restructure daemon stop` in a worktree before removing it: the
  instance and its engines run inside it, and a worktree removal that checks for live processes
  refuses while they do.
- **Its log is the first thing to read when a run stalls**:
  `$TMPDIR/restructure-runtime-$(id -u)/<key>.log` (`restructure daemon status` prints the socket; the
  log sits beside it). It records each request's start and end, engine starts and exits, and why the
  instance stopped. `RESTRUCTURE_TRACE=1` adds whether a command reused, replaced or spawned it.

For an explicit server, use `restructure serve --socket <path>` and pass `--socket` on client
commands; `restructure daemon ping --socket <path>` checks that it answers. A named socket that does
not answer is an error — never fall back to in-process execution.

**Python needs its environment built, and the package's `do:build` is what builds it.** The Python backend spawns
a sidecar holding a rope project, in the venv `@wix/python-toolchain` provisions for this package —
`do:build` ends by importing rope, which is what syncs it. A run that reaches a `.py` file without it
says so and names the command; nothing else in the plan is affected.

**`restructure` is not on `bin`** — only `restructure-sidecar` is, and that is the ts-morph half, not
the CLI. There is no global `restructure` to invoke, and `yarn restructure` does not exist. The binary
is the build artefact at `common/code-restructuring/target/release/restructure`; every `restructure …`
below means that path.
