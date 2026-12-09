#!/usr/bin/env julia
# Export spectral_denoising_walkthrough.jl into docs/notebooks-static/ via Snapshot.jl.
#
# Usage (from repo root):
#   julia --project=snapshot-build snapshot-build/build_notebook.jl

using Snapshot

const REPO_ROOT = normpath(joinpath(@__DIR__, ".."))
const NOTEBOOK  = joinpath(REPO_ROOT, "spectral_denoising_walkthrough.jl")
const OUT_DIR   = joinpath(REPO_ROOT, "docs", "notebooks-static")

mkpath(OUT_DIR)
println("Exporting $(basename(NOTEBOOK)) -> $(OUT_DIR) ...")
flush(stdout)

html = export_notebook(
    NOTEBOOK;
    output_dir = OUT_DIR,
    env_dir = REPO_ROOT,
    verify = true,
    therapy = true,
    fragment = true,
    assets_base = "__PI_ASSETS_BASE__",
    optimize = :size,
    max_wasm_size_per_group = 6_000_000,
)
println("Exported: $(html)")
