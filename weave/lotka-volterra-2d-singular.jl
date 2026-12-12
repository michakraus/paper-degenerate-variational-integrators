
include("../docs/render_page.jl")

include("../src/lotka-volterra-2d-singular.jl")

render_page("weave/lotka-volterra-2d-singular-dvi.jmd",
    "build/lotka-volterra-2d-singular",
    LotkaVolterra2dSingularDVI)

render_page("weave/lotka-volterra-2d-singular-srk.jmd",
    "build/lotka-volterra-2d-singular",
    LotkaVolterra2dSingularDVI)

render_page("weave/lotka-volterra-2d-singular-firk.jmd",
    "build/lotka-volterra-2d-singular",
    LotkaVolterra2dSingularDVI)

render_page("weave/lotka-volterra-2d-singular-vprk-gauss.jmd",
    "build/lotka-volterra-2d-singular",
    LotkaVolterra2dSingularDVI)
