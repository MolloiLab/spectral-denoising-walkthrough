# Platform-Independent Spectral CT VMI Denoising — Interactive Walkthrough

An interactive, equation-by-equation browser walkthrough (all **30 equations**) of *Platform-Independent Virtual Monoenergetic Imaging for Spectral CT and Virtual Imaging Trials*.

## Live Site

Hosted on GitHub Pages at: `https://molloilab.github.io/spectral-denoising-walkthrough/`

## Rebuilding Locally

1. **Export interactive notebook assets:**
   ```bash
   julia --project=snapshot-build snapshot-build/build_notebook.jl
   ```
2. **Preview or build the static site:**
   ```bash
   julia --project=docs docs/app.jl dev    # local preview
   julia --project=docs docs/app.jl build  # writes docs/dist/
   ```
