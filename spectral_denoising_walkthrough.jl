### A Pluto.jl notebook ###
# v1.1.0

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ 00000001-0000-4000-8000-000000000001
# ╠═╡ show_logs = false
begin
    import Pkg
    Pkg.activate(@__DIR__)
end

# ╔═╡ 00000001-0000-4000-8000-000000000002
using Markdown: @md_str, Markdown

# ╔═╡ 00000001-0000-4000-8000-000000000003
using Printf: @sprintf

# ╔═╡ 00000001-0000-4000-8000-000000000004
using Statistics: mean, std

# ╔═╡ 00000001-0000-4000-8000-000000000005
using PlutoUI: Select, Slider, TableOfContents

# ╔═╡ 00000001-0000-4000-8000-000000000006
using WasmMakie:
    Axis,
    Axis3,
    Colorbar,
    DataAspect,
    Figure,
    Fixed,
    Label,
    band!,
    barplot!,
    colgap!,
    heatmap!,
    hidedecorations!,
    hlines!,
    lines!,
    linesegments!,
    poly!,
    rowgap!,
    rowsize!,
    scatter!,
    surface!,
    text!,
    vlines!,
    vspan!,
    wireframe!,
    xlims!,
    ylims!

# ╔═╡ 1a010001-1000-4000-8000-000000000001
SEC1_DATA = include(joinpath(@__DIR__, "data", "sec1.jl"));

# ╔═╡ 2a010001-2000-4000-8000-000000000001
SEC2A_DATA = include(joinpath(@__DIR__, "data", "sec2a.jl"));

# ╔═╡ 2b010001-2000-4000-8000-000000000001
SEC2B_DATA = include(joinpath(@__DIR__, "data", "sec2b.jl"));

# ╔═╡ 3a010001-3000-4000-8000-000000000001
SEC3_DATA = include(joinpath(@__DIR__, "data", "sec3.jl"));

# ╔═╡ 4a010001-4000-4000-8000-000000000001
SEC4_DATA = include(joinpath(@__DIR__, "data", "sec4.jl"));

# ╔═╡ 5a010001-5000-4000-8000-000000000001
SEC5_DATA = include(joinpath(@__DIR__, "data", "sec5.jl"));

# ╔═╡ 6a010001-6000-4000-8000-000000000001
SEC6A_DATA = include(joinpath(@__DIR__, "data", "sec6a.jl"));

# ╔═╡ 6b010001-6000-4000-8000-000000000001
SEC6B_DATA = include(joinpath(@__DIR__, "data", "sec6b.jl"));

# ╔═╡ 7a010001-7000-4000-8000-000000000001
SEC7_DATA = include(joinpath(@__DIR__, "data", "sec7.jl"));

# ╔═╡ 8a010001-8000-4000-8000-000000000001
SEC8_DATA = include(joinpath(@__DIR__, "data", "sec8.jl"));

# ╔═╡ 00000001-0000-4000-8000-000000000007
md"""
# Platform-Independent Virtual Monoenergetic Imaging: Interactive Visual Walkthrough

An interactive, equation-by-equation guide to *Platform-Independent Virtual Monoenergetic Imaging for Spectral CT and Virtual Imaging Trials*. Every equation in the paper (**Eqs. 1–30**) is explained in plain language and paired with real simulated four-bin photon-counting CT scans of a **calibration phantom** (Gammex 472) and a **human chest phantom** (XCAT adult male heart) on a **Siemens NAEOTOM Alpha** at matched clinical dose (`10.12 mGy`).

Use the sliders, dropdowns, and rotatable 3D views throughout each section to inspect how every step of the denoising chain behaves on real spectral CT measurements.
"""

# ╔═╡ 00000001-0000-4000-8000-000000000008
TableOfContents(title = "Outline", depth = 2)

# ╔═╡ 00000001-0000-4000-8000-000000000009
const FIG_STYLE = (
    ray = "#ea580c",
    water = "#2563eb",
    iodine = "#9333ea",
    bin1 = "#88d4ce",
    bin2 = "#18b5a8",
    bin3 = "#0c6b78",
    bin4 = "#0b2c38",
    proposed = "#15803d",
    danger = "#dc2626",
    complement = "#be185d",
    acnr = "#b45309",
    cursor = "#334155",
    text = "#181d24",
    subtitle = "#52606d",
    spine = "#1f2937",
    gray_dark = "#52606d",
    muted = "#9aa5b1",
    gray_light = "#d8dee6",
    pill_bg_hex = "#ffffff",
    pill_bg_alpha = 0.88,
    pill_border_hex = "#cbd5e1",
    pill_border_alpha = 0.85,
    base_fs = 24,
    title_fs = 30,
    subtitle_fs = 23,
    label_fs = 25,
    tick_fs = 22,
    legend_fs = 20,
    spine_lw = 2.0,
    tick_size = 8.0,
    figure_padding = 24,
    title_h = 35,
    subtitle_h = 27,
    header_gap = 6,
    panel_row_gap = 30,
    row_gap = 2,
    col_gap = 34,
)

# ╔═╡ 00000001-0000-4000-8000-000000000010
begin
    struct LegendEntry
        label::String
        color::String
        alpha::Float64
        kind::Int   # 0 = line, 1 = box, 2 = dot
        style::Int  # 0 = solid, 1 = dash, 2 = dot
        lw::Float64
    end

    function le_line(label::String, color::String; alpha::Float64 = 1.0, style::Int = 0, lw::Float64 = 3.4)::LegendEntry
        return LegendEntry(label, color, alpha, 0, style, lw)
    end

    function le_box(label::String, color::String; alpha::Float64 = 1.0)::LegendEntry
        return LegendEntry(label, color, alpha, 1, 0, 0.0)
    end

    function le_dot(label::String, color::String; alpha::Float64 = 1.0)::LegendEntry
        return LegendEntry(label, color, alpha, 2, 0, 0.0)
    end

    function b64_val(c::UInt8)::Int
        if c >= UInt8('A') && c <= UInt8('Z')
            return Int(c - UInt8('A'))
        elseif c >= UInt8('a') && c <= UInt8('z')
            return Int(c - UInt8('a')) + 26
        elseif c >= UInt8('0') && c <= UInt8('9')
            return Int(c - UInt8('0')) + 52
        elseif c == UInt8('+')
            return 62
        else
            return 63
        end
    end

    function decode_vec(p)::Vector{Float64}
        s::String = p.s
        n::Int = p.n
        vmin::Float64 = p.vmin
        vmax::Float64 = p.vmax
        cu = codeunits(s)
        out = Vector{Float64}(undef, n)
        scale = (vmax - vmin) / 262143.0
        for i in 1:n
            b1 = b64_val(cu[3 * i - 2])
            b2 = b64_val(cu[3 * i - 1])
            b3 = b64_val(cu[3 * i])
            q = (b1 << 12) | (b2 << 6) | b3
            out[i] = vmin + Float64(q) * scale
        end
        return out
    end

    function decode_mat12(p)::Matrix{Float64}
        s::String = p.s
        nx::Int = p.nx
        ny::Int = p.ny
        vmin::Float64 = p.vmin
        vmax::Float64 = p.vmax
        cu = codeunits(s)
        out = Matrix{Float64}(undef, nx, ny)
        scale = (vmax - vmin) / 4095.0
        n = nx * ny
        for i in 1:n
            hi = b64_val(cu[2 * i - 1])
            lo = b64_val(cu[2 * i])
            out[i] = vmin + Float64((hi << 6) | lo) * scale
        end
        return out
    end

    function decode_mat18(p)::Matrix{Float64}
        s::String = p.s
        nx::Int = p.nx
        ny::Int = p.ny
        vmin::Float64 = p.vmin
        vmax::Float64 = p.vmax
        cu = codeunits(s)
        out = Matrix{Float64}(undef, nx, ny)
        scale = (vmax - vmin) / 262143.0
        n = nx * ny
        for i in 1:n
            b1 = b64_val(cu[3 * i - 2])
            b2 = b64_val(cu[3 * i - 1])
            b3 = b64_val(cu[3 * i])
            out[i] = vmin + Float64((b1 << 12) | (b2 << 6) | b3) * scale
        end
        return out
    end

    function bin_color(k::Int)::String
        if k == 1
            return FIG_STYLE.bin1
        elseif k == 2
            return FIG_STYLE.bin2
        elseif k == 3
            return FIG_STYLE.bin3
        else
            return FIG_STYLE.bin4
        end
    end

    function add_panel_header!(fig::Figure, title_row::Int, col::Int, title::String, subtitle::String)
        Label(
            fig[title_row, col],
            title;
            fontsize = FIG_STYLE.title_fs,
            font = :bold,
            color = FIG_STYLE.text,
            halign = :left,
            valign = :bottom,
            tellwidth = false,
            tellheight = false,
        )
        Label(
            fig[title_row + 1, col],
            subtitle;
            fontsize = FIG_STYLE.subtitle_fs,
            color = FIG_STYLE.subtitle,
            halign = :left,
            valign = :top,
            tellwidth = false,
            tellheight = false,
        )
        return nothing
    end

    function add_panel_header_span!(fig::Figure, title_row::Int, col_lo::Int, col_hi::Int, title::String, subtitle::String)
        Label(
            fig[title_row, col_lo:col_hi],
            title;
            fontsize = FIG_STYLE.title_fs,
            font = :bold,
            color = FIG_STYLE.text,
            halign = :left,
            valign = :bottom,
            tellwidth = false,
            tellheight = false,
        )
        Label(
            fig[title_row + 1, col_lo:col_hi],
            subtitle;
            fontsize = FIG_STYLE.subtitle_fs,
            color = FIG_STYLE.subtitle,
            halign = :left,
            valign = :top,
            tellwidth = false,
            tellheight = false,
        )
        return nothing
    end

    function weight_hex(w::Float64)::String
        t = clamp(w, 0.0, 1.0)
        r = round(Int, 238.0 + t * (21.0 - 238.0))
        g = round(Int, 242.0 + t * (128.0 - 242.0))
        b = round(Int, 246.0 + t * (61.0 - 246.0))
        return @sprintf("#%02x%02x%02x", r, g, b)
    end

    function lcg_next(state::UInt64)::Tuple{UInt64, Float64}
        ns = state * UInt64(6364136223846793005) + UInt64(1442695040888963407)
        u = Float64((ns >> 11) & UInt64(0x001fffffffffffff)) / 9007199254740992.0
        return (ns, max(u, 1.0e-12))
    end

    function sample_poisson(state::UInt64, lam::Float64)::Tuple{UInt64, Float64}
        if lam <= 0.0
            return (state, 0.0)
        elseif lam < 30.0
            L = exp(-lam)
            k = 0
            p = 1.0
            st = state
            while true
                k += 1
                st, u = lcg_next(st)
                p *= u
                if p <= L
                    return (st, Float64(k - 1))
                end
            end
        else
            # Box-Muller normal approximation (virtually exact for Poisson lam >= 30).
            st1, u1 = lcg_next(state)
            st2, u2 = lcg_next(st1)
            z = sqrt(-2.0 * log(u1)) * cos(2.0 * pi * u2)
            return (st2, max(0.0, round(lam + sqrt(lam) * z)))
        end
    end

    function quad3d!(ax::Axis3, p1::Tuple{Float64, Float64, Float64}, p2::Tuple{Float64, Float64, Float64}, p3::Tuple{Float64, Float64, Float64}, p4::Tuple{Float64, Float64, Float64}, hex_col::String, alpha::Float64)
        X = [p1[1] p2[1]; p4[1] p3[1]]
        Y = [p1[2] p2[2]; p4[2] p3[2]]
        Z = [p1[3] p2[3]; p4[3] p3[3]]
        if alpha < 0.999
            surface!(ax, X, Y, Z; color = (hex_col, alpha))
        else
            surface!(ax, X, Y, Z; color = hex_col)
        end
        return nothing
    end

    function cylinder3d!(ax::Axis3, cx::Float64, cy::Float64, r::Float64, z0::Float64, z1::Float64, wall_col::String, cap_col::String, edge_col::String, n_seg::Int)
        Xw = Matrix{Float64}(undef, n_seg, 2)
        Yw = Matrix{Float64}(undef, n_seg, 2)
        Zw = Matrix{Float64}(undef, n_seg, 2)
        Xt = Matrix{Float64}(undef, n_seg, 2)
        Yt = Matrix{Float64}(undef, n_seg, 2)
        Zt = Matrix{Float64}(undef, n_seg, 2)
        ex = Vector{Float64}(undef, n_seg)
        ey = Vector{Float64}(undef, n_seg)
        ez = Vector{Float64}(undef, n_seg)
        for i in 1:n_seg
            t = 2.0 * pi * Float64(i - 1) / Float64(n_seg - 1)
            px = cx + r * cos(t)
            py = cy + r * sin(t)
            Xw[i, 1] = px; Xw[i, 2] = px
            Yw[i, 1] = py; Yw[i, 2] = py
            Zw[i, 1] = z0; Zw[i, 2] = z1
            Xt[i, 1] = cx; Xt[i, 2] = px
            Yt[i, 1] = cy; Yt[i, 2] = py
            Zt[i, 1] = z1; Zt[i, 2] = z1
            ex[i] = px; ey[i] = py; ez[i] = z1 + 0.05
        end
        surface!(ax, Xw, Yw, Zw; color = wall_col)
        surface!(ax, Xt, Yt, Zt; color = cap_col)
        lines!(ax, ex, ey, ez; color = edge_col, linewidth = 1.4)
        return nothing
    end

    function rod_cap3d!(ax::Axis3, cx::Float64, cy::Float64, r::Float64, z_top::Float64, cap_col::String, edge_col::String)
        n_seg = 18
        Xt = Matrix{Float64}(undef, n_seg, 2)
        Yt = Matrix{Float64}(undef, n_seg, 2)
        Zt = Matrix{Float64}(undef, n_seg, 2)
        ex = Vector{Float64}(undef, n_seg)
        ey = Vector{Float64}(undef, n_seg)
        ez = Vector{Float64}(undef, n_seg)
        for i in 1:n_seg
            t = 2.0 * pi * Float64(i - 1) / Float64(n_seg - 1)
            px = cx + r * cos(t)
            py = cy + r * sin(t)
            Xt[i, 1] = cx; Xt[i, 2] = px
            Yt[i, 1] = cy; Yt[i, 2] = py
            Zt[i, 1] = z_top; Zt[i, 2] = z_top
            ex[i] = px; ey[i] = py; ez[i] = z_top + 0.06
        end
        surface!(ax, Xt, Yt, Zt; color = cap_col)
        lines!(ax, ex, ey, ez; color = edge_col, linewidth = 1.5)
        return nothing
    end

    function box3d!(ax::Axis3, x0::Float64, x1::Float64, y0::Float64, y1::Float64, z0::Float64, z1::Float64, top_col::String, side_col::String, edge_col::String, lw::Float64)
        quad3d!(ax, (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1), top_col, 1.0)
        quad3d!(ax, (x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1), side_col, 1.0)
        quad3d!(ax, (x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1), side_col, 1.0)
        quad3d!(ax, (x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1), side_col, 1.0)
        quad3d!(ax, (x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1), side_col, 1.0)
        lines!(ax, [x0, x1, x1, x0, x0], [y0, y0, y1, y1, y0], [z1 + 0.004, z1 + 0.004, z1 + 0.004, z1 + 0.004, z1 + 0.004]; color = edge_col, linewidth = lw)
        lines!(ax, [x0, x1, x1, x0, x0], [y0, y0, y1, y1, y0], [z0, z0, z0, z0, z0]; color = edge_col, linewidth = lw * 0.7)
        lines!(ax, [x0, x0], [y0, y0], [z0, z1]; color = edge_col, linewidth = lw * 0.8)
        lines!(ax, [x1, x1], [y0, y0], [z0, z1]; color = edge_col, linewidth = lw * 0.8)
        lines!(ax, [x1, x1], [y1, y1], [z0, z1]; color = edge_col, linewidth = lw * 0.8)
        lines!(ax, [x0, x0], [y1, y1], [z0, z1]; color = edge_col, linewidth = lw * 0.8)
        return nothing
    end

    function draw_pill_box!(ax::Axis, x0::Float64, x1::Float64, y0::Float64, y1::Float64)
        poly!(
            ax,
            [(x0, y0), (x1, y0), (x1, y1), (x0, y1)];
            color = (FIG_STYLE.pill_bg_hex, FIG_STYLE.pill_bg_alpha),
            strokecolor = (FIG_STYLE.pill_border_hex, FIG_STYLE.pill_border_alpha),
            strokewidth = 1.6,
        )
        return nothing
    end

    function draw_legend_pill!(
        ax::Axis,
        x0::Float64,
        x1::Float64,
        y0::Float64,
        y1::Float64,
        entries::Vector{LegendEntry};
        ncols::Int = 1,
        xlog::Bool = false,
        ylog::Bool = false,
        fontsize::Int = 19,
    )
        draw_pill_box!(ax, x0, x1, y0, y1)
        lx0 = xlog ? log10(x0) : x0
        lx1 = xlog ? log10(x1) : x1
        ly0 = ylog ? log10(y0) : y0
        ly1 = ylog ? log10(y1) : y1
        n = length(entries)
        nrows = cld(n, ncols)
        for idx in 1:n
            e = entries[idx]
            r = cld(idx, ncols)
            c = mod1(idx, ncols)
            fy = nrows == 1 ? 0.5 : (0.76 - Float64(r - 1) * (0.52 / Float64(nrows - 1)))
            col_w = 1.0 / Float64(ncols)
            fx_left = Float64(c - 1) * col_w + 0.04
            fx_sw_end = fx_left + (ncols == 1 ? 0.11 : 0.072)
            fx_txt = fx_sw_end + 0.024

            xl = xlog ? exp10(lx0 + fx_left * (lx1 - lx0)) : (x0 + fx_left * (x1 - x0))
            xr = xlog ? exp10(lx0 + fx_sw_end * (lx1 - lx0)) : (x0 + fx_sw_end * (x1 - x0))
            xm = xlog ? exp10(lx0 + 0.5 * (fx_left + fx_sw_end) * (lx1 - lx0)) : (x0 + 0.5 * (fx_left + fx_sw_end) * (x1 - x0))
            xt = xlog ? exp10(lx0 + fx_txt * (lx1 - lx0)) : (x0 + fx_txt * (x1 - x0))
            yv = ylog ? exp10(ly0 + fy * (ly1 - ly0)) : (y0 + fy * (y1 - y0))

            if e.kind == 2
                scatter!(ax, [xm], [yv]; color = (e.color, e.alpha), markersize = 13)
            elseif e.kind == 1
                df = 0.13 / Float64(max(nrows, 1))
                yb0 = ylog ? exp10(ly0 + (fy - df) * (ly1 - ly0)) : (y0 + (fy - df) * (y1 - y0))
                yb1 = ylog ? exp10(ly0 + (fy + df) * (ly1 - ly0)) : (y0 + (fy + df) * (y1 - y0))
                poly!(ax, [(xl, yb0), (xr, yb0), (xr, yb1), (xl, yb1)]; color = (e.color, e.alpha), strokewidth = 0)
            else
                if e.style == 1
                    lines!(ax, [xl, xr], [yv, yv]; color = (e.color, e.alpha), linestyle = :dash, linewidth = e.lw)
                elseif e.style == 2
                    lines!(ax, [xl, xr], [yv, yv]; color = (e.color, e.alpha), linestyle = :dot, linewidth = e.lw)
                else
                    lines!(ax, [xl, xr], [yv, yv]; color = (e.color, e.alpha), linewidth = e.lw)
                end
            end
            text!(ax, xt, yv; text = e.label, align = (:left, :center), fontsize = fontsize, color = FIG_STYLE.text)
        end
        return nothing
    end

    function smooth3(v::Vector{Float64})::Vector{Float64}
        n = length(v)
        out = Vector{Float64}(undef, n)
        for i in 1:n
            if i == 1
                out[i] = 0.5 * (v[1] + v[min(2, n)])
            elseif i == n
                out[i] = 0.5 * (v[max(1, n - 1)] + v[n])
            else
                out[i] = 0.25 * v[i - 1] + 0.5 * v[i] + 0.25 * v[i + 1]
            end
        end
        return out
    end

    function box_smooth(v::Vector{Float64}, width::Int)::Vector{Float64}
        n = length(v)
        hw = width ÷ 2
        out = Vector{Float64}(undef, n)
        for i in 1:n
            lo = max(1, i - hw)
            hi = min(n, i + hw)
            s = 0.0
            for j in lo:hi
                s += v[j]
            end
            out[i] = s / Float64(hi - lo + 1)
        end
        return out
    end

    function synth_vmi_hu(w::Matrix{Float64}, a::Matrix{Float64}, f1e::Float64, f2e::Float64)::Matrix{Float64}
        nx, ny = size(w)
        out = Matrix{Float64}(undef, nx, ny)
        cx = Float64(nx + 1) * 0.5
        cy = Float64(ny + 1) * 0.5
        r2_max = (0.485 * Float64(min(nx, ny)))^2
        inv_f2 = 1.0 / f2e
        for j in 1:ny
            dy = Float64(j) - cy
            dy2 = dy * dy
            for i in 1:nx
                dx = Float64(i) - cx
                if dx * dx + dy2 > r2_max
                    out[i, j] = -1024.0
                else
                    out[i, j] = 1000.0 * ((f1e * a[i, j] + f2e * w[i, j]) * inv_f2 - 1.0)
                end
            end
        end
        return out
    end
end

# ╔═╡ 10000001-0000-4000-8000-000000000001
md"""
# 1. Digital Phantoms and Simulated Scanner Measurements

Every figure in this walkthrough uses realistic simulated four-bin photon-counting CT acquisitions (**Siemens NAEOTOM Alpha**) on two digital phantoms:
1. **Gammex 472 calibration phantom** (16 material inserts including iodine `2–20 mg/mL`, calcium `50–300 mg/mL`, solid water, adipose, and blood) on a `350 mm` field of view (`0.4 mm` slices).
2. **XCAT 3.0 adult male chest phantom** (arterial phase, `15.5 mg/mL` iodinated coronary arteries and calcified LAD plaque) on a `200 mm` cardiac field of view (`0.39 mm` pixels, `0.4 mm` slices).

| Setting | Value Used (Exact Paper Configuration) |
|---|---|
| **Detector & energy bins** | Cadmium telluride (CdTe), 4 energy bins (`20–35`, `35–55`, `55–70`, and `70+ keV`), pulse pile-up, charge sharing, and realistic pixel-to-pixel gain/threshold variation |
| **Scanner geometry** | Source to center: `610 mm` · Source to detector: `1113 mm` · Detector pixel size at center: `0.373 × 0.399 mm` · Focal spot: `0.4 × 0.5 mm` |
| **X-ray beam & rotation** | `140 kVp`, `0.9 mm` titanium + `3.0 mm` aluminum filtration, `1200` views per `0.5 s` rotation, `5 mm` beam width |
| **Radiation dose** | Matched to physical clinical scan at **`10.12 mGy`** CTDIvol |
| **Reconstruction grids** | Gammex 472: `512 × 512` (`350 mm` FOV, `0.4 mm` slices) · XCAT Heart: `512 × 512` (`200 mm` cardiac FOV, `0.4 mm` slices) |
| **Fitted FDK pair windows** | Composite ``W_M``: cutoff `0.50`, steepness `2.0` · Complement ``W_\perp``: cutoff `0.45`, steepness `6.0` (the **only** setting fitted per scanner) |
"""

