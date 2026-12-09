# Root route: embeds the Snapshot.jl interactive WasmGC notebook fragment natively inline.

function index()
    base = get(ENV, "WALKTHROUGH_BASE", "")
    nb_dir = joinpath(@__DIR__, "..", "..", "notebooks-static")
    frag_path = joinpath(nb_dir, "spectral_denoising_walkthrough.fragment.html")
    if isfile(frag_path)
        frag = replace(read(frag_path, String), "__PI_ASSETS_BASE__" => "$(base)/notebooks-static")
        return RawHtml(frag)
    end
    return Div(
        :class => "p-8 text-center opacity-60",
        "Walkthrough export not built yet. Run: julia --project=snapshot-build snapshot-build/build_notebook.jl",
    )
end
