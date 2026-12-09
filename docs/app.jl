#!/usr/bin/env julia
# Therapy.jl static site for the Platform-Independent Spectral CT VMI Walkthrough.
#
# Usage (from repo root):
#   julia --project=docs docs/app.jl dev     # Local dev server
#   julia --project=docs docs/app.jl build   # Build static site to docs/dist/

if !haskey(ENV, "JULIA_PROJECT")
    using Pkg
    Pkg.activate(@__DIR__)
end

using Therapy

cd(@__DIR__)

const IS_BUILD = length(ARGS) > 0 && ARGS[1] == "build"
ENV["WALKTHROUGH_BASE"] = get(ENV, "WALKTHROUGH_BASE", IS_BUILD ? "/spectral-denoising-walkthrough" : "")

const WALKTHROUGH_HEAD_EXTRA = raw"""<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.css" crossorigin="anonymous">
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.js" crossorigin="anonymous"></script>"""

app = App(
    routes_dir = "src/routes",
    components_dir = "src/components",
    title = "Spectral CT VMI Walkthrough",
    output_dir = "dist",
    base_path = ENV["WALKTHROUGH_BASE"],
    layout = :Layout,
    head_extra = WALKTHROUGH_HEAD_EXTRA,
    config_file = "therapy.toml",
)

notebooks_dir = joinpath(@__DIR__, "notebooks-static")
if isdir(notebooks_dir)
    Therapy.staticfiles(app, notebooks_dir, "notebooks-static")
end

Therapy.run(app)
