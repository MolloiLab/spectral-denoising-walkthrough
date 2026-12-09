# Platform-Independent Spectral CT VMI Denoising — Interactive Walkthrough

An interactive, equation-by-equation browser walkthrough (all **30 equations**) of *Platform-Independent Virtual Monoenergetic Imaging for Spectral CT and Virtual Imaging Trials* ([MolloiLab/basis-spectral-denoising](https://github.com/MolloiLab/basis-spectral-denoising)).

Every interactive slider, dropdown, 2D CT slice, sinogram, noise curve, and 3D CT scanner diagram compiles from pure Julia to client-side WebAssembly (**WasmGC**) using [WasmTarget.jl](https://github.com/GroupTherapyOrg/WasmTarget.jl), [WasmMakie.jl](https://github.com/GroupTherapyOrg/WasmMakie.jl), [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl), and [Therapy.jl](https://github.com/GroupTherapyOrg/Therapy.jl) — no Julia server required.

## Live Site

Hosted on GitHub Pages at: `https://molloilab.github.io/spectral-denoising-walkthrough/`

*(Requires a WasmGC + JS-string-builtins browser such as Chrome/Edge 130+ or Firefox 134+.)*

## Rebuilding Locally

1. **Export interactive WASM islands from the Pluto notebook:**
   ```bash
   julia --project=snapshot-build snapshot-build/build_notebook.jl
   ```
2. **Preview or build the static Therapy site:**
   ```bash
   julia --project=docs docs/app.jl dev    # local preview
   julia --project=docs docs/app.jl build  # writes docs/dist/
   ```
