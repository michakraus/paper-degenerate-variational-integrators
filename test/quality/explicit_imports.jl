using ExplicitImports
using DegenerateVariationalIntegrators
using Test

# Each name in an ignore tuple carries its owner in a comment.
const NON_PUBLIC_IMPORTS = (
    :LineBreak,  # Markdown
    :Paragraph  # Markdown
)

const NON_PUBLIC_QUALIFIED = (
    :Success,  # GeometricSolutions.ReturnCode
    :T        # GeometricSolutions.ReturnCode
)

# `src/common.jl` uses whole-module `using` statements for CairoMakie,
# GeometricIntegrators, Logging, Markdown and PoincareInvariants.
test_explicit_imports(DegenerateVariationalIntegrators;
    no_implicit_imports = false,
    all_explicit_imports_are_public = (; ignore = NON_PUBLIC_IMPORTS),
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED))
