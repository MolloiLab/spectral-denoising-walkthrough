# Clean, publication-grade Therapy.jl shell for the interactive Spectral CT VMI walkthrough.

const _GITHUB_SVG = """<svg class="w-[19px] h-[19px]" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z"/></svg>"""

const _THEME_ICONS_SVG = """<svg class="w-[18px] h-[18px] dark:hidden" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg><svg class="w-[18px] h-[18px] hidden dark:block" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/></svg>"""

function Layout(content)
    base = rstrip(get(ENV, "WALKTHROUGH_BASE", ""), '/')
    home_href = isempty(base) ? "/" : "$(base)/"

    return Div(
        :class => "min-h-screen flex flex-col overflow-x-clip transition-colors",
        Header(
            :class => "sticky top-0 z-40 h-16 px-4 sm:px-8 backdrop-blur-md border-b border-[var(--hairline)]",
            :style => "background: var(--header-bg);",
            Div(
                :class => "max-w-[1380px] mx-auto h-full flex items-center justify-between gap-4",
                A(
                    :href => home_href,
                    :class => "font-semibold text-[1.05rem] tracking-[-0.02em] no-underline text-[var(--text)] hover:opacity-80 transition-opacity",
                    "Spectral CT VMI Walkthrough",
                ),
                Nav(
                    Symbol("aria-label") => "Site controls",
                    :class => "flex items-center gap-1.5",
                    A(
                        :href => "https://github.com/MolloiLab/spectral-denoising-walkthrough",
                        :target => "_blank",
                        :rel => "noopener noreferrer",
                        Symbol("aria-label") => "GitHub repository",
                        :title => "GitHub",
                        :class => "wt-icon-btn",
                        RawHtml(_GITHUB_SVG),
                    ),
                    Button(
                        :id => "wt-theme-toggle",
                        :type => "button",
                        Symbol("aria-label") => "Toggle light and dark theme",
                        :title => "Toggle light / dark theme",
                        :class => "wt-icon-btn",
                        RawHtml(_THEME_ICONS_SVG),
                    ),
                ),
            ),
        ),
        MainEl(
            :id => "page-content",
            :class => "flex-1 w-full max-w-[1380px] mx-auto px-3 sm:px-6 lg:px-8 py-8 sm:py-10",
            content,
        ),
        Footer(
            :class => "border-t border-[var(--hairline)] px-4 sm:px-8 py-7 text-center text-sm text-[var(--text-3)]",
            P("MolloiLab · Interactive visual walkthrough for Platform-Independent Virtual Monoenergetic Imaging for Spectral CT and Virtual Imaging Trials."),
        ),
        RawHtml("""<script>(function(){var r=document.documentElement;function sync(){var dk=r.classList.contains('dark');r.setAttribute('data-theme',dk?'dark':'light');}sync();var b=document.getElementById('wt-theme-toggle');if(!b)return;b.addEventListener('click',function(){r.classList.toggle('dark');var dk=r.classList.contains('dark');r.setAttribute('data-theme',dk?'dark':'light');try{var bp=r.getAttribute('data-base-path')||'';var sk=bp?'therapy-theme:'+bp:'therapy-theme';localStorage.setItem(sk,dk?'dark':'light');}catch(e){}});})();</script>"""),
    )
end
