# Root route: embeds the Snapshot.jl interactive WasmGC notebook natively inline.

function index()
    base = get(ENV, "WALKTHROUGH_BASE", "")
    nb_dir = joinpath(@__DIR__, "..", "..", "notebooks-static")
    frag_path = joinpath(nb_dir, "spectral_denoising_walkthrough.fragment.html")
    html_path = joinpath(nb_dir, "spectral_denoising_walkthrough.html")

    if isfile(frag_path)
        frag = replace(read(frag_path, String), "__PI_ASSETS_BASE__" => "$(base)/notebooks-static")
        return RawHtml(frag)
    elseif isfile(html_path)
        raw = read(html_path, String)
        m_style = match(r"<style>.*?</style>"s, raw)
        m_body  = match(r"<body[^>]*>(.*?)</body>"s, raw)
        style_block = m_style === nothing ? "" : replace(m_style.match, "max-width:768px;" => "max-width:none;")
        body_block  = m_body === nothing ? raw : String(m_body.captures[1])
        # Point Snapshot's shim.js at the served static directory (shim.js resolves all .wasm files relative to itself).
        body_block = replace(
            body_block,
            "src=\"spectral_denoising_walkthrough.islands/shim.js\"" =>
                "src=\"$(base)/notebooks-static/spectral_denoising_walkthrough.islands/shim.js\"",
        )
        # Hide the duplicate standalone floating theme picker inside our Therapy Layout card.
        override_css = "<style>.snap-theme-picker{display:none!important;} body{max-width:none!important;padding:0!important;margin:0!important;}</style>"
        return RawHtml(style_block * override_css * "<div class=\"snap-notebook\">" * body_block * "</div>")
    end

    return Div(
        :class => "p-8 text-center text-slate-500",
        "Walkthrough export not built yet. Run: julia --project=snapshot-build snapshot-build/build_notebook.jl",
    )
end
