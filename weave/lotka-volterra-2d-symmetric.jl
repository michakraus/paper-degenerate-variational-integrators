
include("../docs/render_page.jl")

include("../src/lotka-volterra-2d-symmetric.jl")

render_page("weave/lotka-volterra-2d-symmetric-dvi.jmd",
    "build/lotka-volterra-2d-symmetric",
    LotkaVolterra2dSymmetricDVI)

render_page("weave/lotka-volterra-2d-symmetric-srk.jmd",
    "build/lotka-volterra-2d-symmetric",
    LotkaVolterra2dSymmetricDVI)

render_page("weave/lotka-volterra-2d-symmetric-firk.jmd",
    "build/lotka-volterra-2d-symmetric",
    LotkaVolterra2dSymmetricDVI)

render_page("weave/lotka-volterra-2d-symmetric-vprk-gauss.jmd",
    "build/lotka-volterra-2d-symmetric",
    LotkaVolterra2dSymmetricDVI)
