using Aqua
using Test
using DegenerateVariationalIntegrators

# `Documenter` is in `[deps]` for the documentation build, not for `src/`.
Aqua.test_all(DegenerateVariationalIntegrators; stale_deps = false)
@test_broken isempty(Aqua.find_stale_deps(Base.PkgId(DegenerateVariationalIntegrators)))  # issue #1
