# Changelog

All notable changes to DegenerateVariationalIntegrators.jl are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

This record begins with this file. The repository has earlier history and two releases — v0.1.0
and v0.2.0 — which carry no entries here.

**When a measured number changes, the entry says why** — a fix, a dependency bump, a different
tolerance, a different machine. A results table that silently differs from last month's is the
failure this prevents.

## [Unreleased]

### Changed

- **The package runs on GeometricIntegrators 0.21 and GeometricIntegratorsBase 0.8.** The bounds
  in `Project.toml` rise to GeometricIntegrators `"0.21"`, GeometricIntegratorsBase `"0.8"`,
  GeometricProblems `"0.10.1"`, PoincareInvariants `"0.5.3"` and Julia `"1.13"` (from `"0.19"`,
  `"0.7"`, `"0.10"`, `"0.5.1"` and `"1.12"`), and SimpleSolvers leaves `[deps]` and `[compat]`.
  GeometricIntegratorsBase 0.8 requires GeometricSolutions 0.7.4, and PoincareInvariants 0.5.3 and
  GeometricProblems 0.10.1 are the first releases that admit it. A caller on Julia 1.12 can no
  longer install this version. The nonlinear solver is GeometricSolvers' `Newton` in place of
  SimpleSolvers', and a solve that does not converge stops at its `max_iterations = 100` or after
  `max_stalls = 2` in place of SimpleSolvers' stagnation test and the `f_stall_window = 50` of
  GeometricIntegratorsBase 0.7. A failed step is no longer a `NonlinearSolverException`: the run
  reports it in its `retcode`. `integrate_partial(iode, method; options...)` in `src/common.jl`
  now runs GeometricIntegratorsBase's own run (`init` with `on_failure = :warn`, then `solve!`), and
  its third value is `nothing` when the run's `retcode` is `Success`, the `retcode` when it is any
  other, and the caught exception when a step throws; `last_good` leaves out a copied state that
  holds a `NaN`. The keyword `verbosity`, which GeometricIntegratorsBase 0.8 refuses, and with it
  `SOLVER_VERBOSITY`, go; `quiet_solver_warnings!()` installs only the log filter, whose
  `QUIET_LOG_MODULES` gain `:GeometricIntegratorsBase`. A page line reads "Simulation crashed after
  N of M time steps: solver error – <retcode>." for a run that ends early with a failed solve, in
  place of SimpleSolvers' message or "NaNs detected in the solution", and a run that completes all
  M steps with failed solves gets the new line "Simulation completed all M time steps, but the
  nonlinear solver failed in K of them: <retcode>."; on SimpleSolvers such a run wrote no line. The
  comment above `integrate_partial` no longer names `f_stall_window` or step counts, so K4 is
  removed. `test/integration/run_outcome.jl` tests the outcome of a run, the page line and the
  log filter, in the `core` group.
