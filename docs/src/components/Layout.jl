# Clean Therapy.jl Layout hosting the inline Snapshot.jl WasmGC notebook fragment,
# with a dedicated non-overlapping right ToC gutter, light/dark toggle, and SpaceStation-grade typography.

function Layout(content)
    base = get(ENV, "WALKTHROUGH_BASE", "")
    Fragment(
        RawHtml("""<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/daisyui@5/daisyui.css" />
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/daisyui@5.6.2/themes.css" />
<script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.css" />
<script defer src="https://cdn.jsdelivr.net/npm/katex@0.11.1/dist/katex.min.js"></script>
<script>(function(){try{var t=localStorage.getItem('wt-theme')||'classic-light';document.documentElement.setAttribute('data-theme',t);}catch(e){document.documentElement.setAttribute('data-theme','classic-light');}})();</script>
<style>
  html, body { margin: 0; padding: 0; }
  body { background: var(--color-base-200, #f8fafc); color: var(--color-base-content, #181d24); font-family: ui-sans-serif, system-ui, -apple-system, 'Segoe UI', sans-serif; }
  /* Dedicated right gutter for PlutoUI TableOfContents so it NEVER overlaps content! */
  .wt-shell { max-width: 1180px; margin: 0 auto; padding: 1.75rem 1.25rem 3.5rem; }
  @media (min-width: 1200px) {
    .wt-shell { max-width: 1280px; padding-right: 320px; }
  }
  .wt-article {
    background: var(--color-base-100, #ffffff);
    border: 1px solid color-mix(in oklab, var(--color-base-content, #181d24) 12%, transparent);
    border-radius: 0.9rem;
    padding: 2rem 2.4rem;
    box-shadow: 0 2px 10px rgba(15, 23, 42, 0.05);
    overflow-x: clip;
  }
  @media (max-width: 640px) { .wt-article { padding: 1.25rem 1rem; } }
  /* Pin PlutoUI TableOfContents cleanly inside the right gutter (never overlapping text!) */
  .snap-notebook .plutoui-toc, .plutoui-toc {
    position: fixed !important;
    top: 5.25rem !important;
    right: 1.25rem !important;
    width: 276px !important;
    max-height: calc(100vh - 6.5rem) !important;
    overflow-y: auto !important;
    z-index: 25 !important;
    background: var(--color-base-100, #ffffff) !important;
    border: 1px solid color-mix(in oklab, var(--color-base-content, #181d24) 14%, transparent) !important;
    border-radius: 0.75rem !important;
    box-shadow: 0 4px 16px rgba(15, 23, 42, 0.08) !important;
    padding: 0.9rem 1rem !important;
    font-size: 0.86rem !important;
  }
  @media (max-width: 1199px) {
    .snap-notebook .plutoui-toc, .plutoui-toc { display: none !important; }
  }
  /* Make figures fill the article width crisply and cleanly */
  .snap-notebook canvas, .wasmmakie-island canvas { max-width: 100% !important; height: auto !important; display: block; margin: 0.5rem auto; border-radius: 0.4rem; }
  .snap-notebook pluto-output { overflow-x: auto; }
  .snap-notebook h1 { font-size: 2rem; font-weight: 800; line-height: 1.2; margin: 1.6rem 0 0.85rem; }
  .snap-notebook h2 { font-size: 1.45rem; font-weight: 700; line-height: 1.3; margin: 1.8rem 0 0.65rem; border-bottom: 1px solid color-mix(in oklab, var(--color-base-content) 12%, transparent); padding-bottom: 0.3rem; }
  .snap-notebook h3 { font-size: 1.15rem; font-weight: 700; margin: 1.3rem 0 0.5rem; }
  .snap-notebook table { width: 100%; border-collapse: collapse; margin: 1rem 0; font-size: 0.92rem; }
  .snap-notebook th, .snap-notebook td { border: 1px solid color-mix(in oklab, var(--color-base-content) 15%, transparent); padding: 0.5rem 0.7rem; }
  .snap-notebook th { background: color-mix(in oklab, var(--color-base-content) 6%, transparent); font-weight: 700; }
  /* Crisp Pluto admonition styling matching SpaceStation */
  .snap-notebook .admonition { border-radius: 0.65rem; padding: 1rem 1.25rem; margin: 1.25rem 0; border-left: 4px solid; }
  .snap-notebook .admonition.tip { background: color-mix(in oklab, #15803d 12%, var(--color-base-100)); border-color: #15803d; }
  .snap-notebook .admonition.note { background: color-mix(in oklab, #2563eb 10%, var(--color-base-100)); border-color: #2563eb; }
  .snap-notebook .admonition-title { font-weight: 700; font-size: 1.02rem; margin: 0 0 0.45rem 0; }
  .snap-notebook .snap-theme-picker { display: none !important; }
  .snap-notebook bond { margin: 0 0.25rem; }
  .snap-notebook input[type=range] { width: 16rem; max-width: 70vw; vertical-align: middle; }
</style>"""),
        Div(
            :class => "min-h-screen flex flex-col",
            Header(
                :class => "sticky top-0 z-40 border-b",
                :style => "background: color-mix(in oklab, var(--color-base-100, #ffffff) 94%, transparent); backdrop-filter: blur(8px); border-color: color-mix(in oklab, var(--color-base-content, #181d24) 12%, transparent);",
                Div(
                    :class => "w-full max-w-7xl mx-auto px-5 sm:px-8 h-16 flex items-center justify-between gap-4",
                    A(
                        :href => "$(base)/",
                        :class => "font-bold text-base sm:text-lg no-underline flex items-center gap-2.5",
                        :style => "color: var(--color-base-content);",
                        Span("Spectral CT VMI Walkthrough"),
                        Span(
                            :class => "text-xs font-semibold px-2.5 py-0.5 rounded-full",
                            :style => "background: #dcfce7; color: #15803d;",
                            "9/9 Live WasmGC",
                        ),
                    ),
                    Nav(
                        :class => "flex items-center gap-3 text-sm font-medium",
                        Button(
                            :id => "wt-theme-btn",
                            :type => "button",
                            :class => "px-2.5 py-1 rounded-md text-xs font-semibold border cursor-pointer",
                            :style => "border-color: color-mix(in oklab, var(--color-base-content) 22%, transparent); color: var(--color-base-content); background: transparent;",
                            "Theme",
                        ),
                        A(
                            :href => "https://github.com/MolloiLab/spectral-denoising-walkthrough",
                            :target => "_blank",
                            :rel => "noopener noreferrer",
                            :aria_label => "GitHub repository",
                            :title => "GitHub",
                            :class => "inline-flex items-center justify-center p-1.5 rounded-md opacity-75 hover:opacity-100 no-underline",
                            :style => "color: var(--color-base-content);",
                            RawHtml("""<svg viewBox="0 0 24 24" width="20" height="20" fill="currentColor" aria-hidden="true"><path d="M12 0.297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"/></svg>"""),
                        ),
                    ),
                ),
            ),
            MainEl(
                :id => "page-content",
                :class => "flex-1 w-full",
                Div(
                    :class => "wt-shell",
                    Div(:class => "wt-article", content),
                ),
            ),
            Footer(
                :class => "w-full max-w-5xl mx-auto px-5 py-8 text-center text-sm opacity-65",
                P("MolloiLab · Interactive Pluto walkthrough compiled to client-side WasmGC via WasmTarget.jl, WasmMakie.jl, Snapshot.jl, and Therapy.jl."),
            ),
        ),
        RawHtml("""<script>(function(){var btn=document.getElementById('wt-theme-btn');if(!btn)return;function sync(t){document.documentElement.setAttribute('data-theme',t);document.querySelectorAll('.snap-notebook').forEach(function(n){n.setAttribute('data-theme',t);});btn.textContent=(t==='classic-dark')?'Light Mode':'Dark Mode';}sync(document.documentElement.getAttribute('data-theme')||'classic-light');btn.addEventListener('click',function(){var cur=document.documentElement.getAttribute('data-theme');var next=(cur==='classic-dark')?'classic-light':'classic-dark';try{localStorage.setItem('wt-theme',next);}catch(e){}sync(next);});})();</script>"""),
    )
end
