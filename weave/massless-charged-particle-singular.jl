
include("../docs/render_page.jl")

include("../src/massless-charged-particle-singular.jl")

render_page("weave/massless-charged-particle-singular-dvi.jmd",
    "build/massless-charged-particle-singular",
    MasslessChargedParticleSingularDVI)

render_page("weave/massless-charged-particle-singular-srk.jmd",
    "build/massless-charged-particle-singular",
    MasslessChargedParticleSingularDVI)

render_page("weave/massless-charged-particle-singular-firk.jmd",
    "build/massless-charged-particle-singular",
    MasslessChargedParticleSingularDVI)

render_page("weave/massless-charged-particle-singular-vprk-gauss.jmd",
    "build/massless-charged-particle-singular",
    MasslessChargedParticleSingularDVI)
