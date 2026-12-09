# Root route: embeds the interactive Snapshot.jl notebook natively via Therapy's SnapshotNotebook.

function index()
    base = rstrip(get(ENV, "WALKTHROUGH_BASE", ""), '/')
    assets_base = isempty(base) ? "/notebooks-static" : "$(base)/notebooks-static"
    frag_path = joinpath(@__DIR__, "..", "..", "notebooks-static", "spectral_denoising_walkthrough.fragment.html")
    return Div(
        :class => "wt-stage px-5 sm:px-9 lg:px-11 py-8 sm:py-10 overflow-x-clip",
        SnapshotNotebook(frag_path; assets_base = assets_base),
    )
end
