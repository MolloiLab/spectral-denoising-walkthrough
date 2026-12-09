# Minimal, clean Therapy.jl Layout hosting the inline Snapshot.jl WasmGC notebook fragment.

function Layout(content)
    base = get(ENV, "WALKTHROUGH_BASE", "")
    Fragment(
        RawHtml("""<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/daisyui@5/daisyui.css" />
<script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.css" />
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.js"></script>
<script>document.documentElement.setAttribute('data-theme', 'classic-light');</script>"""),
        Div(
            :class => "min-h-screen flex flex-col bg-slate-50 text-slate-900 overflow-x-clip",
            Header(
                :class => "sticky top-0 z-30 bg-white/95 backdrop-blur border-b border-slate-200",
                Div(
                    :class => "w-full max-w-7xl mx-auto px-5 sm:px-8 h-16 flex items-center justify-between gap-4",
                    A(
                        :href => "$(base)/",
                        :class => "font-bold text-base sm:text-lg text-slate-900 no-underline flex items-center gap-2.5",
                        Span("Spectral CT VMI Denoising Walkthrough"),
                        Span(
                            :class => "text-xs font-semibold px-2.5 py-0.5 rounded-full bg-emerald-100 text-emerald-800",
                            "Live WasmGC",
                        ),
                    ),
                    Nav(
                        :class => "flex items-center gap-4 sm:gap-5 text-sm font-medium",
                        A(
                            :href => "$(base)/notebooks-static/spectral_denoising_walkthrough.html",
                            :class => "text-slate-600 hover:text-slate-900 no-underline",
                            "Standalone View",
                        ),
                        A(
                            :href => "https://github.com/MolloiLab/basis-spectral-denoising",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "text-slate-600 hover:text-slate-900 no-underline",
                            "Paper Repo",
                        ),
                        A(
                            :href => "https://github.com/MolloiLab/spectral-denoising-walkthrough",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :class => "text-slate-600 hover:text-slate-900 no-underline",
                            "GitHub",
                        ),
                    ),
                ),
            ),
            MainEl(
                :id => "page-content",
                :class => "flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-8",
                Div(
                    :class => "bg-white border border-slate-200 rounded-xl shadow-sm px-5 sm:px-9 py-7 overflow-x-clip",
                    content,
                ),
            ),
            Footer(
                :class => "w-full max-w-6xl mx-auto px-5 py-8 border-t border-slate-200 text-center text-sm text-slate-500",
                P("MolloiLab · Interactive Pluto walkthrough compiled to client-side WasmGC via WasmTarget.jl, WasmMakie.jl, Snapshot.jl, and Therapy.jl."),
            ),
        ),
    )
end
