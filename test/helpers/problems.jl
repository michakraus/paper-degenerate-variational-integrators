import GeometricProblems

# All problem modules define `iodeproblem` and `Δt`, so they are addressed by their module.
const problems = (
    GeometricProblems.LotkaVolterra2dSingular,
    GeometricProblems.LotkaVolterra2dSymmetric,
    GeometricProblems.MasslessChargedParticleSingular,
    GeometricProblems.MasslessChargedParticle
)
