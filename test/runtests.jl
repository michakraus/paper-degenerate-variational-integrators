using SafeTestsets

const GROUPS = isempty(ARGS) ? ["core", "slow"] : ARGS

if "core" in GROUPS
    @safetestset "Aqua" include("quality/aqua.jl")
    @safetestset "Poincaré invariants" include("common.jl")
    @safetestset "Run outcome" include("integration/run_outcome.jl")
    @safetestset "Page driver" include("integration/render_page.jl")
end

if "slow" in GROUPS
    @safetestset "Tableau lists" include("tableau_lists.jl")
end