- **The pages are rendered without Weave.** `docs/render_page.jl` defines
  `render_page(source, out_dir, mod)`, which renders one `.jmd` page into Markdown as Weave 0.10.12
  did with the chunk settings of the drivers (`:echo => false, :results => "raw"`, doctype
  `"github"`): it runs each chunk in the problem's module, with the output directory as the working
  directory, and puts what the chunk prints in its place. `docs/weave.jl` and the four `weave/*.jl`
  drivers call it in place of `weave`; their file names and command lines stay, and Weave leaves
  `[deps]` and `[compat]`. The reason: Weave cannot share an environment with GeometricSolvers,
  which GeometricIntegrators 0.21 requires. Where Weave wrote an error or a value into a page, the
  driver throws: an exception of a chunk propagates, and a chunk whose value is not `nothing`, a
  chunk header with options, inline code and a chunk that is not closed each raise an
  `ArgumentError` that names the page and the line. So do three more forms that Weave 0.10.12 reads
  as code or options and the driver would copy as text: a chunk opened by ```` ~~~julia ````,
  ```` ~~~{julia} ```` or ```` ```{julia} ````, a line that starts with `!` and white space, and a
  YAML header on the first line. No page uses any of these. `test/integration/render_page.jl`
  compares the driver's output for a fixture page with the page that Weave 0.10.12 wrote for it on
  Julia 1.13, up to trailing spaces and runs of blank lines; on another Julia it also drops each
  line that holds only `\`, the form in which Julia 1.15's Markdown prints a hard line break. On
  `lotka-volterra-2d-singular-dvi.jmd`, shortened to 20 steps (5 for the Poincaré invariants), the
  driver and Weave 0.10.12 write the same page and the same 37 files below the output directory.

- **The bounds rise to GeometricIntegrators `"0.19"`, GeometricIntegratorsBase `"0.7"` and
  GeometricProblems `"0.10"`** (from `"0.18.6"`, `"0.6.9"` and `"0.9.1"`), in `Project.toml`.
  Compat-only; no code or behaviour changes. The breaking changes of these releases do not reach this
  package: it uses no symplectic Euler method, whose letters A and B GeometricIntegrators 0.19 and
  GeometricIntegratorsBase 0.7 exchange, and `DVIA` and `DVIB` keep their meaning; it uses no
  `LinearWave`, whose state GeometricProblems 0.10 changes. GeometricIntegratorsBase 0.7 still
  puts `f_stall_window = 50` in `default_options` and merges it into the options of the
  `GeometricIntegrator` constructor. The comment above `integrate_partial` in `src/common.jl` names
  that merge instead of a line number of GeometricIntegratorsBase, which was wrong; K4 keeps only
  the stale step counts of that comment.
- **`.gitignore` covers `figures/`**, the default `PLOT_DIR` of `src/common.jl`, at any depth. A
  driver run from the repository root creates `figures/` there, and `git status` no longer lists
  it. No file under that name is tracked.
- **Julia 1.12 is the floor** (`[compat] julia = "1.12"`, from 1.11). A caller on Julia 1.11 can
  no longer install this version. The persistent-tasks check of `test/quality/aqua.jl` no longer
  raises Aqua's `tmax` to 300 s. `tmax` bounds only the wait for the precompile process to exit
  after the package has loaded — Aqua's load phase is unbounded — so the check's 20 to 31 s of wall
  clock on 1.12 never counted against the 30 s default. That shutdown took 0.9 s and 1.1 s in two
  runs on 1.12.7, and the override and its comment are deleted.
- **`test/Project.toml` no longer repeats the root's bounds.** Its `[compat]` entries for
  GeometricIntegrators (`"0.18.1"`) and GeometricProblems (`"0.8.3, 0.9"`) are removed: a
  dependency of the root `Project.toml` takes its bound from the root alone, and a copy in
  `test/Project.toml` can only duplicate or narrow it. The test-only entries (Aqua, SafeTestsets)
  stay. Compat-only; no behaviour changes.
- **The floors rise to Julia 1.11, GeometricIntegrators `"0.18.6"`, GeometricIntegratorsBase
  `"0.6.9"`, GeometricProblems `"0.9.1"`, PoincareInvariants `"0.5.1"` and SimpleSolvers
  `"0.14.1"`**, in `Project.toml`, because GeometricBase 0.15 declares its stubs public and
  requires Julia 1.11. Compat-only; no source file changes.
- **The Weave floor rises to `"0.10.11"`.** Up to 0.10.10 it caps Highlights at 0.4, and so
  DocStringExtensions at 0.8, while GeometricProblems 0.9.1 needs DocStringExtensions 0.9 through
  EulerLagrange 0.5.2 and Symbolics 7. Compat-only; no behaviour changes.
- **CI runs the shared workflow of the other experiment and package repositories.** The test matrix
  is Julia `min` (the `[compat] julia` floor) and `1` on Linux, macOS and Windows, with
  `pre` and `nightly` as advisory jobs. Coverage is uploaded from the `1` Linux job only, and a
  test job saves the Julia cache only when it succeeds. The `lts` alias gives way to `min`, and the job names change with it, so the required checks of branch
  protection can be one fixed list across all repositories. The old CI ran on every push to any
  branch; the new one runs on a push to `main` or `master`, on tags, on pull requests, and on
  manual dispatch, so a push to a topic branch without a pull request runs no CI. A new `Doctests`
  job runs on Ubuntu. It skips itself here, because the repository has no `docs/Project.toml`.
- **The documentation workflow is `Documenter.yml`**, formerly `Documentation.yaml`. The weave
  pipeline is unchanged; only the action versions move to the current majors. The reference in
  `docs/Makefile` uses the new name.
- **Dependabot opens the `[compat]` bumps**, weekly, for the root `Project.toml` only, and ignores
  the standard libraries.
- **An advisory `Downgrade - ubuntu-latest` job tests the `[compat]` lower bounds.** It resolves
  each direct dependency of the root `Project.toml` to its lower bound on the lowest Julia and runs
  the suite there. It is not a required check.
- **`codecov.yml`** sets the project and patch checks to a 1 % threshold.
