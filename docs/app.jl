#!/usr/bin/env julia
# Therapy.jl static site for the Platform-Independent Spectral CT Denoising Walkthrough.
#
# Usage (from docs/):
#   julia --project=. app.jl dev     # Local dev server
#   julia --project=. app.jl build   # Static build to docs/dist/

if !haskey(ENV, "JULIA_PROJECT")
    using Pkg
    Pkg.activate(@__DIR__)
end

using Therapy

cd(@__DIR__)

const IS_BUILD = length(ARGS) > 0 && ARGS[1] == "build"
ENV["WALKTHROUGH_BASE"] = IS_BUILD ? "/spectral-denoising-walkthrough" : ""

app = App(
    routes_dir = "src/routes",
    components_dir = "src/components",
    title = "Spectral CT VMI Denoising Walkthrough",
    output_dir = "dist",
    base_path = ENV["WALKTHROUGH_BASE"],
    layout = :Layout,
    tailwind = false,
)

Therapy.load_app!(app)

let nb_static = joinpath(@__DIR__, "notebooks-static")
    isdir(nb_static) && Therapy.staticfiles(app, nb_static, "notebooks-static")
end

Therapy.run(app)
