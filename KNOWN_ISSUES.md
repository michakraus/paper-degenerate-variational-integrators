# Known issues

### K1 · The body of issue #1 names the wrong Aqua form

- location: `test/quality/aqua.jl:6`
- evidence: `gh issue view 1 -R michakraus/paper-degenerate-variational-integrators` says the file
  marks the check `stale_deps = (; broken = true)`; the file uses `stale_deps = false` and
  `@test_broken isempty(Aqua.find_stale_deps(...))  # issue #1`
- kind: docs
- found: 2026-09-27

### K2 · `integrates` accepts every `DomainError`, so a method that always raises one passes

- location: `test/tableau_lists.jl:28`
- evidence: `test/tableau_lists.jl:28–35` catches every `DomainError` and returns `true`;
  `@test integrates(...)` fails only on another exception type
- kind: defect
- found: 2026-09-27; the code is the same as in `test/runtests.jl` on `origin/main`

### K3 · The `problems` tuple is defined twice

- location: `test/tableau_lists.jl:15`
- evidence: `test/tableau_lists.jl:15–21` and `test/common.jl:7–13` hold the same comment and
  six-line tuple; a helper `test/helpers/problems.jl` would hold it once
- kind: defect
- found: 2026-09-27

### K5 · An exception of the vector field at the initial time escapes `integrate_partial`

- location: `src/common.jl` `function integrate_partial(`
- evidence: `GIB.init` evaluates the vector field when it builds the run, and runs outside the
  `try`; with `v!(v, t, q, p, params) = (v[1] = log(-1.0); nothing)`,
  `integrate_partial(PODEProblem(v!, f!, (0.0, 1.0), 0.1, [1.0], [0.0]), RK4())` propagates a
  `DomainError` instead of returning it as `err`. An ensemble member whose initial point leaves
  the domain of the logarithm stops the page instead of giving a crash line.
- kind: defect
- found: 2026-12-13; the code on `origin/main` calls `GIB.solutionstep(int, sol[0])` before its
  `try` and propagates the same exception

### K6 · The count of failed solves on a page line differs between two runs of the same solver code

- location: `src/common.jl` `msg = outcome_message(`
- evidence: Documentation runs 49053298709 (on `2d77b86`) and 49058908655 (on `b6d9e5e`) differ
  in the count K of "the nonlinear solver failed in K of them" on 9 of the 25 such lines, all on
  the pages `massless-charged-particle-standard-firk` and `-vprk-gauss`: for example `Gauss(1)` 7
  and 2, `VPRKGauss(2)` 16 and 1. The `src/` of the two commits differs only in the `NaN` check
  of `last_good`, which reads the run after it ends and does not reach `stats.nnonlinconvfail`
  (`git diff 2d77b86 b6d9e5e -- src`). Run 49063207769 (on `3135723`) differs from run
  49058908655 on 8 such lines, on the pages `massless-charged-particle-singular-vprk-gauss`,
  `massless-charged-particle-standard-firk` and `-srk`: 6 change their count, for example
  `Gauss(1)` 2 and 7, and 2 runs, `VPRKGauss(3)` of the singular page and `DVRK(Gauss(5))` of the
  standard page, fail in 2 and 1 steps where run 49058908655 had no failed solve; it has 27 such
  lines. `src/` and `test/` code are the same on `b6d9e5e` and `3135723`, which changes one
  comment (`git diff b6d9e5e 3135723 -- src test`). Run 49075726678 (on `7fa744f`) differs from
  run 49063207769 on 7 such lines, on the pages `massless-charged-particle-standard-vprk-gauss`
  and `-srk`: the 6 lines of `VPRKGauss(1)` to `VPRKGauss(6)` change their count, for example
  `VPRKGauss(1)` 9 and 14, and `DVRK(Gauss(5))` has no failed solve where run 49063207769 had 1;
  it has 26 such lines. Between `3135723` and `7fa744f`, `src/` and `test/` differ only in the
  test group of `test/runtests.jl` that includes `test/tableau_lists.jl`
  (`git diff 3135723 7fa744f -- src test`). All runs are on `ubuntu-latest` with Julia
  `1`; the cause (the runner's hardware, a resolved version, or the solver's sensitivity at
  `f_abstol = 1E-14`) is not measured.
- kind: not verified
- found: 2026-12-13
