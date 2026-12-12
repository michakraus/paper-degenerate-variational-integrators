
include("../docs/render_page.jl")

include("../src/massless-charged-particle-standard.jl")

render_page("weave/massless-charged-particle-standard-dvi.jmd",
    "build/massless-charged-particle-standard",
    MasslessChargedParticleStandardDVI)

render_page("weave/massless-charged-particle-standard-srk.jmd",
    "build/massless-charged-particle-standard",
    MasslessChargedParticleStandardDVI)

render_page("weave/massless-charged-particle-standard-firk.jmd",
    "build/massless-charged-particle-standard",
    MasslessChargedParticleStandardDVI)

render_page("weave/massless-charged-particle-standard-vprk-gauss.jmd",
    "build/massless-charged-particle-standard",
    MasslessChargedParticleStandardDVI)