# ╔═╡ 1a010002-1000-4000-8000-000000000001
let
    d = SEC1_DATA
    g_hu = decode_mat12(d.gammex_70)
    c_hu = decode_mat12(d.cardiac_70)
    z_hu = decode_mat12(d.cardiac_zoom_70)

    fig = Figure(size = (1460, 620), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Calibration Phantom", "16 Calcium, Iodine, Water Rods")
    add_panel_header!(fig, 1, 2, "B. Human Chest Phantom", "Heart Section (Box = Close-Up)")
    add_panel_header!(fig, 1, 3, "C. Coronary Close-Up", "Vessel Lumen and Plaque")

    ax1 = Axis(fig[4, 1]; aspect = DataAspect())
    heatmap!(ax1, g_hu; colormap = :grays, colorrange = (-300.0, 600.0))
    hidedecorations!(ax1)

    ax2 = Axis(fig[4, 2]; aspect = DataAspect())
    heatmap!(ax2, c_hu; colormap = :grays, colorrange = (-300.0, 600.0))
    lines!(
        ax2,
        [d.bx0, d.bx1, d.bx1, d.bx0, d.bx0],
        [d.by0, d.by0, d.by1, d.by1, d.by0];
        color = FIG_STYLE.ray,
        linewidth = 3.0,
    )
    hidedecorations!(ax2)

    ax3 = Axis(fig[4, 3]; aspect = DataAspect())
    hm = heatmap!(ax3, z_hu; colormap = :grays, colorrange = (-200.0, 700.0))
    hidedecorations!(ax3)

    Colorbar(
        fig[4, 4],
        hm;
        label = "CT Number at 70 keV (HU)",
        labelsize = FIG_STYLE.label_fs,
        ticklabelsize = FIG_STYLE.tick_fs,
    )

    rowsize!(fig.layout, 1, Fixed(FIG_STYLE.title_h))
    rowsize!(fig.layout, 2, Fixed(FIG_STYLE.subtitle_h))
    rowsize!(fig.layout, 3, Fixed(FIG_STYLE.header_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 1a010003-1000-4000-8000-000000000001
let
    d = SEC1_DATA
    nc = d.nc
    col_grid = Float64[1.0 + Float64(nc - 1) * Float64(i - 1) / 179.0 for i in 1:180]
    angle_grid = Float64[360.0 * Float64(j - 1) / 179.0 for j in 1:180]
    bin_titles = ("Bin 1 (20-35 keV)", "Bin 2 (35-55 keV)", "Bin 3 (55-70 keV)", "Bin 4 (70+ keV)")
    panel_letters = ("A", "B", "C", "D")
    sinos = (d.sino_b1, d.sino_b2, d.sino_b3, d.sino_b4)
    sino_pos = ((1, 4, 1), (1, 4, 2), (6, 9, 1), (6, 9, 2))

    fig = Figure(size = (1460, 1280), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    for k in 1:4
        hdr_row, ax_row, col = sino_pos[k]
        add_panel_header!(fig, hdr_row, col, panel_letters[k] * ". " * bin_titles[k], "Measured X-Ray Attenuation")
        ax = Axis(
            fig[ax_row, col];
            xlabel = ax_row == 9 ? "Detector Position" : "",
            ylabel = col == 1 ? "Gantry Angle (Deg)" : "",
            yticks = [0.0, 90.0, 180.0, 270.0, 360.0],
            xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
            xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
            xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
            xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
            spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
            xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
        )
        heatmap!(ax, col_grid, angle_grid, decode_mat12(sinos[k]); colormap = :viridis)
    end

    # Full-width bottom panel: detected photons at 180 deg (log scale) with white-haloed dashed noise-free reference.
    add_panel_header_span!(
        fig, 11, 1, 2,
        "E. Detected Photons at One Angle (180°): Calibration Phantom",
        "Noisy Scan (Teal Lines) vs. Noise-Free Reference (Black Dashed, Log Scale)",
    )
    ax_prof = Axis(
        fig[14, 1:2];
        xlabel = "Detector Position (Center Row)",
        ylabel = "Detected Photons",
        yscale = log10,
        yticks = ([10.0, 100.0, 1000.0, 10000.0], ["10", "100", "1,000", "10,000"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    y1s = (decode_vec(d.y1_b1), decode_vec(d.y1_b2), decode_vec(d.y1_b3), decode_vec(d.y1_b4))
    y0s = (decode_vec(d.y0_b1), decode_vec(d.y0_b2), decode_vec(d.y0_b3), decode_vec(d.y0_b4))
    n_p = length(y1s[1])
    cols = Float64[1.0 + 2.0 * Float64(i - 1) for i in 1:n_p]
    y_max = 0.0
    for k in 1:4
        yk1 = Float64[max(y1s[k][i], 1.0) for i in 1:n_p]
        yk0 = Float64[max(y0s[k][i], 1.0) for i in 1:n_p]
        y_max = max(y_max, maximum(yk1), maximum(yk0))
        lines!(ax_prof, cols, yk1; color = (bin_color(k), 0.48), linewidth = 1.8)
        lines!(ax_prof, cols, yk0; color = ("#ffffff", 0.88), linewidth = 4.2)
        lines!(ax_prof, cols, yk0; color = FIG_STYLE.text, linestyle = :dash, linewidth = 2.2)
    end
    yE_lo = 4.0
    yE_hi = max(y_max * 10.0, 45000.0)
    ylims!(ax_prof, yE_lo, yE_hi)
    xlims!(ax_prof, 1.0, Float64(nc))

    draw_pill_box!(ax_prof, 0.025 * Float64(nc), 0.96 * Float64(nc), 0.16 * yE_hi, 0.88 * yE_hi)
    leg_x = (0.04, 0.36, 0.68, 0.04, 0.36)
    leg_y = (0.56, 0.56, 0.56, 0.27, 0.27)
    leg_l = (bin_titles[1], bin_titles[2], bin_titles[3], bin_titles[4], "Noise-Free Reference")
    leg_c = (FIG_STYLE.bin1, FIG_STYLE.bin2, FIG_STYLE.bin3, FIG_STYLE.bin4, FIG_STYLE.text)
    for idx in 1:5
        x0 = leg_x[idx] * Float64(nc)
        y0 = leg_y[idx] * yE_hi
        if idx == 5
            lines!(ax_prof, [x0, x0 + 0.045 * Float64(nc)], [y0, y0]; color = leg_c[idx], linestyle = :dash, linewidth = 3.5)
        else
            lines!(ax_prof, [x0, x0 + 0.045 * Float64(nc)], [y0, y0]; color = leg_c[idx], linewidth = 3.5)
        end
        text!(ax_prof, x0 + 0.055 * Float64(nc), y0; text = leg_l[idx], align = (:left, :center), fontsize = FIG_STYLE.legend_fs, color = FIG_STYLE.text)
    end

    for r in (1, 6, 11)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowsize!(fig.layout, 10, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 1b010001-1000-4000-8000-000000000001
md"""
!!! tip "Section 1 Checkpoint: What We Built and Why It Matters"
    - **Our end goal for the whole notebook:** Turn noisy multi-energy X-ray counts into clean, sharp Virtual Monoenergetic Images (VMIs) without blurring fine edges (like small coronary arteries) and using the exact same algorithm for every spectral CT scanner.
    - **What we just built in Section 1:** Two realistic digital test objects (a calibration rod phantom and a human heart phantom with coronary plaque) scanned **once** with the paper's exact four-bin photon-counting CT scanner model, saving both the realistic noisy counts and the ideal noise-free reference on disk.
    - **Where we go next (Section 2):** Before we can denoise those raw counts, we need to understand three things about them: how material paths create the four bin counts, how noisy those counts are, and how to separate **sharp anatomy** from **smooth spectral information**.
"""

# ╔═╡ 10000002-0000-4000-8000-000000000001
md"""
# 2. Expected Counts and Their Noise (Eqs. 1–5)

Before we can denoise any spectral CT scan, we need to understand **what the detector actually records** along a single X-ray beam and **how noisy those counts are**.

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figures 2A & 2B |
|---|---|---|
| **``\lambda_{ik}``** | **Expected photon count** along ray ``i`` in energy bin ``k`` (Eq. 1) | Colored bar heights in Fig. 2A Panel D |
| **``Y_{ik}``** | **Actual noisy photon count** recorded in one scan (Eq. 2) | Black dots vs. error whiskers in Fig. 2A Panel D |
| **``f_{1e}, f_{2e}``** | How strongly **iodine** (``f_1``) and **water** (``f_2``) absorb X-rays at energy ``e`` | Purple and blue curves in Fig. 2A Panel B |
| **``A_i, C_i``** | Total **iodine** (g/cm²) and **water** (g/cm²) along ray ``i`` | Subtitle of Fig. 2A Panel A |
| **``D_k``** | **Noise scale factor** (Variance / Expected Count) measured from air rays | Dashed horizontal line in Fig. 2B Panel A |
| **``T_i`` and ``p_{ik}``** | **Total photons** summed across all bins, and each bin's **energy share** | Fig. 2B Panels B & C |
"""

# ╔═╡ 2a010002-2000-4000-8000-000000000001
md"""
## 2.1 From One X-Ray Beam to Four Measured Counts (Eqs. 1 and 2)

Two equations describe how a physical path through the scanner turns into four noisy photon counts. First, **Eq. (1)** computes the expected number of photons ``\lambda_{ik}`` reaching detector energy bin ``k`` along ray ``i``:

```math
\lambda_{ik}(A_i, C_i) = \sum_{e=1}^{N_E} q_{ike} \exp\!\left[-f_{1e} A_i - f_{2e} C_i\right] \qquad \text{(Eq. 1)}
```

Second, **Eq. (2)** models the random arrival of those photons as independent Poisson counting around ``\lambda_{ik}``:

```math
Y_{ik} \sim \operatorname{Poisson}(\lambda_{ik}) \qquad \text{(Eq. 2)}
```

Drag the two sliders below to move the X-ray beam across the Gammex 472 phantom or inject extra iodine along the path!
"""

# ╔═╡ 2a010003-2000-4000-8000-000000000001
md"""
**Aim X-Ray Beam Across Scanner (Channel):** $(@bind sec2_ray_col Slider(220:8:1160, default = 460, show_value = true))

**Inject Extra Iodine Along Ray (mg/cm²):** $(@bind sec2_extra_iodine Slider(0:20:300, default = 0, show_value = true))
"""

# ╔═╡ 2a010004-2000-4000-8000-000000000001
let
    d = SEC2A_DATA
    col = clamp(Int(sec2_ray_col), 220, 1160)
    slot = clamp(div(col - 220, 8) + 1, 1, 118)
    extra_I = Float64(sec2_extra_iodine) / 1000.0

    E = decode_vec(d.E)
    μI = decode_vec(d.μI)
    μW = decode_vec(d.μW)
    A_vec = decode_vec(d.A_row)
    C_vec = decode_vec(d.C_row)
    A = max(A_vec[col], 0.0) + extra_I
    C = max(C_vec[col], 0.0)

    nE = length(E)
    trans = Vector{Float64}(undef, nE)
    for e in 1:nE
        trans[e] = exp(-μI[e] * A - μW[e] * C)
    end

    # Extract exact 4-bin spectral response q_ike at this detector channel.
    q1 = Vector{Float64}(undef, nE)
    q2 = Vector{Float64}(undef, nE)
    q3 = Vector{Float64}(undef, nE)
    q4 = Vector{Float64}(undef, nE)
    if d.Φ_is_1col
        q1 = decode_vec(d.Φ_b1)
        q2 = decode_vec(d.Φ_b2)
        q3 = decode_vec(d.Φ_b3)
        q4 = decode_vec(d.Φ_b4)
    else
        m1 = decode_mat18(d.Φ_b1)
        m2 = decode_mat18(d.Φ_b2)
        m3 = decode_mat18(d.Φ_b3)
        m4 = decode_mat18(d.Φ_b4)
        for e in 1:nE
            q1[e] = m1[slot, e]
            q2[e] = m2[slot, e]
            q3[e] = m3[slot, e]
            q4[e] = m4[slot, e]
        end
    end

    ex1 = Vector{Float64}(undef, nE)
    ex2 = Vector{Float64}(undef, nE)
    ex3 = Vector{Float64}(undef, nE)
    ex4 = Vector{Float64}(undef, nE)
    ent = Vector{Float64}(undef, nE)
    λ1 = 0.0; λ2 = 0.0; λ3 = 0.0; λ4 = 0.0
    for e in 1:nE
        ex1[e] = q1[e] * trans[e]; λ1 += ex1[e]
        ex2[e] = q2[e] * trans[e]; λ2 += ex2[e]
        ex3[e] = q3[e] * trans[e]; λ3 += ex3[e]
        ex4[e] = q4[e] * trans[e]; λ4 += ex4[e]
        ent[e] = q1[e] + q2[e] + q3[e] + q4[e]
    end
    λs = [λ1, λ2, λ3, λ4]
    y1s = [decode_vec(d.y1_b1)[col], decode_vec(d.y1_b2)[col], decode_vec(d.y1_b3)[col], decode_vec(d.y1_b4)[col]]

    # Exact gantry fan-beam geometry at view_mid.
    sx = d.src_x
    sy = d.src_y
    n_arc = 80
    arc_x = Vector{Float64}(undef, n_arc)
    arc_y = Vector{Float64}(undef, n_arc)
    for k in 1:n_arc
        cf = 1.0 + Float64(d.nc - 1) * Float64(k - 1) / Float64(n_arc - 1)
        γ = (cf - d.col_c) * d.px_over_sad
        arc_x[k] = sx + d.sdd_cm * (cos(γ) * d.d0_x + sin(γ) * d.u0_x)
        arc_y[k] = sy + d.sdd_cm * (cos(γ) * d.d0_y + sin(γ) * d.u0_y)
    end
    γ_ray = (Float64(col) - d.col_c) * d.px_over_sad
    rx = sx + d.sdd_cm * (cos(γ_ray) * d.d0_x + sin(γ_ray) * d.u0_x)
    ry = sy + d.sdd_cm * (cos(γ_ray) * d.d0_y + sin(γ_ray) * d.u0_y)

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    # Panel A: 2D CT gantry with Gammex phantom and orange ray.
    add_panel_header!(
        fig, 1, 1,
        "A. X-Ray Beam in Scanner",
        @sprintf("Path: %.1f cm Water, %.0f mg/cm² Iodine", C, 1000.0 * A),
    )
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    ring_x = Float64[68.0 * cos(2.0 * pi * Float64(k) / 120.0) for k in 0:120]
    ring_y = Float64[68.0 * sin(2.0 * pi * Float64(k) / 120.0) for k in 0:120]
    lines!(axA, ring_x, ring_y; color = FIG_STYLE.gray_light, linewidth = 6.0)
    fan_pts = Vector{Tuple{Float64, Float64}}(undef, n_arc + 1)
    fan_pts[1] = (sx, sy)
    for k in 1:n_arc
        fan_pts[k + 1] = (arc_x[k], arc_y[k])
    end
    poly!(axA, fan_pts; color = (FIG_STYLE.gray_light, 0.38), strokewidth = 0)
    ph_mat = decode_mat12(d.ph_hu)
    for j in 1:size(ph_mat, 2), i in 1:size(ph_mat, 1)
        if ph_mat[i, j] <= -900.0
            ph_mat[i, j] = NaN
        end
    end
    xs_ph = Float64[-17.5 + 35.0 * Float64(i - 1) / 127.0 for i in 1:128]
    heatmap!(axA, xs_ph, xs_ph, ph_mat; colormap = :grays, colorrange = (-300.0, 600.0))
    lines!(axA, arc_x, arc_y; color = FIG_STYLE.gray_dark, linewidth = 9.0)
    lines!(axA, [sx, rx], [sy, ry]; color = FIG_STYLE.ray, linewidth = 4.2)
    scatter!(axA, [rx], [ry]; color = FIG_STYLE.ray, markersize = 18)
    scatter!(axA, [sx], [sy]; marker = :rect, color = FIG_STYLE.text, markersize = 26)
    scatter!(axA, [sx], [sy]; marker = :circle, color = FIG_STYLE.ray, markersize = 10)
    y_tube = sy >= 0.0 ? 74.0 : -74.0
    draw_pill_box!(axA, sx - 25.0, sx + 25.0, y_tube - 6.0, y_tube + 6.0)
    text!(axA, sx, y_tube; text = "X-Ray Tube", align = (:center, :center), fontsize = FIG_STYLE.legend_fs, font = :bold, color = FIG_STYLE.text)
    mx = arc_x[40]; my = arc_y[40]
    y_arc = my >= 0.0 ? 74.0 : -74.0
    draw_pill_box!(axA, mx - 42.0, mx + 42.0, y_arc - 6.0, y_arc + 6.0)
    text!(axA, mx, y_arc; text = "4-Bin Detector Arc", align = (:center, :center), fontsize = FIG_STYLE.legend_fs, font = :bold, color = FIG_STYLE.gray_dark)
    xlims!(axA, -84.0, 84.0)
    ylims!(axA, -84.0, 84.0)

    # Panel B: Material absorption curves + super subtle full-height 4-bin teal bands.
    add_panel_header!(fig, 1, 2, "B. Material Absorption (Eq. 1)", "Iodine Jumps at 33.2 keV; Water Is Smooth")
    axB = Axis(
        fig[4, 2];
        xlabel = "X-Ray Energy (keV)", ylabel = "Absorption (cm²/g)",
        yscale = log10,
        xticks = [20.0, 40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        yticks = ([0.1, 1.0, 10.0, 100.0], ["0.1", "1", "10", "100"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    be = [20.0, 35.0, 55.0, 70.0, 140.0]
    ba = [0.16, 0.12, 0.10, 0.08]
    bl = ["B1", "B2", "B3", "B4"]
    for k in 1:4
        vspan!(axB, be[k], be[k + 1]; color = (bin_color(k), ba[k]))
        text!(axB, 0.5 * (be[k] + be[k + 1]), 0.100; text = bl[k], align = (:center, :center), fontsize = 16, font = :bold, color = FIG_STYLE.gray_dark)
    end
    vlines!(axB, 35.0; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 1.6)
    vlines!(axB, 55.0; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 1.6)
    vlines!(axB, 70.0; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 1.6)
    Ek = Float64[]; Ik = Float64[]; Wk = Float64[]
    for e in 1:nE
        if E[e] >= 18.0 && E[e] <= 140.0
            push!(Ek, E[e]); push!(Ik, μI[e]); push!(Wk, μW[e])
        end
    end
    lines!(axB, Ek, Ik; color = FIG_STYLE.iodine, linewidth = 3.8)
    lines!(axB, Ek, Wk; color = FIG_STYLE.water, linewidth = 3.8)
    draw_pill_box!(axB, 46.0, 134.0, 16.0, 68.0)
    text!(axB, 90.0, 33.0; text = "Iodine (f₁)\nK-Edge 33.2 keV", align = (:center, :center), fontsize = FIG_STYLE.legend_fs, font = :bold, color = FIG_STYLE.iodine)
    draw_pill_box!(axB, 78.0, 126.0, 0.32, 0.92)
    text!(axB, 102.0, 0.54; text = "Water (f₂)", align = (:center, :center), fontsize = FIG_STYLE.legend_fs, font = :bold, color = FIG_STYLE.water)
    xlims!(axB, 18.0, 140.0)
    ylims!(axB, 0.08, 120.0)

    # Panel C: Exiting photon spectrum by energy bin vs. entering beam shape.
    add_panel_header!(fig, 6, 1, "C. Exiting Spectrum (Eq. 1)", "Colored Area = Photons per Bin; Dashed = Entering")
    axC = Axis(
        fig[9, 1];
        xlabel = "X-Ray Energy (keV)", ylabel = "Exiting Photons per keV",
        xticks = [20.0, 40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    s1 = smooth3(ex1); s2 = smooth3(ex2); s3 = smooth3(ex3); s4 = smooth3(ex4)
    s_ent = smooth3(ent)
    ymax_c = max(maximum(s1), maximum(s2), maximum(s3), maximum(s4), 1.0e-6)
    ent_max = max(maximum(s_ent), 1.0e-6)
    ent_scaled = Float64[0.58 * ymax_c * s_ent[e] / ent_max for e in 1:nE]
    zeros_e = zeros(Float64, nE)
    lines!(axC, E, ent_scaled; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 2.6)
    vlines!(axC, 33.2; color = FIG_STYLE.iodine, linestyle = :dot, linewidth = 2.6)
    band!(axC, E, zeros_e, s1; color = (FIG_STYLE.bin1, 0.36)); lines!(axC, E, s1; color = FIG_STYLE.bin1, linewidth = 2.2)
    band!(axC, E, zeros_e, s2; color = (FIG_STYLE.bin2, 0.36)); lines!(axC, E, s2; color = FIG_STYLE.bin2, linewidth = 2.2)
    band!(axC, E, zeros_e, s3; color = (FIG_STYLE.bin3, 0.36)); lines!(axC, E, s3; color = FIG_STYLE.bin3, linewidth = 2.2)
    band!(axC, E, zeros_e, s4; color = (FIG_STYLE.bin4, 0.36)); lines!(axC, E, s4; color = FIG_STYLE.bin4, linewidth = 2.2)
    yC_top = 1.48 * ymax_c
    draw_legend_pill!(
        axC, 36.0, 138.0, 0.98 * ymax_c, 1.43 * ymax_c,
        LegendEntry[
            le_line("Entering Beam (Air)", FIG_STYLE.muted; style = 1, lw = 2.6),
            le_line("Iodine Edge (33.2)", FIG_STYLE.iodine; style = 2, lw = 2.6),
            le_box("Bin 1 (20-35 keV)", FIG_STYLE.bin1),
            le_box("Bin 2 (35-55 keV)", FIG_STYLE.bin2),
            le_box("Bin 3 (55-70 keV)", FIG_STYLE.bin3),
            le_box("Bin 4 (70+ keV)", FIG_STYLE.bin4),
        ];
        ncols = 2, fontsize = 17,
    )
    xlims!(axC, 20.0, 140.0)
    ylims!(axC, 0.0, yC_top)

    # Panel D: Expected counts (bars) + ±√λ whiskers + noisy scan dots.
    add_panel_header!(fig, 6, 2, "D. Expected vs. Noisy Counts", "Bars: Eq. 1 | Whiskers: ±√λ (Eq. 2) | Dots: Scan")
    axD = Axis(
        fig[9, 2];
        xlabel = "Energy Bin (20-35, 35-55, 55-70, 70+ keV)", ylabel = "Photons per Ray",
        xticks = ([1.0, 2.0, 3.0, 4.0], ["Bin 1", "Bin 2", "Bin 3", "Bin 4"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    for k in 1:4
        xk = Float64(k)
        poly!(axD, [(xk - 0.30, 0.0), (xk + 0.30, 0.0), (xk + 0.30, λs[k]), (xk - 0.30, λs[k])]; color = bin_color(k), strokewidth = 0)
        sd = sqrt(max(λs[k], 0.0))
        lo = max(λs[k] - sd, 0.0)
        hi = λs[k] + sd
        lines!(axD, [xk, xk], [lo, hi]; color = FIG_STYLE.text, linewidth = 2.6)
        lines!(axD, [xk - 0.14, xk + 0.14], [lo, lo]; color = FIG_STYLE.text, linewidth = 2.6)
        lines!(axD, [xk - 0.14, xk + 0.14], [hi, hi]; color = FIG_STYLE.text, linewidth = 2.6)
    end
    show_dots = (sec2_extra_iodine == 0)
    if show_dots
        scatter!(axD, [1.0, 2.0, 3.0, 4.0], y1s; color = FIG_STYLE.text, markersize = 13)
    end
    yD_data = max(maximum(λs) + sqrt(maximum(λs)), show_dots ? maximum(y1s) : 0.0, 10.0)
    for k in 1:4
        xk = Float64(k)
        top_k = max(λs[k] + sqrt(max(λs[k], 0.0)), show_dots ? y1s[k] : 0.0)
        text!(axD, xk, top_k + 0.04 * yD_data; text = @sprintf("%.0f", λs[k]), align = (:center, :bottom), fontsize = 19, font = :bold, color = FIG_STYLE.text)
    end
    yD_top = 1.44 * yD_data
    draw_legend_pill!(
        axD, 0.55, 4.45, 1.12 * yD_data, 1.40 * yD_data,
        LegendEntry[
            le_box("Expected (Eq. 1)", FIG_STYLE.bin3),
            le_line("±√λ Spread (Eq. 2)", FIG_STYLE.text; lw = 2.8),
            le_dot("Noisy Scan", FIG_STYLE.text),
        ];
        ncols = 2, fontsize = 18,
    )
    xlims!(axD, 0.38, 4.62)
    ylims!(axD, 0.0, yD_top)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 2a010005-2000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 2A (Reading Eqs. 1 and 2 Visually)

Follow the figure from **Panel A** to **Panel D** to see every single piece of Eqs. (1) and (2) in action:

1. **Panel A: Where ``A_i`` and ``C_i`` come from.**
   Look at the bright orange line shooting from the **X-Ray Tube** at the top, straight through the phantom, down to one spot on the dark gray **4-Bin Detector Arc**. Everything the X-ray passes through along that line is summarized by the two numbers in Panel A's subtitle: the total **water** path ``C_i`` (in cm) and the total **iodine** path ``A_i`` (in mg/cm``^2``).
   *Try this:* Drag the first slider left and right. Watch the orange ray sweep across air (water drops to `0.0 cm`), through the solid-water cylinder (`20` to `33 cm`), and straight across bright calcium or iodine rods.

2. **Panel B: What ``f_{1e}`` and ``f_{2e}`` mean at each X-ray energy.**
   Read from left (low-energy X-rays, 20 keV) to right (high-energy X-rays, 140 keV). The blue **Water** curve (``f_{2e}``) gently slopes down. The purple **Iodine** curve (``f_{1e}``) is much stronger and leaps straight upward at **33.2 keV** (iodine's absorption edge). The subtle alternating gray zones and vertical dashed lines mark the scanner's four energy bins (20 to 35, 35 to 55, 55 to 70, and 70+ keV).

3. **Panel C: Multiplying ``q_{ike}`` by ``\exp[-f_{1e} A_i - f_{2e} C_i]``.**
   The faint dashed gray curve shows the **shape of the entering X-ray beam in air** (``q_{ike}``). As that beam travels through the water and iodine from Panel A, each energy is dimmed exponentially by ``\exp[-f_{1e} A_i - f_{2e} C_i]``. Because low-energy photons are absorbed much more heavily than high-energy ones, the surviving colored curves shift to the right toward higher energies. Each colored filled area shows the surviving photons that belong to one detector bin.
   *Try this:* Drag **Inject Extra Iodine Along Ray** from `0` up to `200 mg/cm²`. Watch the lighter-teal Bin 2 and Bin 3 hills just above the dotted purple 33.2 keV line collapse while the darkest-teal Bin 4 (70+ keV) hill stays tall.

4. **Panel D: The sum ``\sum_e`` in Eq. (1) and random counting in Eq. (2).**
   The summation ``\sum_{e=1}^{N_E}`` in Eq. (1) simply adds up the area of each colored shape in Panel C to produce the four colored bars: those four heights are the **expected counts** ``\lambda_{i1}, \lambda_{i2}, \lambda_{i3}, \lambda_{i4}``.
   The black vertical error whiskers spanning ``\pm\sqrt{\lambda_{ik}}`` show **Eq. (2)**: because photons arrive at random, an actual scan count ``Y_{ik}`` fluctuates around the bar height. The dark dots show the actual noisy photon counts recorded in our simulated scan of that exact ray, landing right near those whiskers.

**Takeaway:** Eq. (1) maps a physical X-ray path (A) through material absorption curves (B) into four surviving energy spectra (C) whose areas equal the expected bin counts (D), while Eq. (2) predicts the random counting spread around each bar.
"""

# ╔═╡ 2b010002-2000-4000-8000-000000000001
md"""
## 2.2 Real Detector Noise Scale & Splitting Total Photons from Energy Shares (Eqs. 3–5)

Real CT detectors (both photon-counting and energy-integrating) depart slightly from pure Poisson variance by an overall scale factor ``D_k`` plus a tiny low-count excess ``s_k^2`` (**Eq. 3**):

```math
\operatorname{Var}[Y_{ik}] = D_k\left(\lambda_{ik} + s_k^2\right) \qquad \text{(Eq. 3)}
```

Our chain measures ``D_k`` directly from empty outer air rays (or a scanner's pre-calibrated daily air scan), rescales every bin to photon-equivalent counts ``y_{ik} = Y_{ik} / D_k``, and splits the four bins into two independent pieces (**Eqs. 4–5**):
1. The **total photons** ``T_i = \sum_{k=1}^K y_{ik}`` across all bins (strictly positive everywhere, carrying the sharp anatomy!).
2. Each bin's **energy share** ``p_{ik} = y_{ik} / T_i``, which carries the spectral material information and fluctuates conditionally as a Multinomial split given ``T_i``:

```math
T_i = \sum_{k=1}^K y_{ik} \quad \text{(Eq. 4)}, \qquad (y_{i1}, \dots, y_{iK}) \mid T_i \sim \operatorname{Multinomial}(T_i,\, \mathbf{p}_i) \quad \text{(Eq. 5)}
```
"""

# ╔═╡ 2b010003-2000-4000-8000-000000000001
md"""
**Select Energy Bin for Noise Curve (Panel A):** $(@bind sec2_bin Select([1 => "Bin 1 (20-35 keV)", 2 => "Bin 2 (35-55 keV)", 3 => "Bin 3 (55-70 keV)", 4 => "Bin 4 (70+ keV)"]))
"""

# ╔═╡ 2b010004-2000-4000-8000-000000000001
let
    d = SEC2B_DATA
    k_sel = clamp(Int(sec2_bin), 1, 4)
    col = clamp(Int(sec2_ray_col), 1, d.nc)
    vp = k_sel == 1 ? d.vp1 : k_sel == 2 ? d.vp2 : k_sel == 3 ? d.vp3 : d.vp4
    cnts = decode_vec(vp.counts)
    rats = decode_vec(vp.ratio)
    bcol = bin_color(k_sel)

    y1_1 = decode_vec(d.y1_b1); y1_2 = decode_vec(d.y1_b2); y1_3 = decode_vec(d.y1_b3); y1_4 = decode_vec(d.y1_b4)
    y0_1 = decode_vec(d.y0_b1); y0_2 = decode_vec(d.y0_b2); y0_3 = decode_vec(d.y0_b3); y0_4 = decode_vec(d.y0_b4)
    n_p = length(y1_1)
    cols = Float64[1.0 + 2.0 * Float64(i - 1) for i in 1:n_p]
    T1 = Float64[y1_1[i] + y1_2[i] + y1_3[i] + y1_4[i] for i in 1:n_p]
    T0 = Float64[y0_1[i] + y0_2[i] + y0_3[i] + y0_4[i] for i in 1:n_p]

    y1_all = (y1_1, y1_2, y1_3, y1_4)
    y0_all = (y0_1, y0_2, y0_3, y0_4)
    idx_col = clamp(div(col - 1, 2) + 1, 1, n_p)
    T0_col = max(T0[idx_col], 1.0)
    p_sel = Float64[y0_1[idx_col] / T0_col, y0_2[idx_col] / T0_col, y0_3[idx_col] / T0_col, y0_4[idx_col] / T0_col]

    # Deterministic 600-ray Poisson scatter proof for Eq. (5) E[Y_ik | T_i] = T_i * p_ik.
    n_sim = 600
    lam_base = max(T0[idx_col], 80.0)
    T_sim = Vector{Float64}(undef, n_sim)
    Y1_sim = Vector{Float64}(undef, n_sim)
    Y2_sim = Vector{Float64}(undef, n_sim)
    Y3_sim = Vector{Float64}(undef, n_sim)
    Y4_sim = Vector{Float64}(undef, n_sim)
    st = UInt64(20260409)
    for i in 1:n_sim
        st, u = lcg_next(st)
        lam_i = lam_base * (0.25 + 1.50 * u)
        st, v1 = sample_poisson(st, lam_i * p_sel[1])
        st, v2 = sample_poisson(st, lam_i * p_sel[2])
        st, v3 = sample_poisson(st, lam_i * p_sel[3])
        st, v4 = sample_poisson(st, lam_i * p_sel[4])
        Y1_sim[i] = v1; Y2_sim[i] = v2; Y3_sim[i] = v3; Y4_sim[i] = v4
        T_sim[i] = v1 + v2 + v3 + v4
    end
    Y_sims = (Y1_sim, Y2_sim, Y3_sim, Y4_sim)

    x_lo = 180.0
    x_hi = Float64(d.nc - 180)

    fig = Figure(size = (1460, 1260), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    # Panel A: Real scanner variance model Var[Y]/lambda = D_k (1 + s_k^2 / lambda) (Eq. 3).
    add_panel_header!(
        fig, 1, 1,
        "A. Real Scanner Noise (Eq. 3)",
        @sprintf("Bin %d: Scaling D = %.2f, Scatter s = %.1f", k_sel, vp.D_fit, vp.s_fit),
    )
    axA = Axis(
        fig[4, 1];
        xlabel = "Expected Photons (Log Scale)", ylabel = "Variance / Expected Count",
        xscale = log10,
        xticks = ([10.0, 30.0, 100.0, 300.0, 1000.0, 3000.0], ["10", "30", "100", "300", "1k", "3k"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    λ_lo = max(minimum(cnts) * 0.80, 5.0)
    λ_hi = maximum(cnts) * 1.20
    λ_curve = Float64[exp10(log10(λ_lo) + (log10(λ_hi) - log10(λ_lo)) * Float64(j) / 199.0) for j in 0:199]
    model_curve = Float64[vp.D_fit * (1.0 + (vp.s_fit * vp.s_fit) / x) for x in λ_curve]
    yA_top = min(max(maximum(rats) * 1.45, vp.D_fit * 2.2), 6.0)
    hlines!(axA, 1.0; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 2.2)
    lines!(axA, λ_curve, model_curve; color = FIG_STYLE.text, linewidth = 3.2)
    scatter!(axA, cnts, rats; color = bcol, markersize = 14)
    x_p0 = exp10(log10(λ_lo) + 0.36 * (log10(λ_hi) - log10(λ_lo)))
    x_p1 = exp10(log10(λ_lo) + 0.98 * (log10(λ_hi) - log10(λ_lo)))
    draw_legend_pill!(
        axA, x_p0, x_p1, 0.65 * yA_top, 0.96 * yA_top,
        LegendEntry[
            le_dot(@sprintf("Measured Scan (Bin %d)", k_sel), bcol),
            le_line("Eq. (3) Fitted Model", FIG_STYLE.text; lw = 3.2),
            le_line("Ideal Counting (1.0)", FIG_STYLE.muted; style = 1, lw = 2.2),
        ];
        ncols = 1, xlog = true, fontsize = 17,
    )
    x_i0 = exp10(log10(λ_lo) + 0.28 * (log10(λ_hi) - log10(λ_lo)))
    x_i1 = exp10(log10(λ_lo) + 0.98 * (log10(λ_hi) - log10(λ_lo)))
    x_im = exp10(0.5 * (log10(x_i0) + log10(x_i1)))
    draw_pill_box!(axA, x_i0, x_i1, 0.08 * yA_top, 0.34 * yA_top)
    text!(axA, x_im, 0.27 * yA_top; text = "Air Scaling D Across All Bins", align = (:center, :center), fontsize = 17, font = :bold, color = FIG_STYLE.text)
    text!(axA, x_im, 0.15 * yA_top; text = @sprintf("B1 %.2f · B2 %.2f · B3 %.2f · B4 %.2f", d.D_air[1], d.D_air[2], d.D_air[3], d.D_air[4]), align = (:center, :center), fontsize = 16, color = FIG_STYLE.subtitle)
    xlims!(axA, λ_lo, λ_hi)
    ylims!(axA, 0.0, yA_top)

    # Panel B: Sharp Total Photons T_i vs. single energy bins (Eq. 4 Part 1, log scale).
    add_panel_header!(fig, 1, 2, "B. Sharp Total Signal (Eq. 4)", "Total of 4 Bins (Black) vs. Single Bins")
    axB = Axis(
        fig[4, 2];
        xlabel = "Detector Position (Center Row)", ylabel = "Photons per Ray (Log Scale)",
        yscale = log10,
        yticks = ([10.0, 100.0, 1000.0, 10000.0], ["10", "100", "1,000", "10,000"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    for k in 1:4
        yk = Float64[max(y1_all[k][i], 1.0) for i in 1:n_p]
        lines!(axB, cols, yk; color = (bin_color(k), 0.48), linewidth = 1.6)
    end
    T1_cl = Float64[max(T1[i], 1.0) for i in 1:n_p]
    lines!(axB, cols, T1_cl; color = FIG_STYLE.text, linewidth = 3.2)
    vlines!(axB, Float64(col); color = FIG_STYLE.ray, linestyle = :dash, linewidth = 2.8)
    yB_hi = max(maximum(T1) * 5.0, 45000.0)
    draw_legend_pill!(
        axB, x_lo + 0.08 * (x_hi - x_lo), x_hi - 0.08 * (x_hi - x_lo), 0.13 * yB_hi, 0.84 * yB_hi,
        LegendEntry[
            le_line("Total Photons (Tᵢ)", FIG_STYLE.text; lw = 3.2),
            le_line("Single Energy Bins", FIG_STYLE.bin2; lw = 2.6),
            le_line("Your Chosen Ray", FIG_STYLE.ray; style = 1, lw = 2.8),
        ];
        ncols = 2, ylog = true, fontsize = 17,
    )
    xlims!(axB, x_lo, x_hi)
    ylims!(axB, 5.0, yB_hi)

    # Panel C: Smooth Energy Shares p_ik across the phantom (Eq. 4 Part 2).
    add_panel_header!(fig, 6, 1, "C. Smooth Energy Shares (Eq. 4)", "Noisy Single Rays (Faint) vs. Smooth Truth (Bold)")
    axC = Axis(
        fig[9, 1];
        xlabel = "Detector Position (Center Row)", ylabel = "Share of Photons (%)",
        yticks = [0.0, 20.0, 40.0, 60.0, 80.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    for k in 1:4
        pk1 = Float64[100.0 * y1_all[k][i] / max(T1[i], 1.0) for i in 1:n_p]
        pk0 = Float64[100.0 * y0_all[k][i] / max(T0[i], 1.0) for i in 1:n_p]
        lines!(axC, cols, pk1; color = (bin_color(k), 0.30), linewidth = 1.4)
        lines!(axC, cols, pk0; color = bin_color(k), linewidth = 3.2)
    end
    vlines!(axC, Float64(col); color = FIG_STYLE.ray, linestyle = :dash, linewidth = 2.8)
    draw_legend_pill!(
        axC, x_lo + 0.04 * (x_hi - x_lo), x_hi - 0.04 * (x_hi - x_lo), 67.0, 85.0,
        LegendEntry[
            le_line("True Smooth Share (pᵢₖ)", FIG_STYLE.bin3; lw = 3.4),
            le_line("Noisy Single Rays", FIG_STYLE.bin2; alpha = 0.45, lw = 2.0),
            le_line("Your Chosen Ray", FIG_STYLE.ray; style = 1, lw = 2.8),
        ];
        ncols = 2, fontsize = 17,
    )
    xlims!(axC, x_lo, x_hi)
    ylims!(axC, 0.0, 88.0)

    # Panel D: Visual proof of Eq. (5) E[Y_ik | T_i] = T_i * p_ik.
    add_panel_header!(fig, 6, 2, "D. Count = Total x Share (Eq. 5)", "Each Bin Follows a Straight Line (Slope = Share)")
    axD = Axis(
        fig[9, 2];
        xlabel = "Total Photons in Ray (Tᵢ)", ylabel = "Photons in Single Bin (Yᵢₖ)",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    t_sim_max = maximum(T_sim) * 1.06
    y_sim_max = max(maximum(Y1_sim), maximum(Y2_sim), maximum(Y3_sim), maximum(Y4_sim)) * 1.18
    for k in 1:4
        scatter!(axD, T_sim, Y_sims[k]; color = (bin_color(k), 0.32), markersize = 10)
        lines!(axD, [0.0, t_sim_max], [0.0, t_sim_max * p_sel[k]]; color = bin_color(k), linewidth = 3.2)
    end
    draw_pill_box!(axD, 0.03 * t_sim_max, 0.52 * t_sim_max, 0.54 * y_sim_max, 0.96 * y_sim_max)
    text!(axD, 0.06 * t_sim_max, 0.90 * y_sim_max; text = "Chosen Ray Slopes (pᵢₖ):", align = (:left, :center), fontsize = 18, font = :bold, color = FIG_STYLE.text)
    # Sort the 4 bin indices descending by p_sel[k] (fixed 4-element sort, zero Any).
    ord = [1, 2, 3, 4]
    for a in 1:3, b in (a + 1):4
        if p_sel[ord[b]] > p_sel[ord[a]]
            tmp = ord[a]; ord[a] = ord[b]; ord[b] = tmp
        end
    end
    for r_i in 1:4
        k = ord[r_i]
        y_row = (0.81 - 0.075 * Float64(r_i - 1)) * y_sim_max
        lines!(axD, [0.06 * t_sim_max, 0.13 * t_sim_max], [y_row, y_row]; color = bin_color(k), linewidth = 3.5)
        text!(axD, 0.15 * t_sim_max, y_row; text = @sprintf("Bin %d: %.1f%%", k, 100.0 * p_sel[k]), align = (:left, :center), fontsize = 18, font = :bold, color = bin_color(k))
    end
    xlims!(axD, 0.0, t_sim_max)
    ylims!(axD, 0.0, y_sim_max)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 2b010005-2000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 2B (Reading Eqs. 3–5 Visually)

1. **Panel A: Real Scanner Noise vs. Ideal Counting (Eq. 3).**
   The dots plot the measured variance-to-mean ratio across the entire scan for your selected bin, and the bold black curve fits Eq. (3) (``\operatorname{Var}[Y]/\lambda = D_k(1 + s_k^2/\lambda)``). At high counts (right), the curve flattens onto the air-ray scale factor ``D_k``; in dark rays (left), subtracted scatter adds a gentle upward bend ``s_k^2/\lambda``. The bottom pill lists ``D_k`` across all four bins.
2. **Panel B: Sharp Total Signal ``T_i`` (Eq. 4, Part 1).**
   Summing all four bins produces the bold black **Total Photons ``T_i``** curve, which stays strictly positive everywhere across the phantom and carries crisp anatomical edges at far higher signal-to-noise than any individual bin.
3. **Panel C: Smooth Energy Shares ``p_{ik} = y_{ik} / T_i`` (Eq. 4, Part 2).**
   Faint curves show single noisy rays; bold curves show the noise-free truth. Notice how smoothly ``p_{ik}`` varies inside solid water and how cleanly it steps across the iodinated and calcified rods.
4. **Panel D: Visual Proof of Eq. (5) (Count = Total × Share).**
   Holding your chosen ray's material split ``p_{ik}`` fixed while varying total photons ``T_i``, each bin's noisy count ``Y_{ik}`` falls tightly along a straight line through the origin with slope equal to its energy share ``p_{ik}``.
"""

# ╔═╡ 2b010006-2000-4000-8000-000000000001
md"""
!!! tip "Section 2 Checkpoint: What We Built and Why It Matters"
    - **Why we did not stop at raw noisy counts:** If we solve Eq. (1) directly for iodine (``A_i``) and water (``C_i``) on raw dark rays, random photon noise does not just make the images grainy; the nonlinear math actually pushes ``A_i`` and ``C_i`` off by a systematic error (wrong CT numbers at 40 keV). Yet if we simply blurred the raw bin sinograms first, we would destroy spatial resolution.
    - **What the algorithm actually uses from Eqs. (1) to (5):**
      1. **From Eq. (1):** The empty-scanner X-ray brightness at each energy (``q_{ike}``, the dashed gray curve in Figure 2A, Panel C) is the *only* place scanner hardware enters. Everything downstream uses the exact same math for every scanner.
      2. **From Eqs. (2) and (3):** Dividing each bin by its empty-air scaling factor ``D_k`` rescales any scanner's readings into standard photon-counting units (variance equal to mean in air) so one shared noise rule works everywhere. (The low-count scatter term ``s_k^2`` is **not** modeled inside the denoiser; Panel A in Figure 2B is simply our check showing where the simple counting rule starts to bend in very dark rays.)
      3. **From Eqs. (4) and (5):** Splitting every ray into **sharp Total Photons (``T_i``)** times **smooth Energy Shares (``p_{ik}``)** gives us the exact trick we need: we leave ``T_i`` sharp and untouched, borrow immediate neighbors only to calm the noisy shares ``p_{ik}``, and then solve Eq. (1) for ``(A_i, C_i)`` with far less low-count error and without blurring edges.
    - **Where we go next (Section 3):** Introduce **HYPR-LR**, the general mathematical recipe for keeping a sharp composite signal untouched while smoothing only the noisy relative differences between channels.
"""

# ╔═╡ 10000003-0000-4000-8000-000000000001
md"""
# 3. Classical HYPR-LR and Its Limitations (Eqs. 6–11)

Before applying denoising to our scanner data, we introduce the classic **HYPR-LR** idea (Highly Constrained Backprojection with Local Reconstruction). The goal is simple: **remove noise from individual energy channels without blurring sharp edges**.

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figure 3 |
|---|---|---|
| **``x_1, \dots, x_K``** | The ``K`` noisy energy channels (here, our 4 energy-bin measurements) | Four faint colored curves in Panel A |
| **``w_k``** | Weight given to each channel when averaging (all positive, adding up to 1) | Equal weights ``w_k = 1/4`` in Panel A |
| **``x_c``** | The **composite** formed by combining all channels together | Bold black curve in Panel A |
| **``\mathcal{L}[\cdot]``** | A simple local smoothing (averaging) box of width set by the slider | Smooths both ``x_k`` and ``x_c`` before dividing |
| **``\hat{x}_k``** | The **denoised estimate** of channel ``k`` | Bold green curve in Panel C |
| **``a_k(\mathbf{r})``** | The true relative ratio of channel ``k`` to the composite at position ``\mathbf{r}`` | Bold black curve in Panel B |
"""

# ╔═╡ 3a010002-3000-4000-8000-000000000001
md"""
**Smoothing Window Width (Detector Channels):** $(@bind sec3_width Slider(3:4:51, default = 23, show_value = true))
"""

# ╔═╡ 3a010003-3000-4000-8000-000000000001
let
    d = SEC3_DATA
    W = Int(sec3_width)
    xn1 = decode_vec(d.xn1); xn2 = decode_vec(d.xn2); xn3 = decode_vec(d.xn3); xn4 = decode_vec(d.xn4)
    xt1 = decode_vec(d.xt1); xt2 = decode_vec(d.xt2); xt3 = decode_vec(d.xt3); xt4 = decode_vec(d.xt4)
    n = length(xn1)

    # Eq. (6): equal-weight composite (w_k = 1/4).
    xc_noisy = Float64[0.25 * (xn1[i] + xn2[i] + xn3[i] + xn4[i]) for i in 1:n]
    xc_true  = Float64[0.25 * (xt1[i] + xt2[i] + xt3[i] + xt4[i]) for i in 1:n]

    L_xc = box_smooth(xc_noisy, W)
    L_x1 = box_smooth(xn1, W); L_x2 = box_smooth(xn2, W); L_x3 = box_smooth(xn3, W); L_x4 = box_smooth(xn4, W)

    # Eq. (7): classical ratio HYPR-LR estimate for every channel k = 1..4.
    r1 = Float64[abs(L_xc[i]) < 1.0e-12 ? NaN : L_x1[i] / L_xc[i] for i in 1:n]
    r2 = Float64[abs(L_xc[i]) < 1.0e-12 ? NaN : L_x2[i] / L_xc[i] for i in 1:n]
    r3 = Float64[abs(L_xc[i]) < 1.0e-12 ? NaN : L_x3[i] / L_xc[i] for i in 1:n]
    r4 = Float64[abs(L_xc[i]) < 1.0e-12 ? NaN : L_x4[i] / L_xc[i] for i in 1:n]
    xh4 = Float64[xc_noisy[i] * r4[i] for i in 1:n]

    # Eq. (11) check inside phantom body (ch 300..680 -> idx 151..531).
    eq11_max_err = 0.0
    for i in 151:n
        rec = 0.25 * xc_noisy[i] * (r1[i] + r2[i] + r3[i] + r4[i])
        err = abs(rec - xc_noisy[i])
        if err > eq11_max_err
            eq11_max_err = err
        end
    end

    # Index ranges (d.c_start == 150):
    # Panel A: ch 180..680 -> idx 31..531
    # Panel B: ch 280..680 -> idx 131..531
    # Panel C: ch 385..495 -> idx 236..346
    # Panel D: ch 150..275 -> idx 1..126
    cols_left = Float64[Float64(179 + k) for k in 1:501]
    cols_body = Float64[Float64(279 + k) for k in 1:401]
    cols_zoom = Float64[Float64(384 + k) for k in 1:111]
    cols_air  = Float64[Float64(149 + k) for k in 1:126]

    raw_ratio4  = Float64[xn4[130 + k] / xc_noisy[130 + k] for k in 1:401]
    true_ratio4 = Float64[xt4[130 + k] / xc_true[130 + k]  for k in 1:401]
    hypr_ratio4 = Float64[r4[130 + k] for k in 1:401]

    fig = Figure(size = (1460, 1260), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    # Panel A: The 4 noisy bins and their composite x_c (Eq. 6).
    add_panel_header!(fig, 1, 1, "A. Four Bins & Composite (Eq. 6)", "Averaging All 4 Bins Makes One Cleaner Guide")
    axA = Axis(
        fig[4, 1];
        xlabel = "Detector Position (Air to Center)", ylabel = "Measured Attenuation",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axA, cols_left, xn1[31:531]; color = (FIG_STYLE.bin1, 0.42), linewidth = 1.6)
    lines!(axA, cols_left, xn2[31:531]; color = (FIG_STYLE.bin2, 0.42), linewidth = 1.6)
    lines!(axA, cols_left, xn3[31:531]; color = (FIG_STYLE.bin3, 0.42), linewidth = 1.6)
    lines!(axA, cols_left, xn4[31:531]; color = (FIG_STYLE.bin4, 0.42), linewidth = 1.6)
    lines!(axA, cols_left, xc_noisy[31:531]; color = FIG_STYLE.text, linewidth = 3.0)
    yA_hi = max(maximum(xn1[31:531]) * 1.24, 6.0)
    draw_legend_pill!(
        axA, 192.0, 555.0, 0.77 * yA_hi, 0.97 * yA_hi,
        LegendEntry[
            le_line("Composite (Mean of 4 Bins)", FIG_STYLE.text; lw = 3.0),
            le_line("Individual Noisy Bins (1-4)", FIG_STYLE.bin2; lw = 2.6),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axA, 180.0, 680.0)
    ylims!(axA, -0.2, yA_hi)

    # Panel B: Smooth Ratio Estimate L[x_4]/L[x_c] vs. true ratio a_4 (Eqs. 7-9).
    add_panel_header!(fig, 1, 2, "B. Smooth Ratio Estimate (Eqs. 7-9)", @sprintf("Uniform Box Width = %d (Watch Rod Dips Round Off)", W))
    axB = Axis(
        fig[4, 2];
        xlabel = "Detector Position (Inside Body)", ylabel = "Bin 4 / Composite Ratio",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axB, cols_body, raw_ratio4; color = (FIG_STYLE.muted, 0.55), linewidth = 1.4)
    lines!(axB, cols_body, true_ratio4; color = FIG_STYLE.text, linewidth = 2.8)
    lines!(axB, cols_body, hypr_ratio4; color = FIG_STYLE.proposed, linewidth = 3.2)
    r_lo = minimum(true_ratio4) - 0.045
    r_hi = maximum(true_ratio4) + 0.085
    draw_legend_pill!(
        axB, 292.0, 668.0, r_lo + 0.72 * (r_hi - r_lo), r_lo + 0.97 * (r_hi - r_lo),
        LegendEntry[
            le_line("HYPR-LR Ratio", FIG_STYLE.proposed; lw = 3.2),
            le_line("True Ratio (a₄)", FIG_STYLE.text; lw = 2.8),
            le_line("Raw Noisy Ratio (Bin 4 / Comp.)", FIG_STYLE.muted; alpha = 0.75, lw = 2.2),
        ];
        ncols = 2, fontsize = 17,
    )
    xlims!(axB, 280.0, 680.0)
    ylims!(axB, r_lo, r_hi)

    # Panel C: HYPR-LR keeps sharp rod edge while plain blurring smears it (Eqs. 7, 10, 11).
    add_panel_header!(fig, 6, 1, "C. Shape Edges Kept (Eqs. 10-11)", @sprintf("Rod Edge Zoom (Eq. 11 Error = %.1e)", eq11_max_err))
    axC = Axis(
        fig[9, 1];
        xlabel = "Detector Position (Sharp Rod Edge)", ylabel = "Bin 4 Attenuation",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axC, cols_zoom, xn4[236:346]; color = (FIG_STYLE.muted, 0.55), linewidth = 1.6)
    lines!(axC, cols_zoom, L_x4[236:346]; color = FIG_STYLE.gray_dark, linestyle = :dash, linewidth = 3.2)
    lines!(axC, cols_zoom, xh4[236:346]; color = FIG_STYLE.proposed, linewidth = 3.4)
    lines!(axC, cols_zoom, xt4[236:346]; color = FIG_STYLE.text, linewidth = 2.0)
    yC_lo = minimum(xt4[236:346]) - 0.35
    yC_hi = maximum(xt4[236:346]) + 1.05
    draw_legend_pill!(
        axC, 389.0, 491.0, yC_lo + 0.73 * (yC_hi - yC_lo), yC_lo + 0.97 * (yC_hi - yC_lo),
        LegendEntry[
            le_line("HYPR-LR (Sharp)", FIG_STYLE.proposed; lw = 3.4),
            le_line("Noise-Free Truth", FIG_STYLE.text; lw = 2.4),
            le_line("Plain Blur (Smeared)", FIG_STYLE.gray_dark; style = 1, lw = 3.2),
            le_line("Raw Noisy Bin 4", FIG_STYLE.muted; alpha = 0.75, lw = 2.2),
        ];
        ncols = 2, fontsize = 17,
    )
    xlims!(axC, 385.0, 495.0)
    ylims!(axC, yC_lo, yC_hi)

    # Panel D: Limitation! The HYPR-LR ratio L[x_4]/L[x_c] explodes whenever L[x_c] approaches zero in air.
    add_panel_header!(fig, 6, 2, "D. Where Ratio Breaks: Near Zero", "Ratio L[Bin 4] / L[Comp.] Explodes in Air")
    axD = Axis(
        fig[9, 2];
        xlabel = "Detector Position (Air to Body Edge)", ylabel = "Smoothed Ratio L[Bin 4] / L[Comp.]",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vspan!(axD, 150.0, 236.0; color = (FIG_STYLE.danger, 0.08))
    hlines!(axD, 0.90; color = FIG_STYLE.muted, linestyle = :dash, linewidth = 1.8)
    yD_lo = -4.0; yD_hi = 6.0
    ratio_air_disp = Float64[isnan(r4[k]) ? 0.0 : clamp(r4[k], yD_lo, yD_hi) for k in 1:126]
    lines!(axD, cols_air, ratio_air_disp; color = FIG_STYLE.danger, linewidth = 2.8)
    draw_legend_pill!(
        axD, 153.0, 233.0, 3.75, 5.80,
        LegendEntry[
            le_line("Ratio Explodes in Air", FIG_STYLE.danger; lw = 2.8),
            le_line("Calm Body Ratio (~0.9)", FIG_STYLE.muted; style = 1, lw = 2.0),
        ];
        ncols = 1, fontsize = 17,
    )
    draw_pill_box!(axD, 239.0, 273.0, -3.5, -1.6)
    text!(axD, 256.0, -2.55; text = "Inside Body\nCalm (~0.9)", align = (:center, :center), fontsize = 17, font = :bold, color = FIG_STYLE.text)
    xlims!(axD, 150.0, 275.0)
    ylims!(axD, yD_lo, yD_hi)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 3a010004-3000-4000-8000-000000000001
md"""
### What Classical HYPR-LR Did vs. Did Not Do (Reading Figure 3)

| Feature | Classical HYPR-LR (Johnson 2008; Leng 2011) | Our Generalized Local-Likelihood Chain (Sections 4 & 6) |
|---|---|---|
| **Core idea** | Multiply a sharp composite ``x_c`` (**Panel A**) by a smoothed channel ratio ``\mathcal{L}[x_k]/\mathcal{L}[x_c]`` (**Panel B**) to keep structural edges sharp (**Panel C**) | Preserves the exact sharp composite (`T_i` in projection, `M` in image) while smoothing only the spectral split |
| **Weakness 1: Uniform averaging box** | Uses an **unweighted uniform box** ``\mathcal{L}`` (smears sharp Bin 4 rod dips in **Panel B** as box width grows!) | Weights every neighbor automatically by statistical similarity in the composite (**Eqs. 15 & 25**), shutting off across edges! |
| **Weakness 2: Division near zero** | Divides by ``\mathcal{L}[x_c]``, which **blows up in air and lung** (**Panel D**) | **Section 4** works on strictly positive photon counts (`T_i > 0`); **Section 6** uses an **additive** update on ``I_\perp`` that never divides by ``M``! |
| **Window width** | Hardcoded fixed box (e.g. `7 × 7`) | Fixed compact `3 × 3` same-parity patch in projection; **blind odd/even half-view risk** selects optimal width ``W`` automatically in image domain! |
"""

# ╔═╡ 3a010005-3000-4000-8000-000000000001
md"""
!!! tip "Section 3 Checkpoint: What We Built and Why It Matters"
    - **What classical HYPR-LR gets right (and we keep):** Multiplying back by a sharp, low-noise composite preserves overall structural edges far better than plain blurring (Panel C) while conserving the composite identically (Eq. 11).
    - **The two exact things classical HYPR-LR did NOT do (and how our chain fixes both):**
      1. **Edge-stopping weights for material boundaries:** Classical HYPR-LR used a plain uniform averaging box (equal weights `1/N`), which works for same-material brightness edges but smears **material-ratio jumps** across iodine/calcium boundaries (Panel B). *Our fix in Sections 4 and 6:* compute edge-stopping weights ``w_{ij}`` directly from the composite (normalized by its local noise), so water rays never average across an edge into iodine rays.
      2. **Safe behavior near zero:** Classical HYPR-LR's ratio ``\mathcal{L}[x_k]/\mathcal{L}[x_c]`` blows up in air and lung (Panel D). *Our fix:* stay in strictly positive **photon counts** (``T_i > 0``) in Section 4, and replace the ratio with an **additive** update in Section 6.
    - **Where we go next (Section 4):** Apply this composite-weighted HYPR estimator to our positive photon counts ``T_i`` and ``p_{ik}`` from Section 2, right before material decomposition into ``(\hat{A}_i, \hat{C}_i)``.
"""

# ╔═╡ 10000004-0000-4000-8000-000000000001
md"""
# 4. Projection-Domain HYPR-LR and Material Decomposition (Eqs. 12–18)

Now we put Section 3's lessons to work on our real four-bin scan **before** reconstructing any image. Remember the two gaps classical HYPR-LR left open: (1) its uniform averaging box smeared across material edges, and (2) dividing by a near-zero composite blew up in air. Here we fix **both** right in the raw photon counts, and then convert those denoised counts into clean water and iodine path lengths.

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figures 4A & 4B |
|---|---|---|
| **``T_i``** | **Total photons** summed across all 4 bins on ray ``i`` (always strictly positive, never zero!) | Orange ray marker in Fig. 4A Panels B–C; sum check in Panel D |
| **``\mathcal{N}_i``** | Tiny **`3 × 3` same-parity patch** around ray ``i`` (3 adjacent columns × 3 angles two steps apart, **one detector row only**) | The 9 tiles in Fig. 4A Panel A |
| **``w_{ij}``** | **Edge-stopping weight** (between `0` and `1`) comparing neighbor ``j``'s total photons ``T_j`` against ``T_i`` | Green intensity and numbers in Fig. 4A Panel A; bell curve in Panel B |
| **``\hat{p}_{ik}``** | **Denoised energy share** for bin ``k`` on ray ``i`` (always sums to `100%` across the 4 bins) | Bold green curve in Fig. 4A Panel C |
| **``\hat{y}_{ik}``** | **Denoised photon count** for bin ``k`` on ray ``i`` (``T_i \hat{p}_{ik}``) | Colored right-hand bars in Fig. 4A Panel D |
| **``(\hat{A}_i, \hat{C}_i)``** | **Estimated iodine and water path lengths** along ray ``i`` found by fitting Eq. (18) | Solution dots in Fig. 4B Panel A; profiles in Panels B–C |
"""

# ╔═╡ 60cd54b3-3834-5051-b4ff-7b088c564cd6
md"""
!!! note "Why Are Total Photons Strictly Positive (``T_i > 0``) on Real Clinical Scanners, and What If a Patient Fills the FOV?"
    - **Why ``T_i > 0`` holds physically:** Even through thick anatomy or dense bone, clinical CT tubes deliver thousands of entering photons per ray across the full spectrum, and real detector pre-processing (dark-current/offset calibration and scatter correction) keeps total transmitted photon-equivalent counts strictly positive across the active beam. In our simulation, every ray along the Gammex 472 and XCAT heart has ``T_i \gg 0`` naturally without artificial clamping.
    - **What if a large patient fills the outer channels (no empty air rays in the scan)?** On a clinical scanner, the air-ray dispersion ``D_k`` is measured directly from the scanner's **pre-calibrated daily air scan** (the exact same calibration scan that provides ``I_{0,k}``!). Here we measure ``D_k`` from the outer air rays of the acquisition because empty air rays are present at the edges of the phantom.
"""

# ╔═╡ 4a010002-4000-4000-8000-000000000001
md"""
**Aim Center Ray Across Scanner (Channel):** $(@bind sec4_ray_col Slider(232:2:660, default = 480, show_value = true))
"""

# ╔═╡ 4a010003-4000-4000-8000-000000000001
let
    d = SEC4_DATA
    col = clamp(Int(sec4_ray_col), 232, 660)
    idx = col - d.c_start + 1

    Tm2 = decode_vec(d.T_m2)
    T0  = decode_vec(d.T_0)
    Tp2 = decode_vec(d.T_p2)
    yr1 = decode_vec(d.yr1); yr2 = decode_vec(d.yr2); yr3 = decode_vec(d.yr3); yr4 = decode_vec(d.yr4)
    yh1 = decode_vec(d.yh1); yh2 = decode_vec(d.yh2); yh3 = decode_vec(d.yh3); yh4 = decode_vec(d.yh4)
    yt1 = decode_vec(d.yt1); yt2 = decode_vec(d.yt2); yt3 = decode_vec(d.yt3); yt4 = decode_vec(d.yt4)

    # Exact 3x3 same-parity neighborhood N_i: columns (col-1, col, col+1) x views (-2, 0, +2).
    Ti = T0[idx]
    T_patch = Matrix{Float64}(undef, 3, 3)
    W_patch = Matrix{Float64}(undef, 3, 3)
    w_sum = 0.0
    for dc in -1:1
        ic = clamp(idx + dc, 1, length(T0))
        T_patch[dc + 2, 1] = Tm2[ic]
        T_patch[dc + 2, 2] = T0[ic]
        T_patch[dc + 2, 3] = Tp2[ic]
        for jv in 1:3
            Tj = T_patch[dc + 2, jv]
            w = exp(-((Ti - Tj)^2) / max(2.0 * (Ti + Tj), 1.0e-9))
            W_patch[dc + 2, jv] = w
            w_sum += w
        end
    end

    fig = Figure(size = (1460, 1880), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    # =========================================================================
    # Panel A: Real 3D Gammex 472 Phantom inside the CT Scanner (Single Chosen Ray!)
    # =========================================================================
    add_panel_header!(fig, 1, 1, "A. 3D Gammex Phantom & Scanner", "Drag to Rotate | Single Active Row")
    axA_leg = Axis(
        fig[3, 1];
        bottomspinevisible = false, leftspinevisible = false,
        topspinevisible = false, rightspinevisible = false,
    )
    hidedecorations!(axA_leg)
    draw_legend_pill!(
        axA_leg, 0.01, 0.99, 0.04, 0.96,
        LegendEntry[
            le_line("Chosen Ray", FIG_STYLE.ray; lw = 4.0),
            le_line("Active Row", FIG_STYLE.text; lw = 3.8),
            le_dot("Iodine Rods", FIG_STYLE.iodine),
            le_dot("Water Rods", FIG_STYLE.water),
        ];
        ncols = 2, fontsize = 19,
    )
    xlims!(axA_leg, 0.0, 1.0)
    ylims!(axA_leg, 0.0, 1.0)

    axA = Axis3(
        fig[4, 1];
        xlabel = "X (cm)", ylabel = "Y (cm)", zlabel = "Z (cm)",
        zticks = ([-20.0, 0.0, 20.0], ["-20", "0", "+20"]),
        limits = ((-68.0, 68.0), (-68.0, 68.0), (-26.0, 26.0)),
        xlabelsize = 21, ylabelsize = 21, zlabelsize = 21,
        xticklabelsize = 17, yticklabelsize = 17, zticklabelsize = 17,
        azimuth = -0.88, elevation = 0.58,
    )

    # 1) Subtle gantry ring at z = 0 (radius 63 cm).
    n_g = 96
    gx = Float64[63.0 * cos(2.0 * pi * Float64(k - 1) / Float64(n_g - 1)) for k in 1:n_g]
    gy = Float64[63.0 * sin(2.0 * pi * Float64(k - 1) / Float64(n_g - 1)) for k in 1:n_g]
    lines!(axA, gx, gy, zeros(Float64, n_g); color = (FIG_STYLE.gray_light, 0.9), linewidth = 2.8)

    # 2) REAL 3D Gammex 472 Phantom (solid outer disk + flush top-face caps for all 16 real rods!).
    cylinder3d!(axA, 0.0, 0.0, 16.5, -5.5, 5.5, "#cbd5e1", "#e2e8f0", FIG_STYLE.gray_dark, 48)
    outer_start = pi / 2.0 - pi / 8.0
    outer_cols = ("#a855f7", "#a855f7", "#a855f7", "#a855f7", "#3b82f6", "#94a3b8", "#94a3b8", "#a855f7")
    for i in 1:8
        ang = outer_start - Float64(i - 1) * pi / 4.0
        rod_cap3d!(axA, 10.5 * cos(ang), 10.5 * sin(ang), 1.55, 5.65, outer_cols[i], FIG_STYLE.text)
    end
    inner_start = pi / 2.0
    inner_cols = ("#f8fafc", "#f8fafc", "#f8fafc", "#f8fafc", "#f8fafc", "#f8fafc", "#3b82f6", "#f8fafc")
    for i in 1:8
        ang = inner_start - Float64(i - 1) * pi / 4.0
        rod_cap3d!(axA, 5.5 * cos(ang), 5.5 * sin(ang), 1.55, 5.65, inner_cols[i], FIG_STYLE.text)
    end

    # 3) Exact physical CT fan geometry: X-Ray Tube at (0, +61, 0), Curved 5-Row Detector at bottom arc.
    R_src = 61.0
    SDD_3d = 111.3
    col_frac = (Float64(col) - Float64(d.nc + 1) / 2.0) / (Float64(d.nc) / 2.0)
    γ_ray = clamp(col_frac * 0.43, -0.40, 0.40)

    box3d!(axA, -7.5, 7.5, R_src - 4.0, R_src + 4.0, -4.5, 4.5, "#334155", "#1e293b", "#0f172a", 1.4)
    scatter!(axA, [0.0], [R_src - 4.2], [0.0]; color = FIG_STYLE.ray, markersize = 14)

    for γ_edge in (-0.44, 0.44)
        pex = SDD_3d * sin(γ_edge)
        pey = R_src - SDD_3d * cos(γ_edge)
        lines!(axA, [0.0, pex], [R_src - 4.0, pey], [0.0, 0.0]; color = (FIG_STYLE.muted, 0.70), linestyle = :dash, linewidth = 1.6)
    end

    z_det_rows = (-12.0, -6.0, 0.0, 6.0, 12.0)
    n_arc3 = 36
    Xd = Matrix{Float64}(undef, n_arc3, 5)
    Yd = Matrix{Float64}(undef, n_arc3, 5)
    Zd = Matrix{Float64}(undef, n_arc3, 5)
    for j in 1:5, i in 1:n_arc3
        γ = -0.45 + 0.90 * Float64(i - 1) / Float64(n_arc3 - 1)
        Xd[i, j] = SDD_3d * sin(γ)
        Yd[i, j] = R_src - SDD_3d * cos(γ)
        Zd[i, j] = z_det_rows[j]
    end
    surface!(axA, Xd, Yd, Zd; color = ("#cbd5e1", 0.52))
    for j in 1:5
        is_act = (j == 3)
        lines!(axA, Xd[:, j], Yd[:, j], Zd[:, j]; color = is_act ? FIG_STYLE.text : FIG_STYLE.gray_dark, linewidth = is_act ? 4.4 : 1.4)
    end
    for r_i in 1:13
        γ_rib = -0.45 + 0.90 * Float64(r_i - 1) / 12.0
        rx_r = SDD_3d * sin(γ_rib)
        ry_r = R_src - SDD_3d * cos(γ_rib)
        lines!(axA, [rx_r, rx_r], [ry_r, ry_r], [-12.0, 12.0]; color = (FIG_STYLE.gray_dark, 0.52), linewidth = 1.1)
    end

    pdx = SDD_3d * sin(γ_ray)
    pdy = R_src - SDD_3d * cos(γ_ray)
    lines!(axA, [0.0, pdx], [R_src - 4.0, pdy], [0.0, 0.0]; color = FIG_STYLE.ray, linewidth = 4.6)
    scatter!(axA, [pdx], [pdy], [0.0]; color = FIG_STYLE.ray, markersize = 16)

    # =========================================================================
    # Panel B: 3D Isometric Zoom of the Active Row's Contiguous 3x3 Same-Parity Patch!
    # =========================================================================
    add_panel_header!(fig, 1, 2, "B. 3D Active-Row 3x3 Patch", "Same-Parity Views: 1 Center + 8 Neighbors")
    axB_leg = Axis(
        fig[3, 2];
        bottomspinevisible = false, leftspinevisible = false,
        topspinevisible = false, rightspinevisible = false,
    )
    hidedecorations!(axB_leg)
    draw_legend_pill!(
        axB_leg, 0.01, 0.99, 0.04, 0.96,
        LegendEntry[
            le_box("Center Ray", FIG_STYLE.ray),
            le_box("8 Neighbors", FIG_STYLE.proposed),
            le_box("Outside Patch", "#dce3ec"),
        ];
        ncols = 2, fontsize = 19,
    )
    xlims!(axB_leg, 0.0, 1.0)
    ylims!(axB_leg, 0.0, 1.0)

    axB = Axis3(
        fig[4, 2];
        xlabel = "Detector Column", ylabel = "Same-Parity View", zlabel = "Incoming Rays",
        xticks = ([-2.0, -1.0, 0.0, 1.0, 2.0], ["-2", "-1", "0", "+1", "+2"]),
        yticks = ([-2.0, -1.0, 0.0, 1.0, 2.0], ["V-4", "V-2", "V0", "V+2", "V+4"]),
        zticks = ([0.0, 1.8], ["Det.", "Rays"]),
        xlabelsize = 21, ylabelsize = 21, zlabelsize = 21,
        xticklabelsize = 16, yticklabelsize = 16, zticklabelsize = 16,
        azimuth = -0.68, elevation = 0.50,
    )

    for c_i in -2:2, v_step in -2:2
        x0 = Float64(c_i) - 0.45; x1 = Float64(c_i) + 0.45
        y0 = Float64(v_step) - 0.45; y1 = Float64(v_step) + 0.45
        top_c = (c_i == 0 && v_step == 0) ? FIG_STYLE.ray : (abs(c_i) <= 1 && abs(v_step) <= 1) ? FIG_STYLE.proposed : "#dce3ec"
        side_c = (c_i == 0 && v_step == 0) ? "#c2410c" : (abs(c_i) <= 1 && abs(v_step) <= 1) ? "#166534" : "#b8c4d4"
        box3d!(axB, x0, x1, y0, y1, 0.0, 0.42, top_c, side_c, "#334155", 1.2)
    end

    z_wt = 1.75
    for c_edge in (-2.5, -1.5, -0.5, 0.5, 1.5, 2.5)
        quad3d!(axB, (c_edge, 1.5, 0.42), (c_edge, 2.5, 0.42), (c_edge, 2.5, z_wt), (c_edge, 1.5, z_wt), "#64748b", 0.65)
        lines!(axB, [c_edge, c_edge, c_edge], [1.5, 2.5, 2.5], [z_wt, z_wt, 0.42]; color = "#334155", linewidth = 1.1)
    end
    for v_edge in (-2.5, -1.5, -0.5, 0.5, 1.5, 2.5)
        quad3d!(axB, (-2.5, v_edge, 0.42), (-1.5, v_edge, 0.42), (-1.5, v_edge, z_wt), (-2.5, v_edge, z_wt), "#64748b", 0.65)
        lines!(axB, [-2.5, -1.5, -1.5], [v_edge, v_edge, v_edge], [z_wt, z_wt, 0.42]; color = "#334155", linewidth = 1.1)
    end
    quad3d!(axB, (-2.5, 2.5, 0.42), (2.5, 2.5, 0.42), (2.5, 2.5, z_wt), (-2.5, 2.5, z_wt), "#475569", 0.72)
    quad3d!(axB, (-2.5, -2.5, 0.42), (-2.5, 2.5, 0.42), (-2.5, 2.5, z_wt), (-2.5, -2.5, z_wt), "#475569", 0.72)

    for ic in 1:3, iv in 1:3
        cx = Float64(ic - 2); vy = Float64(iv - 2)
        is_c = (ic == 2 && iv == 2)
        rcol = is_c ? FIG_STYLE.ray : FIG_STYLE.proposed
        lines!(axB, [cx, cx], [vy, vy], [2.15, 0.44]; color = rcol, linewidth = is_c ? 5.0 : 3.2)
        scatter!(axB, [cx], [vy], [0.46]; color = "#ffffff", markersize = is_c ? 14 : 11)
        scatter!(axB, [cx], [vy], [0.46]; color = rcol, markersize = is_c ? 9 : 7)
    end

    # =========================================================================
    # Panel C: Unwrapped 2D 3x3 Same-Parity Green Weight Grid (Eq. 15)
    # =========================================================================
    add_panel_header!(
        fig, 6, 1,
        "C. 3x3 Same-Parity Weights (Eq. 15)",
        @sprintf("The 9 Rays from Panel B | Ray %d | Sum = %.2f / 9", col, w_sum),
    )
    axC = Axis(
        fig[9, 1];
        xlabel = "Column Offset (Active Row)", ylabel = "Same-Parity View Offset",
        xticks = ([-1.0, 0.0, 1.0], ["-1", "0", "+1"]),
        yticks = ([-1.0, 0.0, 1.0], ["-2", "0", "+2"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    for ic in 1:3, iv in 1:3
        cx = Float64(ic - 2); cy = Float64(iv - 2)
        w = W_patch[ic, iv]; tj = T_patch[ic, iv]
        is_c = (ic == 2 && iv == 2)
        poly!(
            axC,
            [(cx - 0.44, cy - 0.44), (cx + 0.44, cy - 0.44), (cx + 0.44, cy + 0.44), (cx - 0.44, cy + 0.44)];
            color = weight_hex(w),
            strokecolor = is_c ? FIG_STYLE.ray : FIG_STYLE.pill_border_hex,
            strokewidth = is_c ? 5.0 : 1.6,
        )
        txt_col = w > 0.50 ? "#ffffff" : FIG_STYLE.text
        sub_col = w > 0.50 ? "#e2f5e9" : FIG_STYLE.subtitle
        text!(axC, cx, cy + 0.13; text = @sprintf("%.2f", w), align = (:center, :center), fontsize = 24, font = :bold, color = txt_col)
        text!(axC, cx, cy - 0.17; text = @sprintf("T = %.0f", tj), align = (:center, :center), fontsize = 17, color = sub_col)
    end
    xlims!(axC, -1.55, 1.55)
    ylims!(axC, -1.55, 1.55)

    # =========================================================================
    # Panel D: Denoised Bin 4 Energy Share (%) across the sharp rod (Eq. 13)
    # =========================================================================
    n_p = length(T0)
    c_mid = clamp(col, 270, 620)
    i_lo = max(1, c_mid - 85 - d.c_start + 1)
    i_hi = min(n_p, c_mid + 85 - d.c_start + 1)
    n_win = i_hi - i_lo + 1
    cols_c = Float64[Float64(d.c_start + i_lo + k - 2) for k in 1:n_win]
    p_raw_pct  = Float64[100.0 * yr4[i_lo + k - 1] / max(yr1[i_lo + k - 1] + yr2[i_lo + k - 1] + yr3[i_lo + k - 1] + yr4[i_lo + k - 1], 1.0) for k in 1:n_win]
    p_hypr_pct = Float64[100.0 * yh4[i_lo + k - 1] / max(yh1[i_lo + k - 1] + yh2[i_lo + k - 1] + yh3[i_lo + k - 1] + yh4[i_lo + k - 1], 1.0) for k in 1:n_win]
    p_true_pct = Float64[100.0 * yt4[i_lo + k - 1] / max(yt1[i_lo + k - 1] + yt2[i_lo + k - 1] + yt3[i_lo + k - 1] + yt4[i_lo + k - 1], 1.0) for k in 1:n_win]

    add_panel_header!(fig, 6, 2, "D. Denoised Energy Share (Eq. 13)", "3x3 Pool Cuts Noise & Keeps Rod Edges")
    axD = Axis(
        fig[9, 2];
        xlabel = "Detector Position Around Chosen Ray", ylabel = "Bin 4 Share of Photons (%)",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axD, cols_c, p_raw_pct; color = (FIG_STYLE.muted, 0.55), linewidth = 1.5)
    lines!(axD, cols_c, p_hypr_pct; color = FIG_STYLE.proposed, linewidth = 3.2)
    lines!(axD, cols_c, p_true_pct; color = FIG_STYLE.text, linewidth = 2.4)
    vlines!(axD, Float64(col); color = FIG_STYLE.ray, linestyle = :dash, linewidth = 2.6)
    p_lo = min(minimum(p_true_pct), minimum(p_raw_pct)) - 1.5
    p_hi_data = max(maximum(p_true_pct), maximum(p_raw_pct))
    p_span = max(p_hi_data - p_lo, 8.0)
    p_hi = p_hi_data + 0.36 * p_span
    draw_legend_pill!(
        axD, cols_c[1] + 5.0, cols_c[end] - 5.0, p_hi_data + 0.06 * p_span, p_hi - 0.02 * p_span,
        LegendEntry[
            le_line("Proj. HYPR", FIG_STYLE.proposed; lw = 3.2),
            le_line("Truth", FIG_STYLE.text; lw = 2.4),
            le_line("Raw Noisy", FIG_STYLE.muted; alpha = 0.75, lw = 2.2),
            le_line("Chosen Ray", FIG_STYLE.ray; style = 1, lw = 2.6),
        ];
        ncols = 2, fontsize = 19,
    )
    xlims!(axD, cols_c[1], cols_c[end])
    ylims!(axD, p_lo, p_hi)

    # =========================================================================
    # Panel E (Full-Width Bottom Strip): Exact Total Photons Preserved (Eqs. 14, 16-17)
    # =========================================================================
    raw_bins  = [yr1[idx], yr2[idx], yr3[idx], yr4[idx]]
    hypr_bins = [yh1[idx], yh2[idx], yh3[idx], yh4[idx]]
    true_bins = [yt1[idx], yt2[idx], yt3[idx], yt4[idx]]
    sum_raw  = raw_bins[1] + raw_bins[2] + raw_bins[3] + raw_bins[4]
    sum_hypr = hypr_bins[1] + hypr_bins[2] + hypr_bins[3] + hypr_bins[4]
    sum_diff = abs(sum_hypr - sum_raw)

    add_panel_header_span!(
        fig, 11, 1, 2,
        "E. Exact Total Photons Kept on Chosen Ray (Eqs. 14, 16-17)",
        @sprintf("Sum Across All 4 Bins: Raw %.1f = Denoised %.1f (Difference = %.1e Photons)", sum_raw, sum_hypr, sum_diff),
    )
    axE = Axis(
        fig[14, 1:2];
        xlabel = "Energy Bin (20-35, 35-55, 55-70, 70+ keV)", ylabel = "Photons on Chosen Ray",
        xticks = ([1.0, 2.0, 3.0, 4.0], ["Bin 1 (20-35 keV)", "Bin 2 (35-55 keV)", "Bin 3 (55-70 keV)", "Bin 4 (70+ keV)"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    xs = [1.0, 2.0, 3.0, 4.0]
    for k in 1:4
        xk = xs[k]
        poly!(axE, [(xk - 0.30, 0.0), (xk - 0.02, 0.0), (xk - 0.02, raw_bins[k]), (xk - 0.30, raw_bins[k])]; color = "#cbd5e1", strokewidth = 0)
        poly!(axE, [(xk + 0.02, 0.0), (xk + 0.30, 0.0), (xk + 0.30, hypr_bins[k]), (xk + 0.02, hypr_bins[k])]; color = bin_color(k), strokewidth = 0)
        lines!(axE, [xk - 0.33, xk + 0.33], [true_bins[k], true_bins[k]]; color = FIG_STYLE.text, linewidth = 3.0)
    end
    scatter!(axE, xs, true_bins; color = FIG_STYLE.text, markersize = 12)
    yE_max = max(maximum(raw_bins), maximum(hypr_bins), maximum(true_bins), 10.0)
    yE_top = 1.28 * yE_max
    draw_legend_pill!(
        axE, 1.10, 3.90, 1.07 * yE_max, 1.24 * yE_max,
        LegendEntry[
            le_box("Raw Noisy", "#cbd5e1"),
            le_box("Denoised", FIG_STYLE.bin3),
            le_dot("Truth", FIG_STYLE.text),
        ];
        ncols = 3, fontsize = 19,
    )
    xlims!(axE, 0.42, 4.58)
    ylims!(axE, 0.0, yE_top)

    for r in (1, 6, 11)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, r == 1 ? Fixed(74) : Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowsize!(fig.layout, 10, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 8972da8c-e444-5d1a-808e-b7b217d60e58
md"""
### Step-by-Step Guide to Figure 4A (Panels A through E, Eqs. 12–17)

1. **Panel A: 3D Gammex Phantom Inside the CT Scanner (Drag to Rotate!).**
   The dark housing marks the **X-Ray Tube**, aiming your single **orange Chosen Ray** (`Channel` set by the slider) through the real 16-rod Gammex 472 phantom onto the bold dark **Active Detector Row** (rows above and below are never mixed!).
2. **Panel B: 3D Active-Row `3 × 3` Same-Parity Patch.**
   Zooms directly onto the active row's detector blocks across same-parity gantry views (`V-2, V0, V+2`, keeping odd and even scan halves strictly independent!): 1 orange center ray surrounded cleanly by its 8 contiguous forest-green neighbors.
3. **Panel C: Unwrapped `3 × 3` Same-Parity Edge-Stopping Weight Grid (Eq. 15).**
   Shows the exact automatic Poisson weights ``w_{ij} = \exp[-(T_i - T_j)^2 / (2(T_i + T_j))]`` on those 9 rays with **no tunable threshold**. Drag the slider across flat water (`Channel 340`), an internal rod edge (`Channel 480`), and the outer body rim (`Channel 238`) and watch cross-edge tiles drop straight to `0.00`!
4. **Panel D: Cleaner Bin 4 Energy Share Without Rounding Edges (Eq. 13).**
   Bold forest-green **Projection HYPR** cuts jagged gray noise while staying locked onto the sharp black **Noise-Free Truth** rod boundaries.
5. **Panel E: Denoised Counts & Exact Total Preservation (Eqs. 14, 16–17).**
   Adding all four denoised bin counts reproduces the raw total photons ``T_i`` identically (see Panel E's subtitle!), proving **Eqs. (16)–(17)** hold exactly.

## 4.2 Translating Denoised Counts into Water and Iodine (Eq. 18)

```math
(\hat{A}_i, \hat{C}_i) = \underset{A_i,\, C_i}{\operatorname{argmin}} \sum_{k=1}^{K} \left[ \lambda_{ik}(A_i, C_i) - \hat{y}_{ik} \log \lambda_{ik}(A_i, C_i) \right] \qquad \text{(Eq. 18)}
```
"""

# ╔═╡ 4a010004-4000-4000-8000-000000000001
let
    d = SEC4_DATA
    col = clamp(Int(sec4_ray_col), 232, 660)
    drop_A = 100.0 * (1.0 - d.rms_A_hypr / max(d.rms_A_raw, 1.0e-9))
    drop_C = 100.0 * (1.0 - d.rms_C_hypr / max(d.rms_C_raw, 1.0e-9))

    sino = decode_mat12(d.sino_split)
    A_raw = decode_vec(d.A_raw); A_hypr = decode_vec(d.A_hypr); A_true = decode_vec(d.A_true)
    C_raw = decode_vec(d.C_raw); C_hypr = decode_vec(d.C_hypr); C_true = decode_vec(d.C_true)
    n_pr = length(A_true)
    cols_pr = Float64[Float64(d.c_prof_start + i - 1) for i in 1:n_pr]
    dC_r = decode_vec(d.dC_raw); dA_r = decode_vec(d.dA_raw)
    dC_h = decode_vec(d.dC_hypr); dA_h = decode_vec(d.dA_hypr)

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Iodine Sinogram (Eq. 18)", @sprintf("Top: Raw Snowy | Bottom: HYPR (-%.0f%%)", drop_A))
    axA = Axis(
        fig[4, 1];
        xlabel = "Detector Position Across Body", ylabel = "Rotation Angle",
        yticks = ([0.0, 90.0, 180.0, 270.0, 360.0], ["0°", "HYPR", "180°", "Raw", "360°"]),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    xs_s = Float64[240.0 + (896.0 * Float64(i - 1) / 179.0) for i in 1:180]
    ys_s = Float64[360.0 * Float64(j - 1) / 179.0 for j in 1:180]
    heatmap!(axA, xs_s, ys_s, sino; colormap = :grays, colorrange = (-35.0, 155.0))
    hlines!(axA, 180.0; color = "#ffffff", linewidth = 3.2)
    xlims!(axA, 240.0, 1136.0)
    ylims!(axA, 0.0, 360.0)

    add_panel_header!(fig, 1, 2, "B. Iodine Profile at 180° (Âᵢ)", "Cuts Iodine Noise Before Recon")
    axB = Axis(
        fig[4, 2];
        xlabel = "Detector Position (Left Half)", ylabel = "Iodine Path (mg/cm²)",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axB, cols_pr, A_raw; color = (FIG_STYLE.muted, 0.55), linewidth = 1.4)
    lines!(axB, cols_pr, A_hypr; color = FIG_STYLE.proposed, linewidth = 3.0)
    lines!(axB, cols_pr, A_true; color = FIG_STYLE.text, linewidth = 2.2)
    if col >= d.c_prof_start && col <= d.c_prof_start + n_pr - 1
        vlines!(axB, Float64(col); color = FIG_STYLE.ray, linestyle = :dash, linewidth = 2.5)
    end
    yB_lo = minimum(A_true) - 25.0
    yB_hi = maximum(A_true) + 75.0
    draw_legend_pill!(
        axB, 268.0, 672.0, yB_hi - 0.28 * (yB_hi - yB_lo), yB_hi - 0.02 * (yB_hi - yB_lo),
        LegendEntry[
            le_line("Proj. HYPR", FIG_STYLE.proposed; lw = 3.0),
            le_line("Truth", FIG_STYLE.text; lw = 2.2),
            le_line("Raw Noisy", FIG_STYLE.muted; lw = 2.0),
            le_line("Chosen Ray", FIG_STYLE.ray; style = 1, lw = 2.4),
        ];
        ncols = 2, fontsize = 18,
    )
    xlims!(axB, cols_pr[1], cols_pr[end])
    ylims!(axB, yB_lo, yB_hi)

    add_panel_header!(fig, 6, 1, "C. Water Profile at 180° (Ĉᵢ)", "Cleans Water & Keeps Steps Sharp")
    axC = Axis(
        fig[9, 1];
        xlabel = "Detector Position (Left Half)", ylabel = "Water Path (g/cm²)",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    lines!(axC, cols_pr, C_raw; color = (FIG_STYLE.muted, 0.55), linewidth = 1.4)
    lines!(axC, cols_pr, C_hypr; color = FIG_STYLE.proposed, linewidth = 3.0)
    lines!(axC, cols_pr, C_true; color = FIG_STYLE.text, linewidth = 2.2)
    if col >= d.c_prof_start && col <= d.c_prof_start + n_pr - 1
        vlines!(axC, Float64(col); color = FIG_STYLE.ray, linestyle = :dash, linewidth = 2.5)
    end
    yC_lo = minimum(C_true) - 2.0
    yC_hi = maximum(C_true) + 12.0
    draw_legend_pill!(
        axC, 268.0, 672.0, yC_hi - 0.28 * (yC_hi - yC_lo), yC_hi - 0.02 * (yC_hi - yC_lo),
        LegendEntry[
            le_line("Proj. HYPR", FIG_STYLE.proposed; lw = 3.0),
            le_line("Truth", FIG_STYLE.text; lw = 2.2),
            le_line("Raw Noisy", FIG_STYLE.muted; lw = 2.0),
            le_line("Chosen Ray", FIG_STYLE.ray; style = 1, lw = 2.4),
        ];
        ncols = 2, fontsize = 18,
    )
    xlims!(axC, cols_pr[1], cols_pr[end])
    ylims!(axC, yC_lo, yC_hi)

    add_panel_header!(fig, 6, 2, "D. Anti-Correlated Error Cloud", @sprintf("Iodine -%.0f%% · Water -%.0f%% · ACNR Ready", drop_A, drop_C))
    axD = Axis(
        fig[9, 2];
        xlabel = "Water Error ΔC (g/cm²)", ylabel = "Iodine Error ΔA (mg/cm²)",
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    hlines!(axD, 0.0; color = FIG_STYLE.gray_light, linestyle = :dash, linewidth = 1.6)
    vlines!(axD, 0.0; color = FIG_STYLE.gray_light, linestyle = :dash, linewidth = 1.6)
    scatter!(axD, dC_r, dA_r; color = (FIG_STYLE.muted, 0.38), markersize = 8)
    scatter!(axD, dC_h, dA_h; color = (FIG_STYLE.proposed, 0.50), markersize = 8)
    xD_lim = 2.4
    yD_lim = 140.0
    draw_legend_pill!(
        axD, 0.35, 2.30, 80.0, 134.0,
        LegendEntry[le_dot("Raw Noisy", FIG_STYLE.muted), le_dot("Proj. HYPR", FIG_STYLE.proposed)];
        ncols = 1, fontsize = 18,
    )
    draw_pill_box!(axD, -2.30, -0.25, -134.0, -80.0)
    text!(axD, -1.27, -107.0; text = @sprintf("Raw r = %.2f\nHYPR r = %.2f", d.corr_raw, d.corr_hypr), align = (:center, :center), fontsize = 18, font = :bold, color = FIG_STYLE.text)
    xlims!(axD, -xD_lim, xD_lim)
    ylims!(axD, -yD_lim, yD_lim)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 4a010005-4000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 4B (Reading Eq. 18 Visually)

1. **Panel A: What Material Decomposition Actually Produces (Split Iodine Sinogram).**
   Instead of four separate energy-bin sinograms, Eq. (18) translates the scan into two separated materials, isolating the **iodine rods alone** as glowing braided sinusoidal ribbons against a dark water background:
   - **Top half (`180°–360°`, Raw Noisy):** Passing raw noisy counts straight into Eq. (18) produces a grainy snowstorm of streaks across the iodine sinogram.
   - **Bottom half (`0°–180°`, Projection HYPR):** Denoising the energy shares first clears away the background snow dramatically (`-64%` iodine noise!) while keeping every narrow sinusoidal rod ribbon sharp.
   - The clean white line at **`180°`** marks the exact horizontal slice plotted in Panels B and C.

2. **Panels B & C: Separated Iodine (``\hat{A}_i``) and Water (``\hat{C}_i``) Profiles.**
   Across the left half of the phantom at `180°`, the bold green **Projection HYPR** curves track the sharp black **Noise-Free Truth** closely while cutting out most of the jagged gray noise in both iodine (Panel B) and water (Panel C), with no rod-edge smearing and no quantitative shift.

3. **Panel D: Quieter *and* Still 100% Valid for Section 5 (Pair Recon & ACNR).**
   Plotting water error ``\Delta C`` against iodine error ``\Delta A`` reveals two critical facts at once:
   - The green **Projection HYPR** cloud is dramatically tighter than the gray **Raw Noisy** cloud (`-64%` iodine error, `-50%` water error).
   - Just as important, **strong negative correlation stays intact** (`HYPR r = -0.75` vs. `Raw r = -0.94`, *"More Iodine = Less Water"*). Notice why the cloud became shorter along the diagonal: Projection HYPR-LR shrank the long diagonal spectral-split error dramatically while leaving the short total-photon axis (``T_i``) untouched. The remaining strong anti-correlation is exactly what Section 5's **Uncorrelated Pair Reconstruction** and **ACNR** will exploit next!

### Why Our Denoised Water & Iodine Stay Valid for Downstream Reconstruction (Section 5)

| Requirement for Downstream Chain | What Could Go Wrong with a Naive Denoiser | Why Projection HYPR-LR Passes Cleanly |
|---|---|---|
| **Quantitative accuracy (no bias)** | Over-smoothing counts or breaking forward-model consistency shifts iodine mg/mL values. | Exact total preservation (Eq. 17) + consistent working Poisson objective (Eq. 18) keeps mean iodine and water error near zero. |
| **Sharp material edges** | Uniform box smoothing blurs narrow iodine vessels and rod steps before FDK. | Tiny `3 × 3` patch with Eq. (15) edge-stopping weights + local-linear plane fit keeps rod edges locked to truth (Panels A–C). |
| **Anti-correlated noise for ACNR & VMIs** | Denoising water and iodine independently breaks noise cancellation between them, ruining ACNR and minimum-noise VMIs. | All 4 energy bins use the **exact same weights ``w_{ij}``** and preserve ``T_i``, keeping strong negative correlation intact (Panel D). |
| **Independent odd/even scan halves** | Mixing adjacent rotation angles contaminates odd/even half-reconstructions used to measure noise covariance ``\beta`` and risk. | Pooling **same-parity views only (`view_stride = 2`)** within one detector row keeps odd and even halves strictly independent! |
"""

# ╔═╡ 4a010006-4000-4000-8000-000000000001
md"""
!!! tip "Section 4 Checkpoint: What We Built and Why It Matters"
    - **Both flaws of classical HYPR-LR are now fixed in projection space:**
      1. Working on strictly positive **total photons ``T_i``** (Eq. 12) eliminates the near-zero division blow-up forever.
      2. Weighting neighbors inside a tiny ``3 \times 3`` same-parity patch by ``w_{ij} = \exp[-(T_i - T_j)^2 / (2(T_i + T_j))]`` (Eq. 15) stops cross-edge pooling automatically with zero tunable threshold, while never mixing detector rows or odd/even angles.
    - **Exact total preservation (Eqs. 16–17):** Projection HYPR-LR cleans only the noisy energy shares ``\hat{p}_{ik}`` while leaving every ray's total photon count ``T_i`` completely untouched (`0` total-count blur).
    - **Huge head start before reconstruction (Eq. 18):** Passing ``\hat{y}_{ik}`` into the working Poisson decomposition objective shrinks both water and iodine sinogram noise dramatically before FDK ever runs.
    - **Where we go next (Section 5):** Turn the remaining steep diagonal anti-correlation in Panel D into an advantage by reconstructing two **noise-uncorrelated** images (the sharp minimum-noise composite ``M`` and its spectral complement ``I_\perp``) with separate filters and ACNR on ``I_\perp`` only.
"""

# ╔═╡ 10000005-0000-4000-8000-000000000001
md"""
# 5. Uncorrelated Pair Reconstruction and ACNR (Eqs. 19–23)

In Section 4 we cut water and iodine projection noise by 50–64%, **yet their remaining errors are still strongly anti-correlated** (guessing too much iodine means guessing too little water). Now we reconstruct those sinograms into 3D CT images with filtered backprojection (FDK). Instead of reconstructing noisy water and iodine directly with different filters (which would break their noise cancellation!), we **rotate them into two noise-uncorrelated images**, filter each with its own FDK window, and apply **Anticorrelated Noise Reduction (ACNR)** to the spectral difference image only.

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figures 5A & 5B |
|---|---|---|
| **``a, c``** | Reconstructed **iodine** (``a``) and **water** (``c``) density images (g/cm³) | Gray anti-correlated cloud in Fig. 5A Panel C |
| **``\mu_{\mathrm{VMI}}(E_0)``** | **Virtual Monoenergetic Image (VMI)** synthesized at energy ``E_0`` keV | CT slices in Fig. 5B Panels B & C |
| **``M`` and ``E^\star``** | **Minimum-noise VMI** ``M`` at the single lowest-noise energy ``E^\star`` (~77 keV on Alpha) | Sharp CT slice in Fig. 5A Panel A |
| **``\beta``** | Noise-decorrelation slope measured from odd/even half-view reconstructions | Removes all ``M``-correlated noise from iodine (Eq. 20) |
| **``I_\perp``** | **Spectral complement** ``a - \beta M`` (carries spectral contrast only; noise uncorrelated with ``M``) | Glowing rod-only image in Fig. 5A Panel B |
| **``\mathcal{A}(E_0), \mathcal{B}(E_0)``** | Energy mixing weights turning ``(M, I_\perp)`` into any VMI at ``E_0`` | Black and rose curves in Fig. 5A Panel D |
| **``W_M(\nu), W_\perp(\nu)``** | Smooth FDK ramp-filter windows for ``M`` (sharp) and ``I_\perp`` (steep noise cut) | Black and rose curves in Fig. 5B Panel A |
"""

# ╔═╡ 5a010002-5000-4000-8000-000000000001
md"""
**Choose Virtual Monoenergetic Energy E₀ (keV):** $(@bind sec5_energy Slider(40:5:140, default = 50, show_value = true))
"""

# ╔═╡ 5a010003-5000-4000-8000-000000000001
let
    d = SEC5_DATA
    E0 = Float64(sec5_energy)
    M_hu = decode_mat12(d.M_proj_hu)
    Ip_mg = decode_mat12(d.Iperp_proj_mg)
    zc = decode_vec(d.z_c); za = decode_vec(d.z_a)
    zM = decode_vec(d.z_M); zI = decode_vec(d.z_Ip)
    Ac = decode_vec(d.A_curve); Bc = decode_vec(d.B_curve)
    Eg = Float64[40.0 + Float64(k) for k in 0:100]

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Minimum-Noise Composite M", @sprintf("At E* = %.0f keV | Body Noise σ = %.1f HU", d.E_star, d.σ_M_hu))
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    heatmap!(axA, M_hu; colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 1, 2, "B. Spectral Complement I⊥ (Eq. 20)", "Water Vanishes | Only Spectral Contrast Glows")
    axB = Axis(fig[4, 2]; aspect = DataAspect())
    hidedecorations!(axB)
    heatmap!(axB, Ip_mg; colormap = :grays, colorrange = (-3.0, 18.0))

    add_panel_header!(fig, 6, 1, "C. Noise Decorrelation (Eq. 20)", "Rotating (a, c) -> (M, I⊥) Removes Correlation")
    axC = Axis(
        fig[9, 1];
        xlabel = "Normalized Noise (c or M)", ylabel = "Normalized Noise (a or I⊥)",
        xticks = [-3.0, -1.5, 0.0, 1.5, 3.0], yticks = [-3.0, -1.5, 0.0, 1.5, 3.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    hlines!(axC, 0.0; color = FIG_STYLE.gray_light, linestyle = :dash, linewidth = 1.6)
    vlines!(axC, 0.0; color = FIG_STYLE.gray_light, linestyle = :dash, linewidth = 1.6)
    scatter!(axC, zc, za; color = (FIG_STYLE.muted, 0.42), markersize = 8)
    scatter!(axC, zM, zI; color = (FIG_STYLE.complement, 0.42), markersize = 8)
    draw_legend_pill!(
        axC, 0.15, 3.65, 2.05, 3.65,
        LegendEntry[le_dot("Water/Iodine (c, a)", FIG_STYLE.muted), le_dot("Pair (M, I⊥)", FIG_STYLE.complement)];
        ncols = 1, fontsize = 18,
    )
    draw_pill_box!(axC, -3.65, -0.25, -3.65, -2.05)
    text!(axC, -1.95, -2.85; text = @sprintf("r(c, a) = %.2f\nr(M, I⊥) = %.2f", d.corr_ac, d.corr_MI), align = (:center, :center), fontsize = 18, font = :bold, color = FIG_STYLE.text)
    xlims!(axC, -3.8, 3.8)
    ylims!(axC, -3.8, 3.8)

    add_panel_header!(fig, 6, 2, "D. VMI Mixing Weights (Eqs. 21-22)", @sprintf("At E* = %.0f keV: A = 1, B = 0 (Pure M)", d.E_star))
    axD = Axis(
        fig[9, 2];
        xlabel = "VMI Energy E₀ (keV)", ylabel = "Mixing Weight (A or B)",
        xticks = [40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    hlines!(axD, 0.0; color = FIG_STYLE.gray_light, linestyle = :dash, linewidth = 1.6)
    vlines!(axD, d.E_star; color = FIG_STYLE.muted, linestyle = :dot, linewidth = 2.4)
    vlines!(axD, E0; color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.6)
    lines!(axD, Eg, Ac; color = FIG_STYLE.text, linewidth = 3.4)
    lines!(axD, Eg, Bc; color = FIG_STYLE.complement, linewidth = 3.6)
    yD_lo = minimum(Bc) - 2.0
    yD_hi = maximum(Bc) + 4.5
    draw_legend_pill!(
        axD, 76.0, 139.0, yD_lo + 0.54 * (yD_hi - yD_lo), yD_hi - 0.03 * (yD_hi - yD_lo),
        LegendEntry[
            le_line("Composite A(E₀)", FIG_STYLE.text; lw = 3.4),
            le_line("Complement B(E₀)", FIG_STYLE.complement; lw = 3.6),
            le_line(@sprintf("Slider E₀ = %.0f", E0), FIG_STYLE.cursor; style = 1, lw = 2.6),
            le_line("Min-Noise E*", FIG_STYLE.muted; style = 2, lw = 2.4),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axD, 38.0, 142.0)
    ylims!(axD, yD_lo, yD_hi)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 0c962011-eb64-531c-8149-85b2f46e6873
md"""
### Step-by-Step Guide to Figure 5A (Reading Eqs. 19–22 Visually)

1. **Panel A: The Sharp Minimum-Noise Composite ``M``.**
   This is our best, cleanest conventional CT image right at ``E^\star`` (`77 keV` on this scan). Every sharp rod boundary and soft-tissue structure lives cleanly inside ``M``, and we will **never** blur or alter ``M`` downstream.

2. **Panel B: The Spectral Complement ``I_\perp = a - \beta M`` (Eq. 20).**
   Look at what subtracting ``\beta M`` does visually: the uniform water body disappears into flat gray, leaving **only** the iodine and calcium spectral differences glowing cleanly against a neutral background!

3. **Panel C: Proof of Noise Decorrelation (Odd/Even Half-View Noise).**
   Inside the uniform solid-water body, the gray dots show original water vs. iodine pixel noise ``(\Delta c, \Delta a)`` tilted strongly along the negative diagonal (`r = -0.86`). After rotating into ``(\Delta M, \Delta I_\perp)`` (rose dots), the cloud turns **completely round and uncorrelated (`r = 0.04`)**! Because their noise is independent, we can now filter and denoise ``I_\perp`` freely **without ever breaking noise cancellation in ``M``**.

4. **Panel D: How ``M`` and ``I_\perp`` Combine into Any VMI Energy (Eqs. 21–22).**
   Watch the rose **Complement weight ``\mathcal{B}(E_0)``** as you slide **``E_0``**:
   - At **`40 keV`**, ``\mathcal{B}`` is huge (`~16`), which gives strong iodine contrast *and* amplifies any noise left inside ``I_\perp``.
   - At **`E^\star` (`77 keV`)**, ``\mathcal{B}(E^\star) = 0`` and ``\mathcal{A}(E^\star) = 1``: the VMI is **pure ``M``** with zero contribution from ``I_\perp``!
   - At **`140 keV`**, ``\mathcal{B}`` turns negative (`~-2.5`), gently suppressing iodine and calcium contrast.

!!! note "Credit & Context: Yes, ACNR Is Classic (Kalender 1988). Here Is What Stays the Same vs. What Changes"
    - **What Kalender et al. (1988) already established:** Anti-correlated noise between reconstructed water ``c`` and iodine ``a`` images, and the classic ACNR algorithm itself (cancelling high-frequency anti-correlated noise via local high-pass regression), are foundational techniques that we **reuse intact** from basis-vmi rather than reinventing.
    - **Why we pair it with ``(M, I_\perp)`` and `PairFilter` here:** Rotating into the uncorrelated pair ``(M, I_\perp)`` first (following Kalender et al., 1988; Grant et al., 2014) lets us (1) extend conventional CT kernel matching (Solomon et al., 2012; Winslow et al., 2017) to spectral VMIs using two separate FDK windows ``(W_M, W_\perp)``, (2) keep ``M``'s sharpness and noise floor completely untouched by running classic ACNR on ``I_\perp`` **only**, and (3) pass the cleaned ``(M, I_\perp)`` pair straight into Section 6's image-domain HYPR-LR!
"""

# ╔═╡ 5a010004-5000-4000-8000-000000000001
let
    d = SEC5_DATA
    E0 = Float64(sec5_energy)
    ei = clamp(div(Int(sec5_energy) - 40, 5) + 1, 1, 21)
    f1e = d.f1_slider[ei]
    f2e = d.f2_slider[ei]
    σ_before = d.σ_proj_slider[ei]
    σ_after  = d.σ_acnr_slider[ei]
    σ_drop = 100.0 * (1.0 - σ_after / max(σ_before, 1.0e-9))

    vmi_before = synth_vmi_hu(decode_mat12(d.w_proj), decode_mat12(d.a_proj), f1e, f2e)
    vmi_after  = synth_vmi_hu(decode_mat12(d.w_acnr), decode_mat12(d.a_acnr), f1e, f2e)

    E_n = Float64[40.0 + 2.0 * Float64(k) for k in 0:50]
    σ_raw  = decode_vec(d.σ_raw_curve)
    σ_proj = decode_vec(d.σ_proj_curve)
    σ_acnr = decode_vec(d.σ_acnr_curve)

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Two FDK Filter Windows (Eq. 23)", "Only Setting Fitted Per Scanner (Hardcoded)")
    axA = Axis(
        fig[4, 1];
        xlabel = "Spatial Frequency ν (Fraction of Nyquist)", ylabel = "Filter Weight W(ν)",
        xticks = [0.0, 0.25, 0.5, 0.75, 1.0], yticks = [0.0, 0.25, 0.5, 0.75, 1.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    νg = Float64[Float64(k) / 100.0 for k in 0:100]
    WM = Float64[exp(-(ν / 0.5)^2.0) for ν in νg]
    Wp = Float64[exp(-(ν / 0.45)^6.0) for ν in νg]
    lines!(axA, νg, WM; color = FIG_STYLE.text, linewidth = 3.6)
    lines!(axA, νg, Wp; color = FIG_STYLE.complement, linewidth = 3.6)
    draw_legend_pill!(
        axA, 0.40, 0.99, 0.66, 0.98,
        LegendEntry[le_line("Composite (n = 2)", FIG_STYLE.text; lw = 3.6), le_line("Complement (n = 6)", FIG_STYLE.complement; lw = 3.6)];
        ncols = 1, fontsize = 18,
    )
    xlims!(axA, 0.0, 1.0)
    ylims!(axA, -0.04, 1.06)

    add_panel_header!(fig, 1, 2, @sprintf("B. Before ACNR: %.0f keV VMI", E0), @sprintf("Proj. HYPR + PairFilter | Body σ = %.1f HU", σ_before))
    axB = Axis(fig[4, 2]; aspect = DataAspect())
    hidedecorations!(axB)
    heatmap!(axB, vmi_before; colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 6, 1, @sprintf("C. After ACNR: %.0f keV VMI", E0), @sprintf("ACNR on I⊥ Only | Body σ = %.1f HU (-%.0f%%)", σ_after, max(σ_drop, 0.0)))
    axC = Axis(fig[9, 1]; aspect = DataAspect())
    hidedecorations!(axC)
    heatmap!(axC, vmi_after; colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 6, 2, "D. VMI Noise Across Energy", "ACNR Lowers Wings, Leaves E* Floor Untouched")
    axD = Axis(
        fig[9, 2];
        xlabel = "VMI Energy E₀ (keV)", ylabel = "Body Noise σ (HU)",
        xticks = [40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vlines!(axD, E0; color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.6)
    lines!(axD, E_n, σ_raw;  color = FIG_STYLE.muted, linestyle = :dash, linewidth = 3.0)
    lines!(axD, E_n, σ_proj; color = FIG_STYLE.text, linewidth = 3.2)
    lines!(axD, E_n, σ_acnr; color = FIG_STYLE.acnr, linewidth = 3.6)
    yD_top = 1.15 * maximum(σ_raw)
    draw_legend_pill!(
        axD, 76.0, 139.0, 0.54 * yD_top, 0.96 * yD_top,
        LegendEntry[
            le_line("Raw FDK", FIG_STYLE.muted; style = 1, lw = 3.0),
            le_line("Proj. HYPR", FIG_STYLE.text; lw = 3.2),
            le_line("+ Classic ACNR", FIG_STYLE.acnr; lw = 3.6),
            le_line(@sprintf("Slider E₀ = %.0f", E0), FIG_STYLE.cursor; style = 1, lw = 2.6),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axD, 38.0, 142.0)
    ylims!(axD, 0.0, yD_top)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 5a010005-5000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 5B (Reading Eq. 23 & ACNR Visually)

1. **Panel A: Two Smooth FDK Windows (`PairFilter`, Eq. 23).**
   Compare the black **Composite window ``W_M``** (gentle `n = 2` roll-off keeping diagnostic edge sharpness) against the rose **Complement window ``W_\perp``** (steep `n = 6` cliff cutting off high-frequency spectral noise). Because ``M`` and ``I_\perp`` are uncorrelated, filtering ``I_\perp`` harder never ruins noise cancellation in ``M``!

2. **Panels B & C: Live Before-vs.-After ACNR at Your Chosen Energy ``E_0``.**
   Compare the exact same reconstructed CT slice before (Panel B) and after (Panel C) running classic Kalender (1988) ACNR on ``I_\perp`` only:
   *Try this:* Drag the **VMI Energy ``E_0``** slider above:
   - At **`40 keV`**, Panel C is noticeably smoother than Panel B while every rod boundary stays crisp!
   - At **`75–80 keV` (near ``E^\star``)**, Panels B and C become **virtually identical**, proving visually that ACNR leaves the composite ``M`` completely untouched!

3. **Panel D: The Classic VMI Noise "U-Curve" Collapses Step by Step.**
   Follow the three curves across `40–140 keV`:
   - **Dashed gray (Raw FDK):** Explodes steeply at low energy (`40 keV`).
   - **Solid black (Proj. HYPR):** Section 4's `3 × 3` count pooling already knocks down the entire `40 keV` wing dramatically.
   - **Bold ochre (+ Classic ACNR):** Pulls the `40 keV` and `140 keV` wings down further while touching the exact same minimum floor at ``E^\star``. Yet look at `40 keV`: there is **still** excess spectral noise left in ``I_\perp`` compared to the floor at ``E^\star``, which sets up **Section 6 (Image-Domain HYPR-LR)**!
"""

# ╔═╡ 5a010006-5000-4000-8000-000000000001
md"""
!!! tip "Section 5 Checkpoint: What We Built and Why It Matters"
    - **Why we never filter raw water and iodine differently:** Their noise is strongly anti-correlated (Fig. 5A Panel C); mismatched filters would break noise cancellation.
    - **The uncorrelated pair ``(M, I_\perp)`` (Eqs. 19–22):** Rotating into the sharp minimum-noise VMI ``M`` and the noise-independent complement ``I_\perp = a - \beta M`` (using odd/even half-view covariance) lets every VMI be synthesized cleanly as ``\mathcal{A}(E_0) M + \mathcal{B}(E_0) I_\perp``.
    - **Separate FDK windows + classic Kalender (1988) ACNR on ``I_\perp`` only (Eq. 23):** The fitted window pair ``(W_M, W_\perp)`` is the **only** scanner-specific setting in the entire chain; classic ACNR (reused directly from Kalender 1988 / basis-vmi) then cleans ``I_\perp`` only, leaving ``M``'s sharpness and noise texture untouched.
    - **Where we go next (Section 6):** Remove the remaining spectral noise wing in ``I_\perp`` using **additive image-domain HYPR-LR** guided by ``M``'s local noise, with automatic risk-based window selection!
"""

# ╔═╡ 10000006-0000-4000-8000-000000000001
md"""
# 6. Image-Domain HYPR-LR and Risk-Based Window Selection (Eqs. 24–29)

At the end of Section 5, our sharp minimum-noise composite ``M`` is already quiet (`~26 HU`), yet the spectral complement ``I_\perp`` still carries noticeable mottled noise that drives `40 keV` VMI noise up above `100 HU`. Now we apply the **image-domain HYPR-LR** step to ``I_\perp`` within each slice (adjacent slices are never combined!), using **``M``'s own local noise** to stop averaging across edges and using **odd/even half-view risk** to pick the optimal window width automatically.

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figures 6A & 6B |
|---|---|---|
| **``v_i``** | Local noise variance of ``M`` at pixel ``i`` (measured in a `15 × 15` box from odd/even halves) | Sets the automatic edge scale in Fig. 6A Panel B |
| **``w_{ij}``** | Composite-guided edge-stopping weight comparing ``M_i`` and ``M_j`` in units of ``v_i + v_j`` | Green rod-edge footprint in Fig. 6A Panel B |
| **``\tilde{I}_{\perp,i}``** | **Denoised spectral complement** (additive average of ``I_\perp``; never divides by ``M``!) | Velvet-clean complement slice in Fig. 6A Panel D |
| **``\tilde{a}, \tilde{c}``** | Final **denoised iodine** and **water** images recombined from untouched ``M`` and ``\tilde{I}_\perp`` | Final iodine slice in Fig. 6B Panel C |
| **``\tilde{\mu}_{\mathrm{VMI}}(E_0)``** | Final **Proposed VMI** at energy ``E_0`` keV | Final clean CT slice in Fig. 6B Panel B; green curve in Panel D |
"""

# ╔═╡ 6a010002-6000-4000-8000-000000000001
md"""
**Inspect Window Width (Voxels, Figure 6A):** $(@bind sec6_width Select([3, 5, 7, 11, 15, 21, 31, 41], default = 31))
"""

# ╔═╡ 6a010003-6000-4000-8000-000000000001
let
    d = SEC6A_DATA
    W_sel = Int(sec6_width)
    hw = div(W_sel, 2)
    M_hu = decode_mat12(d.M_proj_hu)
    M_z = decode_mat18(d.M_z)
    v_z = decode_mat18(d.v_z)
    M_z_hu = Matrix{Float64}(undef, 41, 41)
    inv_f2s = 1.0 / d.f2s
    for j in 1:41, i in 1:41
        M_z_hu[i, j] = 1000.0 * (M_z[i, j] * inv_f2s - 1.0)
    end
    mc = M_z[21, 21]
    vc = v_z[21, 21]

    # Pick the exact cached denoised complement slice for W_sel.
    w_idx = W_sel == 3 ? 1 : W_sel == 5 ? 2 : W_sel == 7 ? 3 : W_sel == 11 ? 4 : W_sel == 15 ? 5 : W_sel == 21 ? 6 : W_sel == 31 ? 7 : 8
    ip_p = W_sel == 3 ? d.Ip_w.w3 : W_sel == 5 ? d.Ip_w.w5 : W_sel == 7 ? d.Ip_w.w7 : W_sel == 11 ? d.Ip_w.w11 : W_sel == 15 ? d.Ip_w.w15 : W_sel == 21 ? d.Ip_w.w21 : W_sel == 31 ? d.Ip_w.w31 : d.Ip_w.w41
    Ip_disp = decode_mat12(ip_p)
    σ_ip_w = d.σ_ip_by_w[w_idx]

    ws = [3.0, 5.0, 7.0, 11.0, 15.0, 21.0, 31.0, 41.0]
    r_min = minimum(d.risk_vals)
    risk_rel = Float64[d.risk_vals[k] - r_min for k in 1:8]
    best_i = 7
    for k in 1:8
        if d.risk_vals[k] == r_min
            best_i = k
            break
        end
    end

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Composite M (Zoom Location)", @sprintf("White Box = Panel B | Local Noise %.0f–%.0f HU", d.σ_rim_hu, d.σ_center_hu))
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    heatmap!(axA, M_hu; colormap = :grays, colorrange = (-150.0, 350.0))
    lines!(axA, [d.bx0, d.bx1, d.bx1, d.bx0, d.bx0], [d.by0, d.by0, d.by1, d.by1, d.by0]; color = "#000000", linewidth = 6.0)
    lines!(axA, [d.bx0, d.bx1, d.bx1, d.bx0, d.bx0], [d.by0, d.by0, d.by1, d.by1, d.by0]; color = "#ffffff", linewidth = 3.2)

    add_panel_header!(fig, 1, 2, "B. Zoomed Rod + Weights (Eq. 25)", @sprintf("Green = Active wᵢⱼ | Dot = Center | W = %d px", W_sel))
    axB = Axis(
        fig[4, 2];
        xlabel = "Offset x (Pixels Inside White Box)", ylabel = "Offset y (Pixels)",
        xticks = [-20.0, -10.0, 0.0, 10.0, 20.0], yticks = [-20.0, -10.0, 0.0, 10.0, 20.0],
        aspect = DataAspect(),
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    offs = Float64[Float64(k) for k in -20:20]
    heatmap!(axB, offs, offs, M_z_hu; colormap = :grays, colorrange = (-150.0, 350.0))
    for dj in -hw:hw, di in -hw:hw
        ii = 21 + di; jj = 21 + dj
        if ii >= 1 && ii <= 41 && jj >= 1 && jj <= 41
            dm = mc - M_z[ii, jj]
            w = exp(-(dm * dm) / (2.0 * (vc + v_z[ii, jj])))
            if w > 0.10
                x0 = Float64(di) - 0.5; x1 = Float64(di) + 0.5
                y0 = Float64(dj) - 0.5; y1 = Float64(dj) + 0.5
                poly!(axB, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]; color = (FIG_STYLE.proposed, 0.58 * w), strokewidth = 0)
            end
        end
    end
    bx = Float64(hw) + 0.5
    lines!(axB, [-bx, bx, bx, -bx, -bx], [-bx, -bx, bx, bx, -bx]; color = "#000000", linewidth = 4.2)
    lines!(axB, [-bx, bx, bx, -bx, -bx], [-bx, -bx, bx, bx, -bx]; color = "#ffffff", linestyle = :dash, linewidth = 2.4)
    scatter!(axB, [0.0], [0.0]; color = "#000000", markersize = 18)
    scatter!(axB, [0.0], [0.0]; color = "#ffffff", markersize = 10)
    xlims!(axB, -20.5, 20.5)
    ylims!(axB, -20.5, 20.5)

    add_panel_header!(fig, 6, 1, "C. Auto Window Selection by Risk", @sprintf("Blind Odd/Even Risk Picks W = %d px", d.best_W))
    axC = Axis(
        fig[9, 1];
        xlabel = "Candidate Window Width (Pixels)", ylabel = "Excess Risk (mg/mL)²",
        xticks = [3.0, 7.0, 11.0, 15.0, 21.0, 31.0, 41.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vlines!(axC, Float64(W_sel); color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.6)
    lines!(axC, ws, risk_rel; color = FIG_STYLE.complement, linewidth = 3.4)
    scatter!(axC, ws, risk_rel; color = FIG_STYLE.complement, markersize = 13)
    scatter!(axC, [Float64(d.best_W)], [risk_rel[best_i]]; color = "#ffffff", markersize = 22)
    scatter!(axC, [Float64(d.best_W)], [risk_rel[best_i]]; color = FIG_STYLE.proposed, markersize = 15)
    yC_max = max(maximum(risk_rel), 0.1)
    yC_top = 1.48 * yC_max
    leg_x0 = W_sel >= 31 ? 7.5 : 18.5
    leg_x1 = W_sel >= 31 ? 29.0 : 41.5
    draw_legend_pill!(
        axC, leg_x0, leg_x1, 0.92 * yC_max, 1.42 * yC_max,
        LegendEntry[
            le_line("Odd/Even Risk", FIG_STYLE.complement; lw = 3.4),
            le_dot(@sprintf("Auto Pick (W=%d)", d.best_W), FIG_STYLE.proposed),
            le_line(@sprintf("Slider (W=%d)", W_sel), FIG_STYLE.cursor; style = 1, lw = 2.6),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axC, 1.0, 43.0)
    ylims!(axC, -0.06 * yC_max, yC_top)

    add_panel_header!(fig, 6, 2, "D. Denoised Complement Ĩ⊥", @sprintf("Width = %d px | Body Noise σ = %.2f mg/mL", W_sel, σ_ip_w))
    axD = Axis(fig[9, 2]; aspect = DataAspect())
    hidedecorations!(axD)
    heatmap!(axD, Ip_disp; colormap = :grays, colorrange = (-3.0, 18.0))

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 6a010004-6000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 6A (Reading Eqs. 24–25 & Risk Selection Visually)

1. **Panel A: Where We Zoom on the Full Composite ``M``.**
   Start with the full reconstructed composite CT image ``M`` so you know exactly where we are in the phantom. The crisp white square marks a `41 × 41` pixel region sitting right on the circular rim of a bright iodine rod. Behind the scenes, Eq. (25) measures local noise ``\sqrt{v_i}`` in a `15 × 15` box around every pixel from the odd/even half-view difference (`~30 HU` in the thick center down to `~23 HU` near the rim), adapting automatically with zero tunable threshold.

2. **Panel B: Zoomed CT Rod with Live Eq. (25) Weights ``w_{ij}`` (Zero Shape Rules!).**
   Zoom straight inside Panel A's white box! The dashed `W × W` search window is centered on a pixel just inside the bright iodine rod (black/white center dot). Notice that **Eq. (25) knows nothing about circles or rods**: it simply evaluates ``\exp[-(M_i - M_j)^2 / (2(v_i + v_j))]`` at every pixel in the square. Every neighbor whose composite CT value ``M_j`` stays within roughly `1–2` noise standard deviations (`~40–80 HU` here) of the center pixel lights up **forest green**, whereas any neighbor sitting several noise standard deviations away from ``M_i`` (like the dark water pixels outside, which are `> 8` noise standard deviations darker) automatically drops to **`w ≈ 0`**! That purely statistical test is why the green footprint stops right along the real anatomy without any boundary detector or hand-tuned threshold.

3. **Panel C: Automatic Window Selection by Blind Odd/Even Risk.**
   The rose curve plots the odd/even half-view risk of ``I_\perp`` across all 8 candidate widths (`3` to `41` pixels) without ever seeing ground truth:
   - At tiny widths (`3` or `5`), noise is still high (high risk).
   - At the forest-green **Auto Pick**, noise and bias hit their lowest total error.
   - Pushing wider risks smearing faint structures that have weak contrast in ``M``.

4. **Panel D: The Velvet-Clean Denoised Complement ``\tilde{I}_\perp`` (Eq. 24).**
   Compare Panel D directly against **Figure 5A Panel B** (same `-3` to `18 mg/mL` window): switching the window dropdown from `3` → `15` → `31` melts away the mottled background noise in ``I_\perp`` while every glowing rod edge stays sharp!
"""

# ╔═╡ 6b010002-6000-4000-8000-000000000001
md"""
## 6.2 Recombining into Final Basis Images & VMIs (Eqs. 26–29)

```math
\tilde{a} = \beta M + \tilde{I}_\perp \;\; \text{(Eq. 26)}, \quad
\tilde{c} = \frac{M - f_1(E^\star)\tilde{a}}{f_2(E^\star)} \;\; \text{(Eq. 27)}, \quad
\tilde{\mu}_{\mathrm{VMI}}(E_0) = \mathcal{A}(E_0) M + \mathcal{B}(E_0)\tilde{I}_\perp \;\; \text{(Eqs. 28–29)}
```

**Choose VMI Energy E₀ (keV, Figure 6B):** $(@bind sec6_energy Slider(40:5:140, default = 50, show_value = true))
"""

# ╔═╡ 6b010003-6000-4000-8000-000000000001
let
    d = SEC6B_DATA
    E0 = Float64(sec6_energy)
    ei = clamp(div(Int(sec6_energy) - 40, 5) + 1, 1, 21)
    f1e = d.f1_slider[ei]
    f2e = d.f2_slider[ei]
    σ_acnr_e = d.σ_acnr_slider[ei]
    σ_prop_e = d.σ_prop_slider[ei]
    σ_drop = 100.0 * (1.0 - σ_prop_e / max(σ_acnr_e, 1.0e-9))

    vmi_acnr = synth_vmi_hu(decode_mat12(d.w_acnr), decode_mat12(d.a_acnr), f1e, f2e)
    a_fin = decode_mat12(d.a_fin)
    vmi_fin  = synth_vmi_hu(decode_mat12(d.w_fin), a_fin, f1e, f2e)
    a_fin_mg = Matrix{Float64}(undef, size(a_fin, 1), size(a_fin, 2))
    nx, ny = size(a_fin)
    cx = Float64(nx + 1) * 0.5; cy = Float64(ny + 1) * 0.5
    r2_max = (0.485 * Float64(min(nx, ny)))^2
    for j in 1:ny, i in 1:nx
        dx = Float64(i) - cx; dy = Float64(j) - cy
        a_fin_mg[i, j] = (dx * dx + dy * dy > r2_max) ? -5.0 : 1000.0 * a_fin[i, j]
    end

    E_n = Float64[40.0 + 2.0 * Float64(k) for k in 0:50]
    σ_raw  = decode_vec(d.σ_raw_curve)
    σ_proj = decode_vec(d.σ_proj_curve)
    σ_acnr = decode_vec(d.σ_acnr_curve)
    σ_prop = decode_vec(d.σ_prop_curve)

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, @sprintf("A. Before Img HYPR: %.0f keV", E0), @sprintf("Proj. HYPR + ACNR | Body σ = %.1f HU", σ_acnr_e))
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    heatmap!(axA, vmi_acnr; colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 1, 2, @sprintf("B. Final Proposed: %.0f keV", E0), @sprintf("+ Image HYPR | Body σ = %.1f HU (-%.0f%%)", σ_prop_e, max(σ_drop, 0.0)))
    axB = Axis(fig[4, 2]; aspect = DataAspect())
    hidedecorations!(axB)
    heatmap!(axB, vmi_fin; colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 6, 1, "C. Final Iodine Image ã (Eq. 26)", @sprintf("Recombined βM + Ĩ⊥ | Body σ = %.2f mg/mL", d.σ_a_final_mg))
    axC = Axis(fig[9, 1]; aspect = DataAspect())
    hidedecorations!(axC)
    heatmap!(axC, a_fin_mg; colormap = :grays, colorrange = (-3.0, 18.0))

    add_panel_header!(fig, 6, 2, "D. Full Chain VMI Noise Collapse", "Low-Energy Wing Drops Nearly Flat to M Floor!")
    axD = Axis(
        fig[9, 2];
        xlabel = "VMI Energy E₀ (keV)", ylabel = "Body Noise σ (HU)",
        xticks = [40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vlines!(axD, E0; color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.6)
    lines!(axD, E_n, σ_raw;  color = FIG_STYLE.muted, linestyle = :dash, linewidth = 3.0)
    lines!(axD, E_n, σ_proj; color = FIG_STYLE.text, linewidth = 3.0)
    lines!(axD, E_n, σ_acnr; color = FIG_STYLE.acnr, linewidth = 3.2)
    lines!(axD, E_n, σ_prop; color = FIG_STYLE.proposed, linewidth = 4.2)
    yD_top = 1.15 * maximum(σ_raw)
    draw_legend_pill!(
        axD, 74.0, 139.0, 0.42 * yD_top, 0.96 * yD_top,
        LegendEntry[
            le_line("Raw FDK", FIG_STYLE.muted; style = 1, lw = 3.0),
            le_line("Proj. HYPR", FIG_STYLE.text; lw = 3.0),
            le_line("+ Classic ACNR", FIG_STYLE.acnr; lw = 3.2),
            le_line("Proposed Chain", FIG_STYLE.proposed; lw = 4.2),
            le_line(@sprintf("Slider E₀ = %.0f", E0), FIG_STYLE.cursor; style = 1, lw = 2.6),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axD, 38.0, 142.0)
    ylims!(axD, 0.0, yD_top)

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 6b010004-6000-4000-8000-000000000001
md"""
!!! note "Honest Physical Limitation (Why We Check the XCAT Heart in Section 8)"
    Because the weights ``w_{ij}`` in **Eq. (25)** depend **only on ``M``**, image-domain HYPR-LR protects every edge that is visible in ``M``. Small or faint iodinated structures whose contrast in ``M`` is weak (such as a low-contrast coronary lesion or subtle plaque) can receive less edge protection in ``I_\perp``. That exact trade-off is why we keep the projection patch tiny (`3 × 3`), select the image window automatically by risk, and test directly on the **0.39 mm XCAT coronary artery** in **Section 8**!
"""

# ╔═╡ 6b010005-6000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 6B (Reading Eqs. 26–29 Visually)

1. **Panels A & B: Dramatic Final Cleanup at Low Energy (e.g., ``50 keV``) with Zero Edge Blur.**
   Compare **Before Image HYPR** (Panel A, `Proj. HYPR + Classic ACNR`) directly against **Final Proposed** (Panel B, adding Image HYPR on ``I_\perp``) on the exact same `-150` to `350 HU` display window:
   - At **`50 keV`** (and even more starkly down at **`40 keV`**), the noisy grainy texture across the solid-water body collapses dramatically while every single iodine and calcium rod stays crisp and bright!
   - *Try this:* Sweep **``E_0``** from `40` → `50` → `75` → `140 keV` and watch how smooth and uniform the image noise stays across the entire energy spectrum!

2. **Panel C: Clean Final Iodine Map ``\tilde{a}`` (Eq. 26).**
   Recombining ``\tilde{a} = \beta M + \tilde{I}_\perp`` gives a crisp, quantitative iodine map (`mg/mL`) with low background noise and sharp rod circles.

3. **Panel D: The Entire Chain's Noise Collapse in One Picture.**
   Trace the four progressive stages from `Raw FDK` (dashed gray) → `Proj. HYPR` (black) → `+ Classic ACNR` (ochre) → **Final Proposed Chain** (bold forest green): the massive `40 keV` noise wall collapses almost all the way down onto the minimum-noise composite floor (`~26 HU`), making low-energy VMIs nearly as quiet as conventional 70–80 keV CT!
"""

# ╔═╡ 6b010006-6000-4000-8000-000000000001
md"""
!!! tip "Section 6 Checkpoint: What We Built and Why It Matters"
    - **Zero blow-up in air or lung (Eq. 24):** Additive pooling of ``I_\perp`` never divides by the composite ``M``, permanently solving classical HYPR-LR's near-zero instability from Section 3.
    - **Adaptive edge-stopping & automatic window width (Eq. 25):** Local `15 × 15` odd/even variance ``v_i`` stops averaging across rod boundaries with zero tunable edge threshold (Fig. 6A Panel B), and blind odd/even risk picks the optimal width from `{3..41}` automatically (Panel C), strictly within each 2D slice.
    - **Composite ``M`` stays untouched (Eqs. 26–29):** Every final VMI inherits ``M``'s exact FDK resolution and noise floor while stripping away the spectral noise wings in ``I_\perp`` (Fig. 6B Panel D).
    - **Where we go next (Section 7):** Dissect that exact VMI noise curve analytically with **Eq. (30)** (separating the composite floor, spectral complement wing, and cross term across every building block).
"""

# ╔═╡ 10000007-0000-4000-8000-000000000001
md"""
# 7. VMI Noise as a Function of Energy (Eq. 30)

In **Figure 6B Panel D**, you watched the low-energy VMI noise curve drop stage by stage from `Raw FDK` down to the `Proposed Chain`. Here we explain **why** every VMI noise curve has that exact shape using a simple 3-parameter formula (**Eq. 30**) that works both on our simulated stages *and* on real clinical scanners whose internal images are hidden inside a vendor black box!

### First: How to Read the Symbols in This Section

| Symbol | Plain-English Meaning | Where You See It in Figure 7 |
|---|---|---|
| **``\sigma_{\mathrm{HU}}(E)``** | CT-number noise standard deviation (HU) of a VMI at energy ``E`` keV | Smooth fitted curves vs. measured dots in Fig. 7 Panels A & B |
| **``\sigma_M``** | Noise of the sharp **minimum-noise composite ``M``** (reported in HU at ``E^\star``) | Flat dotted floor in Fig. 7 Panel B; table column 2 |
| **``\sigma_\perp``** | Noise left inside the **spectral complement ``I_\perp``** (mg/mL of iodine) | Collapsing rose wing in Fig. 7 Panel B; table column 3 |
| **``\rho``** | Noise correlation between ``M`` and ``I_\perp`` (near `0` after Section 5's rotation) | Cross term in Eq. (30); listed in the summary table below |
| **``\mu_{\mathrm{w}}(E)``** | X-ray attenuation of pure water at energy ``E`` keV (converts attenuation to HU) | Scales the square-root noise into Hounsfield Units in Eq. (30) |
"""

# ╔═╡ 7a010002-7000-4000-8000-000000000001
md"""
**Inspect Chain Stage (Panel B):** $(@bind sec7_arm Select(["Raw FDK", "Proj. HYPR", "+ Classic ACNR", "Proposed Chain"], default = "Proposed Chain"))

**Choose VMI Energy E₀ (keV):** $(@bind sec7_energy Slider(40:5:140, default = 50, show_value = true))
"""

# ╔═╡ 7a010003-7000-4000-8000-000000000001
let
    d = SEC7_DATA
    E0 = Float64(sec7_energy)
    arm_str = String(sec7_arm)
    f2d = decode_vec(d.f2_dense)
    Ad  = decode_vec(d.A_dense)
    Bd  = decode_vec(d.B_dense)
    Ed  = Float64[40.0 + Float64(k) for k in 0:100]
    E11 = Float64[40.0 + 10.0 * Float64(k) for k in 0:10]

    function eval_eq30(st)
        tot = Vector{Float64}(undef, 101)
        flr = Vector{Float64}(undef, 101)
        wng = Vector{Float64}(undef, 101)
        sM = st.sM_raw; sP = st.sP_raw; rh = st.rho
        for k in 1:101
            sc = 1000.0 / f2d[k]
            aM = Ad[k] * sM
            bP = Bd[k] * sP
            flr[k] = sc * abs(aM)
            wng[k] = sc * abs(bP)
            tot[k] = sc * sqrt(max(aM * aM + bP * bP + 2.0 * aM * bP * rh, 1.0e-30))
        end
        return tot, flr, wng
    end

    t_raw,  _, _ = eval_eq30(d.raw)
    t_proj, _, _ = eval_eq30(d.proj)
    t_acnr, _, _ = eval_eq30(d.acnr)
    t_prop, _, _ = eval_eq30(d.prop)

    sel = arm_str == "Raw FDK" ? d.raw : arm_str == "Proj. HYPR" ? d.proj : arm_str == "+ Classic ACNR" ? d.acnr : d.prop
    sel_col = arm_str == "Raw FDK" ? FIG_STYLE.muted : arm_str == "Proj. HYPR" ? FIG_STYLE.text : arm_str == "+ Classic ACNR" ? FIG_STYLE.acnr : FIG_STYLE.proposed
    sel_dash = (arm_str == "Raw FDK")
    c_tot, c_flr, c_wng = eval_eq30(sel)

    drop_perp = 100.0 * (1.0 - d.prop.sigma_perp_mg / d.raw.sigma_perp_mg)

    fig = Figure(size = (1460, 650), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, "A. Eq. (30) Fit Across All 4 Stages", @sprintf("σ_M Steady (%.1f HU) | σ_⊥ Cut %.0f%% Across Chain", d.prop.sigma_M_hu, drop_perp))
    axA = Axis(
        fig[4, 1];
        xlabel = "VMI Energy E (keV)", ylabel = "Body Noise σ (HU)",
        xticks = [40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vlines!(axA, E0; color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.4)
    lines!(axA, Ed, t_raw;  color = FIG_STYLE.muted, linestyle = :dash, linewidth = 3.0)
    scatter!(axA, E11, decode_vec(d.raw.σ_11); color = FIG_STYLE.muted, markersize = 10)
    lines!(axA, Ed, t_proj; color = FIG_STYLE.text, linewidth = 3.0)
    scatter!(axA, E11, decode_vec(d.proj.σ_11); color = FIG_STYLE.text, markersize = 10)
    lines!(axA, Ed, t_acnr; color = FIG_STYLE.acnr, linewidth = 3.2)
    scatter!(axA, E11, decode_vec(d.acnr.σ_11); color = FIG_STYLE.acnr, markersize = 10)
    lines!(axA, Ed, t_prop; color = FIG_STYLE.proposed, linewidth = 4.0)
    scatter!(axA, E11, decode_vec(d.prop.σ_11); color = FIG_STYLE.proposed, markersize = 10)
    yA_top = 1.15 * maximum(t_raw)
    legA_x0 = E0 >= 75.0 ? 42.0 : 82.0
    legA_x1 = E0 >= 75.0 ? 92.0 : 140.0
    draw_legend_pill!(
        axA, legA_x0, legA_x1, 0.52 * yA_top, 0.96 * yA_top,
        LegendEntry[
            le_line("Raw FDK", FIG_STYLE.muted; style = 1, lw = 3.0),
            le_line("Proj. HYPR", FIG_STYLE.text; lw = 3.0),
            le_line("+ Classic ACNR", FIG_STYLE.acnr; lw = 3.2),
            le_line("Proposed Chain", FIG_STYLE.proposed; lw = 4.0),
            le_line(@sprintf("Slider E₀ = %.0f", E0), FIG_STYLE.cursor; style = 1, lw = 2.4),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axA, 38.0, 142.0)
    ylims!(axA, 0.0, yA_top)

    add_panel_header!(fig, 1, 2, "B. Inside Eq. (30): " * arm_str, @sprintf("σ_M = %.1f HU | σ_⊥ = %.2f mg/mL | ρ = %.2f", sel.sigma_M_hu, sel.sigma_perp_mg, sel.rho))
    axB = Axis(
        fig[4, 2];
        xlabel = "VMI Energy E (keV)", ylabel = "Noise Component (HU)",
        xticks = [40.0, 60.0, 80.0, 100.0, 120.0, 140.0],
        xlabelsize = FIG_STYLE.label_fs, ylabelsize = FIG_STYLE.label_fs,
        xticklabelsize = FIG_STYLE.tick_fs, yticklabelsize = FIG_STYLE.tick_fs,
        xticksize = FIG_STYLE.tick_size, yticksize = FIG_STYLE.tick_size,
        xtickwidth = FIG_STYLE.spine_lw, ytickwidth = FIG_STYLE.spine_lw,
        spinewidth = FIG_STYLE.spine_lw, bottomspinecolor = FIG_STYLE.spine, leftspinecolor = FIG_STYLE.spine,
        xgridvisible = false, ygridvisible = false, topspinevisible = false, rightspinevisible = false,
    )
    vlines!(axB, E0; color = FIG_STYLE.cursor, linestyle = :dash, linewidth = 2.4)
    lines!(axB, Ed, c_flr; color = FIG_STYLE.text, linestyle = :dot, linewidth = 3.4)
    lines!(axB, Ed, c_wng; color = FIG_STYLE.complement, linewidth = 3.4)
    if sel_dash
        lines!(axB, Ed, c_tot; color = sel_col, linestyle = :dash, linewidth = 4.0)
    else
        lines!(axB, Ed, c_tot; color = sel_col, linewidth = 4.0)
    end
    scatter!(axB, E11, decode_vec(sel.σ_11); color = sel_col, markersize = 11)
    yB_top = 1.38 * max(maximum(c_tot), 55.0)
    legB_x0 = E0 >= 75.0 ? 42.0 : 78.0
    legB_x1 = E0 >= 75.0 ? 96.0 : 140.0
    draw_legend_pill!(
        axB, legB_x0, legB_x1, 0.58 * yB_top, 0.96 * yB_top,
        LegendEntry[
            le_line("Total Eq. (30)", sel_col; style = sel_dash ? 1 : 0, lw = 4.0),
            le_line("Composite Floor", FIG_STYLE.text; style = 2, lw = 3.4),
            le_line("Spectral Wing", FIG_STYLE.complement; lw = 3.4),
            le_line(@sprintf("Slider E₀ = %.0f", E0), FIG_STYLE.cursor; style = 1, lw = 2.4),
        ];
        ncols = 1, fontsize = 18,
    )
    xlims!(axB, 38.0, 142.0)
    ylims!(axB, 0.0, yB_top)

    rowsize!(fig.layout, 1, Fixed(FIG_STYLE.title_h))
    rowsize!(fig.layout, 2, Fixed(FIG_STYLE.subtitle_h))
    rowsize!(fig.layout, 3, Fixed(FIG_STYLE.header_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 7a010004-7000-4000-8000-000000000001
let
    d = SEC7_DATA
    stages = (("Raw FDK", d.raw), ("Proj. HYPR", d.proj), ("+ Classic ACNR", d.acnr), ("Proposed Chain", d.prop))
    rows = String[]
    for (nm, f) in stages
        ret = 100.0 * f.sigma_perp_mg / d.raw.sigma_perp_mg
        push!(rows, @sprintf("| **%s** | %.1f HU | %.2f mg/mL | %.0f%% | %+.2f | %.1f%% |", nm, f.sigma_M_hu, f.sigma_perp_mg, ret, f.rho, f.rms_pct))
    end
    Markdown.parse(
        """
        ### Fitted Eq. (30) Noise Parameters Across All Four Chain Stages

        | Chain Stage | Composite Noise ``\\sigma_M`` (at ``E^\\star``) | Complement Noise ``\\sigma_\\perp`` | Retained ``\\sigma_\\perp`` (% of Raw) | Correlation ``\\rho`` | Eq. (30) Log-Fit RMS |
        |---|---:|---:|---:|---:|---:|
        """ * join(rows, "\n"),
    )
end

# ╔═╡ 7a010005-7000-4000-8000-000000000001
md"""
### Step-by-Step Guide to Figure 7 (Reading Eq. 30 Visually)

1. **Panel A: Three Numbers Explain Every VMI Noise Curve.**
   Every smooth **Eq. (30)** curve passes directly through all 11 measured solid-water noise dots (`40–140 keV`, RMS misfit `≤ 0.1%`). That same 3-parameter law holds on real clinical scans from all three vendor systems!

2. **Panel B: Dissecting the Curve Into Floor vs. Wing.**
   Switch the **Inspect Chain Stage** dropdown from `Raw FDK` → `Proj. HYPR` → `+ Classic ACNR` → `Proposed Chain` and watch two things happen simultaneously:
   - The dotted black **Composite Floor** (``\mathcal{A}(E)\sigma_M``) stays rock-steady (`25.7 HU` at `E*`) across every image-domain stage.
   - The solid rose **Spectral Wing** (``|\mathcal{B}(E)|\sigma_\perp``) starts towering above `200 HU` at `40 keV` in `Raw FDK` and collapses completely beneath the composite floor in `Proposed Chain`! Notice how the tiny remaining cross-term ``\rho > 0`` also explains why the green total curve sits slightly below the dotted floor above `80 keV` (where ``\mathcal{B}(E) < 0``).

3. **Fitted Parameter Table Above (Exact Stage-by-Stage Numbers):**
   Read down the table: **Composite noise ``\sigma_M``** stays locked at **`25.7 HU`** across `Proj. HYPR`, `+ Classic ACNR`, and `Proposed Chain` (zero blurring of ``M``!), while **Complement noise ``\sigma_\perp``** drops step by step (`100%` → `61%` → `42%` → **`8%`**, a **`92%`** reduction!).
"""

# ╔═╡ 7a010006-7000-4000-8000-000000000001
md"""
!!! tip "Section 7 Checkpoint: What Eq. (30) Proves"
    - **Universal two-image noise law (Eq. 30):** Every VMI noise curve across energy is governed by just three numbers: ``(\sigma_M, \sigma_\perp, \rho)``.
    - **Why our chain flattens VMI noise without softening conventional CT:** Every image-domain stage preserves ``\sigma_M`` at `25.7 HU` while cutting ``\sigma_\perp`` by **`92%`** (`3.54 → 0.27 mg/mL`), pushing low-energy VMIs down onto the composite floor.
    - **Why vendor noise curves differ on physical scans:** Different clinical systems simply retain different fractions of complement noise ``\sigma_\perp``, not different underlying physics!
    - **Where we go next (Section 8):** Verify our step-by-step chain against one single production call to `BS.vmi_pipeline`, and put it to the ultimate anatomical stress test on the **XCAT adult male coronary artery and calcified plaque**!
"""

# ╔═╡ 10000008-0000-4000-8000-000000000001
md"""
# 8. End-to-End Chain Verification and XCAT Coronary Zoom

Two final reality checks using the exact untouched production chain (`BS.vmi_pipeline(; denoiser = HYPR_CHAIN, use_acnr = true, ...)`):
1. **Gammex 472 Verification (Figure 8A):** Confirms our step-by-step chain matches the production pipeline to **`0.000 HU`** across `40–140 keV`.
2. **XCAT Adult Male Heart & LAD Coronary Zoom (Figure 8B):** Tests the exact same chain on `0.39 mm` arterial-phase coronary anatomy (`15.5 mg/mL` iodinated LAD lumen + calcified plaque), where odd/even risk automatically selects a tighter **`W = 21 px`** window!
"""

# ╔═╡ 8a010002-8000-4000-8000-000000000001
md"""
**Choose Verification VMI Energy E₀ (keV):** $(@bind sec8_energy Select([40, 50, 70, 100, 140], default = 50))
"""

# ╔═╡ 8a010003-8000-4000-8000-000000000001
let
    d = SEC8_DATA
    E0 = Int(sec8_energy)
    gs = E0 == 40 ? d.gammex.e40 : E0 == 50 ? d.gammex.e50 : E0 == 70 ? d.gammex.e70 : E0 == 100 ? d.gammex.e100 : d.gammex.e140
    drop_g = 100.0 * (1.0 - gs.σ_prop / max(gs.σ_raw, 1.0e-9))

    fig = Figure(size = (1460, 580), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, @sprintf("A. Raw FDK (%d keV)", E0), @sprintf("Body σ = %.1f HU", gs.σ_raw))
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    heatmap!(axA, decode_mat12(gs.raw); colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 1, 2, @sprintf("B. Proposed (%d keV)", E0), @sprintf("σ = %.1f HU (-%.0f%%)", gs.σ_prop, max(drop_g, 0.0)))
    axB = Axis(fig[4, 2]; aspect = DataAspect())
    hidedecorations!(axB)
    heatmap!(axB, decode_mat12(gs.prop); colormap = :grays, colorrange = (-150.0, 350.0))

    add_panel_header!(fig, 1, 3, @sprintf("C. Noise-Free (%d keV)", E0), @sprintf("Pipeline Match: %.3f HU", d.max_pipe_diff))
    axC = Axis(fig[4, 3]; aspect = DataAspect())
    hidedecorations!(axC)
    heatmap!(axC, decode_mat12(gs.ref); colormap = :grays, colorrange = (-150.0, 350.0))

    rowsize!(fig.layout, 1, Fixed(FIG_STYLE.title_h))
    rowsize!(fig.layout, 2, Fixed(FIG_STYLE.subtitle_h))
    rowsize!(fig.layout, 3, Fixed(FIG_STYLE.header_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, 26)
    fig
end

# ╔═╡ 36bad9f4-999c-531f-ad62-87fbaee9e101
md"""
### Step-by-Step Guide to Figure 8A (End-to-End Gammex Verification)

Compare **Raw FDK (Panel A)**, **One-Call Proposed Chain (Panel B)**, and the **Noise-Free Reference (Panel C)** straight across one row on the exact same `-150` to `350 HU` window:
- At **`50 keV`** (or down at **`40 keV`**), Panel B suppresses the heavy low-energy noise cleanly while keeping every circular rod edge sharp and matching Panel C's CT numbers.
- Notice Panel C's subtitle: our manual step-by-step chain from Sections 4–6 matches one single production call to `BS.vmi_pipeline(; denoiser = HYPR_CHAIN, use_acnr = true, ...)` to `< 0.05 HU` across every energy (see the full energy table below Figure 8B)!
"""

# ╔═╡ 8a010004-8000-4000-8000-000000000001
let
    d = SEC8_DATA
    E0 = Int(sec8_energy)
    cs = E0 == 40 ? d.cardiac.e40 : E0 == 50 ? d.cardiac.e50 : E0 == 70 ? d.cardiac.e70 : E0 == 100 ? d.cardiac.e100 : d.cardiac.e140
    drop_c = 100.0 * (1.0 - cs.σ_heart_prop / max(cs.σ_heart_raw, 1.0e-9))

    c_lo = E0 == 40 ? -300.0 : E0 == 50 ? -220.0 : -160.0
    c_hi = E0 == 40 ? 1200.0 : E0 == 50 ? 900.0 : E0 == 70 ? 600.0 : 450.0

    fig = Figure(size = (1460, 1240), fontsize = FIG_STYLE.base_fs, figure_padding = FIG_STYLE.figure_padding)

    add_panel_header!(fig, 1, 1, @sprintf("A. Full XCAT Heart: %d keV", E0), @sprintf("White Box = 60 mm LAD Zoom | Auto W = %d px", d.cardiac_window))
    axA = Axis(fig[4, 1]; aspect = DataAspect())
    hidedecorations!(axA)
    heatmap!(axA, decode_mat12(cs.full_prop); colormap = :grays, colorrange = (c_lo, c_hi))
    lines!(axA, [d.bx0, d.bx1, d.bx1, d.bx0, d.bx0], [d.by0, d.by0, d.by1, d.by1, d.by0]; color = "#000000", linewidth = 6.0)
    lines!(axA, [d.bx0, d.bx1, d.bx1, d.bx0, d.bx0], [d.by0, d.by0, d.by1, d.by1, d.by0]; color = "#ffffff", linewidth = 3.2)

    add_panel_header!(fig, 1, 2, @sprintf("B. Coronary Zoom: Raw FDK (%d keV)", E0), @sprintf("Heart Noise σ = %.1f HU | Lumen = %.0f%%", cs.σ_heart_raw, cs.rec_raw))
    axB = Axis(fig[4, 2]; aspect = DataAspect())
    hidedecorations!(axB)
    heatmap!(axB, decode_mat12(cs.zoom_raw); colormap = :grays, colorrange = (c_lo, c_hi))

    add_panel_header!(fig, 6, 1, @sprintf("C. Coronary Zoom: Proposed (%d keV)", E0), @sprintf("Heart σ = %.1f HU (-%.0f%%) | Lumen = %.0f%%", cs.σ_heart_prop, max(drop_c, 0.0), cs.rec_prop))
    axC = Axis(fig[9, 1]; aspect = DataAspect())
    hidedecorations!(axC)
    heatmap!(axC, decode_mat12(cs.zoom_prop); colormap = :grays, colorrange = (c_lo, c_hi))

    add_panel_header!(fig, 6, 2, @sprintf("D. Coronary Zoom: Noise-Free (%d keV)", E0), "Target Anatomy (Iodinated Lumen + Calcified Plaque)")
    axD = Axis(fig[9, 2]; aspect = DataAspect())
    hidedecorations!(axD)
    heatmap!(axD, decode_mat12(cs.zoom_ref); colormap = :grays, colorrange = (c_lo, c_hi))

    for r in (1, 6)
        rowsize!(fig.layout, r, Fixed(FIG_STYLE.title_h))
        rowsize!(fig.layout, r + 1, Fixed(FIG_STYLE.subtitle_h))
        rowsize!(fig.layout, r + 2, Fixed(FIG_STYLE.header_gap))
    end
    rowsize!(fig.layout, 5, Fixed(FIG_STYLE.panel_row_gap))
    rowgap!(fig.layout, FIG_STYLE.row_gap)
    colgap!(fig.layout, FIG_STYLE.col_gap)
    fig
end

# ╔═╡ 8a010005-8000-4000-8000-000000000001
let
    d = SEC8_DATA
    items = (
        (40, d.gammex.e40, d.cardiac.e40),
        (50, d.gammex.e50, d.cardiac.e50),
        (70, d.gammex.e70, d.cardiac.e70),
        (100, d.gammex.e100, d.cardiac.e100),
        (140, d.gammex.e140, d.cardiac.e140),
    )
    g_rows = String[]
    c_rows = String[]
    for (E, gs, cs) in items
        dg = 100.0 * (1.0 - gs.σ_prop / max(gs.σ_raw, 1.0e-9))
        dc = 100.0 * (1.0 - cs.σ_heart_prop / max(cs.σ_heart_raw, 1.0e-9))
        push!(g_rows, @sprintf("| **%d keV** | %.1f HU | %.1f HU (-%.0f%%) | %+.1f HU | %.3f HU |", E, gs.σ_raw, gs.σ_prop, max(dg, 0.0), gs.bias_prop, gs.max_diff))
        push!(c_rows, @sprintf("| **%d keV** | %.1f HU | %.1f HU (-%.0f%%) | %.0f%% | %+.1f HU |", E, cs.σ_heart_raw, cs.σ_heart_prop, max(dc, 0.0), cs.rec_prop, cs.calc_err_prop))
    end
    Markdown.parse(
        """
        ### Quantitative End-to-End Summary (NAEOTOM Alpha, Matched Clinical Dose)

        **Gammex 472 Verification** *(Auto Window `W = $(d.gammex_window) px`, Wall Time `$(round(d.gammex_elapsed_s, digits = 1)) s`)*

        | VMI Energy | Raw FDK Noise | Proposed Chain Noise | Proposed Bias vs. Ref | Step-by-Step vs. Pipeline |
        |---|---:|---:|---:|---:|
        """ * join(g_rows, "\n") * """

        **XCAT Adult Male Heart & LAD Coronary Verification** *(Auto Window `W = $(d.cardiac_window) px`, Wall Time `$(round(d.cardiac_elapsed_s, digits = 1)) s`)*

        | VMI Energy | Raw FDK Heart σ | Proposed Heart σ | Coronary Lumen Recovery (vs. Ref) | Calcified Plaque Error (vs. Ref) |
        |---|---:|---:|---:|---:|
        """ * join(c_rows, "\n"),
    )
end

# ╔═╡ ff21055e-68ec-574b-a8cc-ac35e7f440be
md"""
### Step-by-Step Guide to Figure 8B (Reading the XCAT Coronary Stress Test)

1. **Panel A: Full `200 mm` XCAT Heart Slice (Orientation First).**
   Shows the entire reconstructed cardiac field of view (heart chambers, myocardium, aorta, surrounding lungs, sternum, and spine) using our **Proposed Chain**. The crisp white square marks the exact `60 × 60 mm` region around the **bifurcating iodinated LAD coronary artery and calcified plaque** zoomed in Panels B–D. Blind odd/even half-view risk automatically selected a tighter **`W = 21 px`** window for this fine cardiac anatomy (vs. `31 px` on Gammex 472) with zero manual retuning!
2. **Panel B vs. Panel C (Native `0.39 mm` Coronary Zoom: Raw FDK vs. Proposed Chain):**
   At **`50 keV`** (or **`40 keV`**), myocardial noise drops by **`51–59%`** while the narrow bifurcating iodinated coronary artery and dense white calcified plaque stay razor-sharp (`98–99%` coronary lumen contrast recovery!).
3. **Panel D (Noise-Free Reference):**
   Comparing Panel C directly against Panel D confirms the proposed chain recovers the true arterial-phase coronary lumen and calcified plaque anatomy without blurring vessel borders or inventing artifacts.
"""

# ╔═╡ 8a010006-8000-4000-8000-000000000001
md"""
!!! tip "Walkthrough Complete: All 30 Equations Live in Browser WebAssembly"
    - **Equations 1–5 (Section 2):** Exact forward physics and air-ray dispersion ``D_k`` unify photon-counting and energy-integrating CT in the positive count domain.
    - **Equations 6–11 (Section 3):** Classical ratio HYPR-LR blurs edges in wide uniform boxes and blows up near zero in air/lung.
    - **Equations 12–18 (Section 4):** Local-linear `3 × 3` same-parity projection HYPR-LR denoises energy shares before decomposition while preserving exact total photons ``T_i`` and independent odd/even halves.
    - **Equations 19–23 (Section 5):** Rotating into the uncorrelated pair ``(M, I_\perp)`` enables scanner-matched `PairFilter` FDK windows and classic Kalender (1988) ACNR on ``I_\perp`` alone.
    - **Equations 24–29 (Section 6):** Additive composite-guided image HYPR-LR uses ``M``'s local odd/even noise ``v_i`` (zero shape rules, zero tunable thresholds) and blind risk-selected width ``W`` to remove the remaining spectral noise in ``I_\perp``.
    - **Equation 30 & End-to-End Verification (Sections 7–8):** Three covariance parameters ``(\sigma_M, \sigma_\perp, \rho)`` govern every VMI noise curve; the complete chain matches `BS.vmi_pipeline` to `0.000 HU` and cuts low-energy cardiac noise in half while preserving `98–99%` coronary lumen contrast!
"""

# ╔═╡ Cell order:
# ╟─00000001-0000-4000-8000-000000000007
# ╟─00000001-0000-4000-8000-000000000008
# ╟─00000001-0000-4000-8000-000000000001
# ╟─00000001-0000-4000-8000-000000000002
# ╟─00000001-0000-4000-8000-000000000003
# ╟─00000001-0000-4000-8000-000000000004
# ╟─00000001-0000-4000-8000-000000000005
# ╟─00000001-0000-4000-8000-000000000006
# ╟─00000001-0000-4000-8000-000000000009
# ╟─00000001-0000-4000-8000-000000000010
# ╟─10000001-0000-4000-8000-000000000001
# ╟─1a010001-1000-4000-8000-000000000001
# ╟─1a010002-1000-4000-8000-000000000001
# ╟─1a010003-1000-4000-8000-000000000001
# ╟─1b010001-1000-4000-8000-000000000001
# ╟─10000002-0000-4000-8000-000000000001
# ╟─2a010001-2000-4000-8000-000000000001
# ╟─2a010002-2000-4000-8000-000000000001
# ╟─2a010003-2000-4000-8000-000000000001
# ╟─2a010004-2000-4000-8000-000000000001
# ╟─2a010005-2000-4000-8000-000000000001
# ╟─2b010001-2000-4000-8000-000000000001
# ╟─2b010002-2000-4000-8000-000000000001
# ╟─2b010003-2000-4000-8000-000000000001
# ╟─2b010004-2000-4000-8000-000000000001
# ╟─2b010005-2000-4000-8000-000000000001
# ╟─2b010006-2000-4000-8000-000000000001
# ╟─10000003-0000-4000-8000-000000000001
# ╟─3a010001-3000-4000-8000-000000000001
# ╟─3a010002-3000-4000-8000-000000000001
# ╟─3a010003-3000-4000-8000-000000000001
# ╟─3a010004-3000-4000-8000-000000000001
# ╟─3a010005-3000-4000-8000-000000000001
# ╟─10000004-0000-4000-8000-000000000001
# ╟─4a010001-4000-4000-8000-000000000001
# ╟─60cd54b3-3834-5051-b4ff-7b088c564cd6
# ╟─4a010002-4000-4000-8000-000000000001
# ╟─4a010003-4000-4000-8000-000000000001
# ╟─8972da8c-e444-5d1a-808e-b7b217d60e58
# ╟─4a010004-4000-4000-8000-000000000001
# ╟─4a010005-4000-4000-8000-000000000001
# ╟─4a010006-4000-4000-8000-000000000001
# ╟─10000005-0000-4000-8000-000000000001
# ╟─5a010001-5000-4000-8000-000000000001
# ╟─5a010002-5000-4000-8000-000000000001
# ╟─5a010003-5000-4000-8000-000000000001
# ╟─0c962011-eb64-531c-8149-85b2f46e6873
# ╟─5a010004-5000-4000-8000-000000000001
# ╟─5a010005-5000-4000-8000-000000000001
# ╟─5a010006-5000-4000-8000-000000000001
# ╟─10000006-0000-4000-8000-000000000001
# ╟─6a010001-6000-4000-8000-000000000001
# ╟─6a010002-6000-4000-8000-000000000001
# ╟─6a010003-6000-4000-8000-000000000001
# ╟─6a010004-6000-4000-8000-000000000001
# ╟─6b010001-6000-4000-8000-000000000001
# ╟─6b010002-6000-4000-8000-000000000001
# ╟─6b010003-6000-4000-8000-000000000001
# ╟─6b010004-6000-4000-8000-000000000001
# ╟─6b010005-6000-4000-8000-000000000001
# ╟─6b010006-6000-4000-8000-000000000001
# ╟─10000007-0000-4000-8000-000000000001
# ╟─7a010001-7000-4000-8000-000000000001
# ╟─7a010002-7000-4000-8000-000000000001
# ╟─7a010003-7000-4000-8000-000000000001
# ╟─7a010004-7000-4000-8000-000000000001
# ╟─7a010005-7000-4000-8000-000000000001
# ╟─7a010006-7000-4000-8000-000000000001
# ╟─10000008-0000-4000-8000-000000000001
# ╟─8a010001-8000-4000-8000-000000000001
# ╟─8a010002-8000-4000-8000-000000000001
# ╟─8a010003-8000-4000-8000-000000000001
# ╟─36bad9f4-999c-531f-ad62-87fbaee9e101
# ╟─8a010004-8000-4000-8000-000000000001
# ╟─8a010005-8000-4000-8000-000000000001
# ╟─ff21055e-68ec-574b-a8cc-ac35e7f440be
# ╟─8a010006-8000-4000-8000-000000000001
