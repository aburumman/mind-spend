#!/usr/bin/env python3
"""
Furlo 60-Second Full HD (1920x1080 @ 30fps) Motion Graphics Explainer Renderer.
Uses PyCairo for sub-pixel anti-aliased vector graphics, NumPy for lush minimalist
ambient fintech soundtrack + UI SFX synthesis, and FFmpeg for H.264/AAC MP4 output.

Usage:
    python3 docs/marketing/scripts/render_explainer_60s.py
Output:
    docs/marketing/media/furlo_explainer_60s.mp4
"""

import math
import os
import subprocess
import tempfile
import wave
from pathlib import Path

import cairo
import numpy as np

W, H = 1920, 1080
FPS = 30
DURATION = 60.0
TOTAL_FRAMES = int(FPS * DURATION)
SAMPLE_RATE = 44100

ROOT = Path(__file__).resolve().parents[3]
OUT_MP4 = ROOT / "docs" / "marketing" / "media" / "furlo_explainer_60s.mp4"
FONT_SANS = "Liberation Sans"
FONT_MONO = "Liberation Mono"

# Brand palette (normalized RGB 0..1)
C_BG = (0.043, 0.067, 0.125)        # #0B1120 Deep Midnight Slate
C_BG_DARK = (0.027, 0.047, 0.098)   # #070C19
C_SURFACE = (0.086, 0.122, 0.204)   # #161F34
C_SURFACE_HI = (0.125, 0.173, 0.278)# #202C47
C_TEXT = (0.973, 0.980, 0.988)      # #F8FAFC
C_MUTED = (0.580, 0.639, 0.722)     # #94A3B8
C_EMERALD = (0.063, 0.725, 0.506)   # #10B981
C_MINT = (0.431, 0.906, 0.718)      # #6EE7B7
C_VIOLET = (0.545, 0.361, 0.965)    # #8B5CF6
C_LAVENDER = (0.769, 0.710, 0.992)  # #C4B5FD
C_CORAL = (0.957, 0.247, 0.369)     # #F43F5E
C_GOLD = (0.961, 0.620, 0.043)      # #F59E0B
C_CREAM = (0.973, 0.961, 0.941)     # #F8F5F0
C_FROST = (0.910, 0.949, 0.988)     # #E8F2FC


# --- Easing Utilities ---

def clamp01(x: float) -> float:
    return 0.0 if x < 0.0 else (1.0 if x > 1.0 else x)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def ease_out_cubic(t: float) -> float:
    t = clamp01(t)
    return 1.0 - (1.0 - t) ** 3


def ease_in_out_cubic(t: float) -> float:
    t = clamp01(t)
    return 4 * t * t * t if t < 0.5 else 1 - ((-2 * t + 2) ** 3) / 2


def ease_out_back(t: float, s: float = 1.5) -> float:
    t = clamp01(t)
    t -= 1.0
    return 1.0 + (s + 1.0) * (t ** 3) + s * (t ** 2)


def seg(t: float, start: float, dur: float) -> float:
    return clamp01((t - start) / max(dur, 1e-6))


# --- Vector Drawing Primitives ---

def rounded_rect(ctx: cairo.Context, x: float, y: float, w: float, h: float, r: float):
    r = min(r, w / 2.0, h / 2.0)
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    ctx.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    ctx.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    ctx.close_path()


def draw_glow_orb(ctx: cairo.Context, cx: float, cy: float, radius: float, color, alpha: float):
    if alpha <= 0.001:
        return
    pat = cairo.RadialGradient(cx, cy, 0, cx, cy, radius)
    pat.add_color_stop_rgba(0.0, color[0], color[1], color[2], alpha)
    pat.add_color_stop_rgba(0.45, color[0], color[1], color[2], alpha * 0.35)
    pat.add_color_stop_rgba(1.0, color[0], color[1], color[2], 0.0)
    ctx.set_source(pat)
    ctx.rectangle(cx - radius, cy - radius, radius * 2, radius * 2)
    ctx.fill()


def draw_text(
    ctx: cairo.Context,
    text: str,
    x: float,
    y: float,
    size: float,
    color=C_TEXT,
    alpha: float = 1.0,
    bold: bool = True,
    align: str = "left",
    family: str = FONT_SANS,
):
    if alpha <= 0.005:
        return
    ctx.select_font_face(
        family,
        cairo.FONT_SLANT_NORMAL,
        cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL,
    )
    ctx.set_font_size(size)
    ext = ctx.text_extents(text)
    dx = x
    if align == "center":
        dx = x - (ext.width / 2.0 + ext.x_bearing)
    elif align == "right":
        dx = x - (ext.width + ext.x_bearing)
    ctx.set_source_rgba(color[0], color[1], color[2], alpha)
    ctx.move_to(dx, y)
    ctx.show_text(text)


def draw_pill(
    ctx: cairo.Context,
    x: float,
    y: float,
    text: str,
    bg_color,
    border_color,
    text_color,
    size: float = 24,
    alpha: float = 1.0,
    pad_x: float = 24,
    pad_y: float = 12,
    align: str = "left",
    bold: bool = True,
):
    if alpha <= 0.005:
        return 0.0
    ctx.select_font_face(
        FONT_SANS,
        cairo.FONT_SLANT_NORMAL,
        cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL,
    )
    ctx.set_font_size(size)
    ext = ctx.text_extents(text)
    w = ext.width + pad_x * 2
    h = size + pad_y * 2
    px = x if align == "left" else (x - w / 2.0 if align == "center" else x - w)
    py = y
    rounded_rect(ctx, px, py, w, h, h / 2.0)
    ctx.set_source_rgba(bg_color[0], bg_color[1], bg_color[2], alpha)
    ctx.fill_preserve()
    ctx.set_source_rgba(border_color[0], border_color[1], border_color[2], alpha)
    ctx.set_line_width(2.0)
    ctx.stroke()
    draw_text(
        ctx,
        text,
        px + w / 2.0,
        py + h / 2.0 + size * 0.34,
        size,
        color=text_color,
        alpha=alpha,
        bold=bold,
        align="center",
    )
    return w


def draw_brand_mark(ctx: cairo.Context, cx: float, cy: float, size: float, alpha: float = 1.0):
    if alpha <= 0.005:
        return
    half = size / 2.0
    rounded_rect(ctx, cx - half, cy - half, size, size, size * 0.24)
    pat = cairo.LinearGradient(cx - half, cy - half, cx + half, cy + half)
    pat.add_color_stop_rgba(0.0, C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], alpha)
    pat.add_color_stop_rgba(1.0, C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], alpha)
    ctx.set_source(pat)
    ctx.fill()

    # Stylized geometric "F" inside emblem
    ctx.new_path()
    ctx.set_source_rgba(0.03, 0.08, 0.08, alpha)
    ctx.set_line_width(size * 0.14)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    f_w = size * 0.36
    f_h = size * 0.44
    ctx.move_to(cx - f_w / 2, cy + f_h / 2)
    ctx.line_to(cx - f_w / 2, cy - f_h / 2)
    ctx.line_to(cx + f_w / 2, cy - f_h / 2)
    ctx.move_to(cx - f_w / 2, cy - f_h * 0.02)
    ctx.line_to(cx + f_w * 0.28, cy - f_h * 0.02)
    ctx.stroke()


def draw_checkmark_circle(ctx: cairo.Context, cx: float, cy: float, r: float, color, alpha: float):
    ctx.new_path()
    ctx.arc(cx, cy, r, 0, math.tau)
    ctx.set_source_rgba(color[0], color[1], color[2], 0.18 * alpha)
    ctx.fill_preserve()
    ctx.set_source_rgba(color[0], color[1], color[2], alpha)
    ctx.set_line_width(2.5)
    ctx.stroke()
    ctx.new_path()
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.move_to(cx - r * 0.40, cy + r * 0.02)
    ctx.line_to(cx - r * 0.10, cy + r * 0.34)
    ctx.line_to(cx + r * 0.44, cy - r * 0.30)
    ctx.set_line_width(3.2)
    ctx.stroke()


def draw_hourglass(ctx: cairo.Context, cx: float, cy: float, r: float, color, alpha: float):
    ctx.save()
    ctx.set_source_rgba(color[0], color[1], color[2], alpha)
    ctx.set_line_width(3.2)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.move_to(cx - r * 0.7, cy - r)
    ctx.line_to(cx + r * 0.7, cy - r)
    ctx.move_to(cx - r * 0.7, cy + r)
    ctx.line_to(cx + r * 0.7, cy + r)
    ctx.move_to(cx - r * 0.55, cy - r)
    ctx.line_to(cx + r * 0.55, cy + r)
    ctx.move_to(cx + r * 0.55, cy - r)
    ctx.line_to(cx - r * 0.55, cy + r)
    ctx.stroke()
    ctx.restore()


def draw_phone_shell(ctx: cairo.Context, x: float, y: float, w: float, h: float, alpha: float = 1.0):
    # Outer soft shadow
    rounded_rect(ctx, x - 8, y + 14, w + 16, h + 12, 56)
    ctx.set_source_rgba(0, 0, 0, 0.45 * alpha)
    ctx.fill()

    # Titanium metallic bezel
    rounded_rect(ctx, x, y, w, h, 50)
    pat = cairo.LinearGradient(x, y, x + w, y + h)
    pat.add_color_stop_rgba(0.0, 0.26, 0.32, 0.42, alpha)
    pat.add_color_stop_rgba(0.5, 0.12, 0.16, 0.24, alpha)
    pat.add_color_stop_rgba(1.0, 0.22, 0.28, 0.38, alpha)
    ctx.set_source(pat)
    ctx.fill()

    # Inner screen canvas
    pad = 12
    rounded_rect(ctx, x + pad, y + pad, w - pad * 2, h - pad * 2, 40)
    ctx.set_source_rgba(0.055, 0.082, 0.145, alpha)
    ctx.fill()

    # Dynamic Island
    di_w, di_h = 114, 28
    rounded_rect(ctx, x + w / 2 - di_w / 2, y + pad + 14, di_w, di_h, 14)
    ctx.set_source_rgba(0.015, 0.02, 0.04, alpha)
    ctx.fill()


def draw_subtle_grid(ctx: cairo.Context, alpha: float = 0.045):
    ctx.set_source_rgba(0.58, 0.64, 0.72, alpha)
    ctx.set_line_width(1.0)
    step = 80
    for gx in range(0, W + 1, step):
        ctx.move_to(gx, 0)
        ctx.line_to(gx, H)
    for gy in range(0, H + 1, step):
        ctx.move_to(0, gy)
        ctx.line_to(W, gy)
    ctx.stroke()


def draw_progress_bar_footer(ctx: cairo.Context, t: float):
    # Subtle brand watermark top-left + smooth 60s bottom timeline bar
    if t > 5.5 and t < 53.0:
        a = min(seg(t, 5.5, 0.8), 1.0 - seg(t, 52.2, 0.8))
        draw_brand_mark(ctx, 76, 62, 38, alpha=0.9 * a)
        draw_text(ctx, "Furlo", 108, 72, 26, color=C_TEXT, alpha=0.88 * a, bold=True)

    # Bottom hairline progress indicator
    bar_h = 5
    ctx.set_source_rgba(1, 1, 1, 0.08)
    ctx.rectangle(0, H - bar_h, W, bar_h)
    ctx.fill()
    pat = cairo.LinearGradient(0, 0, W, 0)
    pat.add_color_stop_rgba(0.0, C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.95)
    pat.add_color_stop_rgba(0.6, C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], 0.95)
    pat.add_color_stop_rgba(1.0, C_GOLD[0], C_GOLD[1], C_GOLD[2], 0.95)
    ctx.set_source(pat)
    ctx.rectangle(0, H - bar_h, W * clamp01(t / DURATION), bar_h)
    ctx.fill()


# --- Scenes (8 High-Converting Beats = 60.0s) ---

def render_scene_1(ctx: cairo.Context, lt: float):
    """0:00 - 0:06 | The 11:14 PM Hook"""
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 5.3, 0.7))
    draw_glow_orb(ctx, W * 0.5, H * 0.38, 640, C_CORAL, 0.19 * fade_out)
    draw_glow_orb(ctx, W * 0.25, H * 0.75, 480, C_VIOLET, 0.11 * fade_out)

    # Kinetic Clock "11:14 PM"
    p_clk = ease_out_cubic(seg(lt, 0.15, 0.75))
    y_clk = lerp(290, 235, p_clk)
    draw_pill(
        ctx, W / 2, y_clk - 98, "LATE-NIGHT SCROLLING TRAP",
        (0.957, 0.247, 0.369), (0.957, 0.247, 0.369), (1, 0.85, 0.88),
        size=20, alpha=0.22 * p_clk * fade_out, align="center",
    )
    draw_text(ctx, "LATE-NIGHT SCROLLING TRAP", W / 2, y_clk - 68, 20, color=(1.0, 0.62, 0.68), alpha=p_clk * fade_out, align="center")
    draw_text(ctx, "11:14 PM", W / 2, y_clk + 58, 128, color=C_TEXT, alpha=p_clk * fade_out, align="center", family=FONT_MONO)

    # Temptation Checkout Card sliding up with pulse
    p_card = ease_out_back(seg(lt, 1.05, 0.8), s=1.2)
    card_w, card_h = 840, 210
    cx = (W - card_w) / 2
    cy = lerp(520, 390, p_card)
    a_card = seg(lt, 1.05, 0.45) * fade_out

    rounded_rect(ctx, cx, cy, card_w, card_h, 28)
    ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.96 * a_card)
    ctx.fill_preserve()
    pulse = 0.55 + 0.35 * math.sin(lt * 5.2)
    ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], pulse * a_card)
    ctx.set_line_width(2.6)
    ctx.stroke()

    # Shoe / Cart Tag Badge
    rounded_rect(ctx, cx + 32, cy + 36, 136, 136, 24)
    ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], 0.16 * a_card)
    ctx.fill()
    draw_text(ctx, "$120", cx + 100, cy + 120, 44, color=(1.0, 0.68, 0.73), alpha=a_card, align="center")

    draw_text(ctx, "FLASH SALE • ENDS IN 08:12", cx + 196, cy + 72, 20, color=(1.0, 0.55, 0.62), alpha=a_card)
    draw_text(ctx, "Limited Drop Sneakers", cx + 196, cy + 118, 38, color=C_TEXT, alpha=a_card)
    draw_text(ctx, "1-Tap Checkout • Free Express Shipping", cx + 196, cy + 158, 24, color=C_MUTED, alpha=a_card, bold=False)

    # Buy Now Button pulsing
    btn_w, btn_h = 188, 62
    bx = cx + card_w - btn_w - 32
    by = cy + card_h / 2 - btn_h / 2
    rounded_rect(ctx, bx, by, btn_w, btn_h, 16)
    ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], a_card)
    ctx.fill()
    draw_text(ctx, "Buy Now", bx + btn_w / 2, by + 40, 26, color=C_TEXT, alpha=a_card, align="center")

    # Punchy Hook Headline
    p_h = ease_out_cubic(seg(lt, 2.25, 0.8))
    draw_text(
        ctx,
        "Another impulse buy you'll forget by Friday?",
        W / 2,
        lerp(760, 710, p_h),
        58,
        color=C_TEXT,
        alpha=p_h * fade_out,
        align="center",
    )
    p_sub = ease_out_cubic(seg(lt, 3.2, 0.7))
    draw_text(
        ctx,
        "Most people lose $2,400+ every year to 10-second checkout urges.",
        W / 2,
        782,
        32,
        color=C_MUTED,
        alpha=p_sub * fade_out,
        bold=False,
        align="center",
    )


def render_scene_2(ctx: cairo.Context, lt: float):
    """0:06 - 0:12 | Why Budget Apps Fail -> Shift to Calm Clarity"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.5))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 5.3, 0.7))
    shift = ease_in_out_cubic(seg(lt, 3.0, 1.0))

    draw_glow_orb(ctx, W * 0.25, H * 0.45, 560, C_CORAL, 0.16 * (1.0 - shift) * fade_in * fade_out)
    draw_glow_orb(ctx, W * 0.5, H * 0.5, 760, C_EMERALD, 0.22 * shift * fade_out)

    # First half: 3 broken budget app pain pills get struck through
    a_old = fade_in * (1.0 - ease_in_out_cubic(seg(lt, 2.8, 0.7)))
    if a_old > 0.01:
        draw_text(
            ctx,
            "Why 90% of people quit normal budget apps:",
            W / 2, 220, 48, color=C_TEXT, alpha=a_old, align="center",
        )
        pains = [
            ("01", "Demands your bank passwords on Screen 1"),
            ("02", "40 messy spreadsheet categories every week"),
            ("03", "Angry red deficits that shame you into quitting"),
        ]
        for idx, (num, label) in enumerate(pains):
            p_item = ease_out_cubic(seg(lt, 0.25 + idx * 0.32, 0.55))
            pw, ph = 980, 108
            px = (W - pw) / 2 + lerp(-80, 0, p_item)
            py = 290 + idx * 140
            rounded_rect(ctx, px, py, pw, ph, 22)
            ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.94 * p_item * a_old)
            ctx.fill_preserve()
            ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], 0.45 * p_item * a_old)
            ctx.set_line_width(2.0)
            ctx.stroke()

            # Red X circle
            cx, cy = px + 60, py + ph / 2
            ctx.new_path()
            ctx.arc(cx, cy, 24, 0, math.tau)
            ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], 0.22 * p_item * a_old)
            ctx.fill()
            ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], p_item * a_old)
            ctx.set_line_width(3.5)
            ctx.move_to(cx - 10, cy - 10)
            ctx.line_to(cx + 10, cy + 10)
            ctx.move_to(cx + 10, cy - 10)
            ctx.line_to(cx - 10, cy + 10)
            ctx.stroke()

            draw_text(ctx, label, px + 112, py + 66, 34, color=C_TEXT, alpha=p_item * a_old, bold=True)

            # Animated strike-through sweep
            p_strike = ease_out_cubic(seg(lt, 1.85 + idx * 0.16, 0.42))
            if p_strike > 0.01:
                ctx.set_source_rgba(C_CORAL[0], C_CORAL[1], C_CORAL[2], 0.9 * a_old)
                ctx.set_line_width(4.5)
                ctx.move_to(px + 106, py + ph / 2)
                ctx.line_to(px + 106 + (pw - 150) * p_strike, py + ph / 2)
                ctx.stroke()

    # Second half: The Reframe
    p_new = ease_out_cubic(seg(lt, 3.25, 0.85))
    if p_new > 0.01:
        a_new = p_new * fade_out
        draw_text(
            ctx,
            "You don't need a spreadsheet.",
            W / 2, lerp(480, 445, p_new), 64, color=C_MUTED, alpha=a_new, align="center",
        )
        draw_text(
            ctx,
            "You need a 24-hour pause.",
            W / 2, lerp(590, 550, p_new), 84, color=C_MINT, alpha=a_new, align="center",
        )


def render_scene_3(ctx: cairo.Context, lt: float):
    """0:12 - 0:19 | Meet Furlo (< 90s Guest Setup & Safe-to-Spend)"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.55))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 6.3, 0.7))
    a = fade_in * fade_out

    draw_glow_orb(ctx, W * 0.72, H * 0.50, 620, C_EMERALD, 0.24 * a)
    draw_glow_orb(ctx, W * 0.25, H * 0.35, 500, C_VIOLET, 0.15 * a)

    # Left side: Brand & Trust Pillars
    p_logo = ease_out_back(seg(lt, 0.15, 0.75))
    draw_brand_mark(ctx, 180, 245, 96 * clamp01(p_logo), alpha=a)
    draw_text(ctx, "Furlo", 256, 260, 68, color=C_TEXT, alpha=a)
    draw_text(ctx, "by Enclined", 258, 294, 24, color=C_MINT, alpha=0.9 * a, bold=False)

    p_tag = ease_out_cubic(seg(lt, 0.65, 0.75))
    draw_text(ctx, "Stop impulse spending", 132, lerp(415, 385, p_tag), 62, color=C_TEXT, alpha=p_tag * fade_out)
    draw_text(ctx, "in 24 hours.", 132, lerp(490, 460, p_tag), 62, color=C_MINT, alpha=p_tag * fade_out)
    draw_text(
        ctx,
        "Set up in under 90 seconds. Keep what makes you happy.",
        132, 526, 28, color=C_MUTED, alpha=p_tag * fade_out, bold=False,
    )

    pillars = [
        ("Zero Signup Wall", "Start instantly in Guest Mode"),
        ("Zero Bank Logins", "No Plaid, no passwords, ever"),
        ("100% On-Device Privacy", "Your financial data never leaves your phone"),
    ]
    for i, (title, desc) in enumerate(pillars):
        pi = ease_out_cubic(seg(lt, 1.45 + i * 0.45, 0.6))
        py = 590 + i * 112 + lerp(36, 0, pi)
        draw_checkmark_circle(ctx, 158, py + 24, 22, C_EMERALD, pi * fade_out)
        draw_text(ctx, title, 200, py + 20, 30, color=C_TEXT, alpha=pi * fade_out)
        draw_text(ctx, desc, 200, py + 54, 22, color=C_MUTED, alpha=pi * fade_out, bold=False)

    # Right side: Sleek Floating Smartphone showing Safe-to-Spend Gauge
    p_ph = ease_out_cubic(seg(lt, 0.55, 0.9))
    pw, ph = 460, 860
    px = 1230
    py = lerp(260, 110, p_ph)
    draw_phone_shell(ctx, px, py, pw, ph, alpha=a)

    # Inside Phone: Today Safe-to-Spend UI
    sx, sw = px + 34, pw - 68
    draw_text(ctx, "TODAY • SAFE TO SPEND", px + pw / 2, py + 110, 18, color=C_MINT, alpha=a, align="center")

    # Animated Emerald Circular Gauge
    gcx, gcy, gr = px + pw / 2, py + 295, 134
    ctx.new_path()
    ctx.arc(gcx, gcy, gr, 0, math.tau)
    ctx.set_source_rgba(1, 1, 1, 0.08 * a)
    ctx.set_line_width(18)
    ctx.stroke()

    gauge_fill = ease_out_cubic(seg(lt, 1.1, 1.5)) * 0.78
    ctx.new_path()
    ctx.arc(gcx, gcy, gr, -math.pi / 2, -math.pi / 2 + math.tau * gauge_fill)
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
    ctx.set_line_width(18)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.stroke()

    val_display = lerp(0.0, 42.50, ease_out_cubic(seg(lt, 1.1, 1.5)))
    draw_text(ctx, f"${val_display:0.2f}", gcx, gcy + 14, 54, color=C_TEXT, alpha=a, align="center", family=FONT_MONO)
    draw_text(ctx, "remaining today", gcx, gcy + 52, 20, color=C_MUTED, alpha=a, bold=False, align="center")

    # Quick-Log Chips row
    draw_text(ctx, "3-SECOND QUICK LOG", sx, py + 492, 16, color=C_MUTED, alpha=a)
    chips = [("Coffee $6", 0), ("Lunch $15", 1), ("Groceries $35", 2)]
    for lbl, idx in chips:
        pc = ease_out_cubic(seg(lt, 2.2 + idx * 0.25, 0.45))
        cw = (sw - 16) / 3
        cx_chip = sx + idx * (cw + 8)
        rounded_rect(ctx, cx_chip, py + 510, cw, 56, 14)
        ctx.set_source_rgba(C_SURFACE_HI[0], C_SURFACE_HI[1], C_SURFACE_HI[2], pc * a)
        ctx.fill()
        draw_text(ctx, lbl, cx_chip + cw / 2, py + 545, 16, color=C_TEXT, alpha=pc * a, align="center")

    # Dream Goal Card inside phone
    rounded_rect(ctx, sx, py + 596, sw, 126, 22)
    ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], a)
    ctx.fill_preserve()
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.35 * a)
    ctx.set_line_width(1.8)
    ctx.stroke()
    draw_text(ctx, "DREAM GOAL • KYOTO TRIP", sx + 22, py + 634, 16, color=C_MINT, alpha=a)
    draw_text(ctx, "$720 / $1,500", sx + sw - 22, py + 634, 18, color=C_TEXT, alpha=a, align="right")
    rounded_rect(ctx, sx + 22, py + 656, sw - 44, 16, 8)
    ctx.set_source_rgba(1, 1, 1, 0.10 * a)
    ctx.fill()
    rounded_rect(ctx, sx + 22, py + 656, (sw - 44) * 0.48, 16, 8)
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
    ctx.fill()
    draw_text(ctx, "48% Funded by Rescued Impulses", sx + 22, py + 702, 16, color=C_MUTED, alpha=a, bold=False)

    # Bottom Vault CTA inside phone
    rounded_rect(ctx, sx, py + 744, sw, 68, 18)
    ctx.set_source_rgba(C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], 0.24 * a)
    ctx.fill_preserve()
    ctx.set_source_rgba(C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], 0.8 * a)
    ctx.set_line_width(2.0)
    ctx.stroke()
    draw_text(ctx, "24h Cooling-Off Vault  ->", px + pw / 2, py + 786, 22, color=C_LAVENDER, alpha=a, align="center")


def render_scene_4(ctx: cairo.Context, lt: float):
    """0:19 - 0:30 (11s) | 24h Cooling-Off Vault + Vault Buddy Vote + Skip & Save Confetti"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.5))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 10.3, 0.7))
    a = fade_in * fade_out

    celebrate = ease_out_cubic(seg(lt, 7.2, 1.2))
    draw_glow_orb(ctx, W * 0.30, H * 0.50, 620, C_VIOLET, 0.26 * (1.0 - celebrate * 0.4) * a)
    draw_glow_orb(ctx, W * 0.65, H * 0.52, 680, C_EMERALD, (0.12 + 0.25 * celebrate) * a)

    # Header
    draw_text(ctx, "THE 24-HOUR COOLING-OFF VAULT", 130, 155, 22, color=C_LAVENDER, alpha=a)
    draw_text(ctx, "Pause the urge. Fund your dream.", 130, 222, 56, color=C_TEXT, alpha=a)

    # Left: Phone showing Live 24h Countdown -> Skip & Save
    pw, ph = 480, 740
    px, py = 140, 275
    draw_phone_shell(ctx, px, py, pw, ph, alpha=a)
    sx, sw = px + 34, pw - 68

    draw_text(ctx, "PARKED IN VAULT", px + pw / 2, py + 106, 18, color=C_LAVENDER, alpha=a, align="center")
    draw_text(ctx, "Limited Drop Sneakers", px + pw / 2, py + 150, 30, color=C_TEXT, alpha=a, align="center")
    draw_text(ctx, "$120.00 • Late-Night Scroll", px + pw / 2, py + 184, 20, color=C_MUTED, alpha=a, bold=False, align="center")

    # Countdown Ring sweeping 24:00:00 -> 00:00:00 from lt=0.6 to lt=4.0
    sweep = ease_in_out_cubic(seg(lt, 0.6, 3.6))
    rcx, rcy, rr = px + pw / 2, py + 335, 118
    ctx.new_path()
    ctx.arc(rcx, rcy, rr, 0, math.tau)
    ctx.set_source_rgba(1, 1, 1, 0.08 * a)
    ctx.set_line_width(14)
    ctx.stroke()

    ring_col = (
        lerp(C_VIOLET[0], C_EMERALD[0], celebrate),
        lerp(C_VIOLET[1], C_EMERALD[1], celebrate),
        lerp(C_VIOLET[2], C_EMERALD[2], celebrate),
    )
    ctx.new_path()
    ctx.arc(rcx, rcy, rr, -math.pi / 2, -math.pi / 2 + math.tau * (1.0 - sweep * 0.98 + celebrate * 0.98))
    ctx.set_source_rgba(ring_col[0], ring_col[1], ring_col[2], a)
    ctx.set_line_width(14)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.stroke()

    hrs_left = max(0, int((1.0 - sweep) * 24))
    mins_left = max(0, int(((1.0 - sweep) * 24 - hrs_left) * 60))
    if celebrate > 0.2:
        draw_checkmark_circle(ctx, rcx, rcy - 10, 42, C_EMERALD, celebrate * a)
        draw_text(ctx, "RESCUED!", rcx, rcy + 64, 24, color=C_MINT, alpha=celebrate * a, align="center")
    else:
        draw_hourglass(ctx, rcx, rcy - 34, 20, C_LAVENDER, a)
        time_str = "READY!" if sweep >= 0.99 else f"{hrs_left:02d}:{mins_left:02d}:00"
        draw_text(ctx, time_str, rcx, rcy + 26, 38, color=C_TEXT, alpha=a, align="center", family=FONT_MONO)
        draw_text(ctx, "Cooling Off" if sweep < 0.99 else "Still want it?", rcx, rcy + 62, 18, color=C_MUTED, alpha=a, bold=False, align="center")

    # Vault Buddy Vote badge inside phone
    p_buddy = ease_out_back(seg(lt, 4.0, 0.7))
    if p_buddy > 0.01:
        by = py + 486 + lerp(28, 0, p_buddy)
        rounded_rect(ctx, sx, by, sw, 78, 18)
        ctx.set_source_rgba(C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], 0.22 * p_buddy * a)
        ctx.fill_preserve()
        ctx.set_source_rgba(C_VIOLET[0], C_VIOLET[1], C_VIOLET[2], 0.65 * p_buddy * a)
        ctx.set_line_width(1.8)
        ctx.stroke()
        draw_text(ctx, "VAULT BUDDY VOTE", sx + 20, by + 30, 15, color=C_LAVENDER, alpha=p_buddy * a)
        draw_text(ctx, "Alex voted: Talk You Out of It!", sx + 20, by + 60, 22, color=C_TEXT, alpha=p_buddy * a)

    # Skip & Save Action Button with tap ripple at lt=6.8
    tap_scale = 1.0 - 0.04 * math.sin(seg(lt, 6.7, 0.45) * math.pi)
    btn_y = py + 594
    bw, bh = sw * tap_scale, 76 * tap_scale
    bx = px + pw / 2 - bw / 2
    rounded_rect(ctx, bx, btn_y, bw, bh, 20)
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
    ctx.fill()
    draw_text(
        ctx,
        "Saved +$120 to Kyoto!" if celebrate > 0.2 else "Skip & Save $120",
        px + pw / 2, btn_y + bh / 2 + 10, 26, color=(0.02, 0.12, 0.08), alpha=a, align="center",
    )

    # Right side: 3 Animated Step Cards + Surging Dream Goal Tank
    rx = 710
    rw = 1070
    steps = [
        ("1", "Share Any Link in 1 Tap", "Amazon, TikTok Shop, or Safari straight into your 24h / 48h / 72h Vault.", 0.4, C_VIOLET),
        ("2", "Ask a Vault Buddy (Zero Download)", "Friends vote 'Talk Me Out' or 'Worth It' in 1 tap from any chat.", 3.8, C_LAVENDER),
        ("3", "Skip & Save Directly Into Your Dream", "Saying no stops feeling like loss — every skipped buy funds what you love.", 6.4, C_EMERALD),
    ]
    for idx, (num, title, desc, start_t, col) in enumerate(steps):
        ps = ease_out_cubic(seg(lt, start_t, 0.65))
        sy = 285 + idx * 165 + lerp(28, 0, ps)
        rounded_rect(ctx, rx, sy, rw, 138, 22)
        ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.94 * ps * a)
        ctx.fill_preserve()
        active_border = 0.85 if (idx == 2 and celebrate > 0.1) else 0.32
        ctx.set_source_rgba(col[0], col[1], col[2], active_border * ps * a)
        ctx.set_line_width(2.2)
        ctx.stroke()

        rounded_rect(ctx, rx + 26, sy + 36, 62, 62, 16)
        ctx.set_source_rgba(col[0], col[1], col[2], 0.20 * ps * a)
        ctx.fill()
        draw_text(ctx, num, rx + 57, sy + 79, 34, color=col, alpha=ps * a, align="center")
        draw_text(ctx, title, rx + 114, sy + 64, 32, color=C_TEXT, alpha=ps * a)
        draw_text(ctx, desc, rx + 114, sy + 104, 23, color=C_MUTED, alpha=ps * a, bold=False)

    # Giant Dream Goal Progress Bar surging 48% -> 64%
    gy = 805
    rounded_rect(ctx, rx, gy, rw, 178, 26)
    ctx.set_source_rgba(C_SURFACE_HI[0], C_SURFACE_HI[1], C_SURFACE_HI[2], 0.96 * a)
    ctx.fill_preserve()
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], (0.35 + 0.6 * celebrate) * a)
    ctx.set_line_width(2.5)
    ctx.stroke()

    pct = lerp(48.0, 64.0, celebrate)
    saved = int(lerp(720, 840, celebrate))
    draw_text(ctx, "DREAM GOAL PROGRESS • KYOTO TRIP", rx + 34, gy + 48, 20, color=C_MINT, alpha=a)
    draw_text(ctx, f"${saved:,} / $1,500  ({int(round(pct))}%)", rx + rw - 34, gy + 50, 30, color=C_TEXT, alpha=a, align="right", family=FONT_MONO)

    rounded_rect(ctx, rx + 34, gy + 78, rw - 68, 34, 17)
    ctx.set_source_rgba(1, 1, 1, 0.09 * a)
    ctx.fill()
    rounded_rect(ctx, rx + 34, gy + 78, (rw - 68) * (pct / 100.0), 34, 17)
    pat = cairo.LinearGradient(rx + 34, 0, rx + rw - 34, 0)
    pat.add_color_stop_rgba(0.0, C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
    pat.add_color_stop_rgba(1.0, C_MINT[0], C_MINT[1], C_MINT[2], a)
    ctx.set_source(pat)
    ctx.fill()

    if celebrate > 0.05:
        draw_text(ctx, "+$120.00 Rescued from 24h Vault!", rx + 34, gy + 150, 26, color=C_MINT, alpha=celebrate * a)

        # Crisp vector confetti burst
        for k in range(26):
            ang = (k / 26.0) * math.tau + 0.2 * k
            dist = celebrate * (120 + (k % 5) * 48)
            fx = rx + rw * 0.56 + math.cos(ang) * dist
            fy = gy + 60 + math.sin(ang) * dist * 0.65 + (celebrate ** 2) * 90
            ca = (1.0 - seg(lt, 9.2, 1.1)) * a
            col = [C_EMERALD, C_MINT, C_GOLD, C_LAVENDER][k % 4]
            ctx.save()
            ctx.translate(fx, fy)
            ctx.rotate(celebrate * 5.0 + k)
            ctx.set_source_rgba(col[0], col[1], col[2], ca)
            ctx.rectangle(-7, -4, 14, 8)
            ctx.fill()
            ctx.restore()


def render_scene_5(ctx: cairo.Context, lt: float):
    """0:30 - 0:39 (9s) | Smart Weekend Buffer + Auto-Smoothing + Splurge Passes"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.5))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 8.3, 0.7))
    a = fade_in * fade_out

    draw_glow_orb(ctx, W * 0.65, H * 0.48, 650, C_EMERALD, 0.20 * a)
    draw_glow_orb(ctx, W * 0.22, H * 0.68, 480, C_GOLD, 0.12 * a)

    draw_text(ctx, "BUILT FOR REAL HUMAN WEEKENDS", 130, 155, 22, color=C_MINT, alpha=a)
    draw_text(ctx, "Smart Weekend Buffer & Zero-Shame Math.", 130, 222, 56, color=C_TEXT, alpha=a)

    # Animated 7-Day Bar Chart morphing from flat $50 -> 0.85x Mon-Thu / 1.20x Fri-Sun
    morph = ease_in_out_cubic(seg(lt, 1.5, 1.8))
    chart_x, chart_y, chart_w, chart_h = 130, 280, 1080, 560
    rounded_rect(ctx, chart_x, chart_y, chart_w, chart_h, 28)
    ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.94 * a)
    ctx.fill_preserve()
    ctx.set_source_rgba(1, 1, 1, 0.10 * a)
    ctx.set_line_width(2.0)
    ctx.stroke()

    draw_text(
        ctx,
        "Smart Weekend Buffer: ON (0.85x Mon–Thu  •  1.20x Fri–Sun)" if morph > 0.35 else "Rigid Flat Daily Budget ($50 every day)",
        chart_x + 36, chart_y + 56, 26, color=C_MINT if morph > 0.35 else C_MUTED, alpha=a,
    )

    days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    targets = [42.5, 42.5, 42.5, 42.5, 60.0, 60.0, 60.0]
    base_y = chart_y + 408
    max_bar_h = 260
    slot_w = (chart_w - 100) / 7.0

    for i, (day, target_val) in enumerate(zip(days, targets)):
        is_wknd = i >= 4
        val = lerp(50.0, target_val, morph)
        bh = (val / 70.0) * max_bar_h
        bx = chart_x + 56 + i * slot_w
        bw = slot_w - 28
        by = base_y - bh

        rounded_rect(ctx, bx, by, bw, bh, 16)
        col = C_EMERALD if is_wknd else (0.24, 0.44, 0.42)
        if morph < 0.15:
            col = (0.32, 0.38, 0.48)
        ctx.set_source_rgba(col[0], col[1], col[2], a)
        ctx.fill()

        draw_text(ctx, f"${val:.2f}".replace(".00", ""), bx + bw / 2, by - 16, 24, color=C_TEXT if is_wknd else C_MUTED, alpha=a, align="center", family=FONT_MONO)
        draw_text(ctx, day, bx + bw / 2, base_y + 38, 24, color=C_MINT if is_wknd else C_MUTED, alpha=a, align="center")

    # Exact weekly conservation pill cleanly below day labels
    p_eq = ease_out_cubic(seg(lt, 3.2, 0.7))
    draw_pill(
        ctx, chart_x + chart_w / 2, chart_y + chart_h - 74,
        "Exact $350 / Week Total — Extra Room Fri–Sun, Zero Guilt",
        (0.063, 0.725, 0.506), (0.431, 0.906, 0.718), (0.02, 0.12, 0.08),
        size=22, alpha=p_eq * a, align="center",
    )

    # Right column: 3 Anti-Shame Armor Cards
    armor = [
        ("Auto-Smoothing", "Overspent by $20? Gently spreads -$2/day instead of flashing angry red.", C_EMERALD, 3.6),
        ("Monthly Splurge Passes", "Exempt birthdays & dinners from Safe-to-Spend guilt-free.", C_GOLD, 4.7),
        ("72h Fresh-Slate Rescue", "Busy week? Reset momentum in 1 tap — keep 100% of your savings.", C_LAVENDER, 5.8),
    ]
    ax, aw = 1255, 535
    for idx, (title, desc, col, st) in enumerate(armor):
        pa = ease_out_cubic(seg(lt, st, 0.65))
        ay = 280 + idx * 195 + lerp(28, 0, pa)
        rounded_rect(ctx, ax, ay, aw, 170, 24)
        ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.95 * pa * a)
        ctx.fill_preserve()
        ctx.set_source_rgba(col[0], col[1], col[2], 0.45 * pa * a)
        ctx.set_line_width(2.0)
        ctx.stroke()

        draw_checkmark_circle(ctx, ax + 44, ay + 48, 18, col, pa * a)
        draw_text(ctx, title, ax + 78, ay + 57, 28, color=C_TEXT, alpha=pa * a)
        # Wrap short two lines manually cleanly
        mid = len(desc) // 2
        split = desc.find(" ", mid - 6)
        line1, line2 = (desc[:split], desc[split + 1:]) if split != -1 else (desc, "")
        draw_text(ctx, line1, ax + 30, ay + 105, 22, color=C_MUTED, alpha=pa * a, bold=False)
        if line2:
            draw_text(ctx, line2, ax + 30, ay + 138, 22, color=C_MUTED, alpha=pa * a, bold=False)


def render_scene_6(ctx: cairo.Context, lt: float):
    """0:39 - 0:47 (8s) | Phase 3 Pro Moat: Vampire Radar + On-Device Pattern Coach"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.5))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 7.3, 0.7))
    a = fade_in * fade_out

    slay = ease_out_cubic(seg(lt, 3.9, 0.65))
    draw_glow_orb(ctx, W * 0.28, H * 0.55, 520, C_VIOLET, 0.22 * a)
    draw_glow_orb(ctx, W * 0.72, H * 0.50, 560, C_EMERALD, (0.14 + 0.16 * slay) * a)

    draw_text(ctx, "100% ON-DEVICE INTELLIGENCE • ZERO CLOUD SNOOPING", 130, 155, 22, color=C_LAVENDER, alpha=a)
    draw_text(ctx, "Slay Subscription Vampires & Hidden Triggers.", 130, 222, 54, color=C_TEXT, alpha=a)

    # Left: Animated Vector Radar Dish
    rcx, rcy, rmax = 430, 575, 250
    for mult in (1.0, 0.68, 0.36):
        ctx.new_path()
        ctx.arc(rcx, rcy, rmax * mult, 0, math.tau)
        ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.22 * a)
        ctx.set_line_width(2.0)
        ctx.stroke()

    # Rotating radar wedge
    ang = (lt * 2.1) % math.tau
    for k in range(18):
        wa = (1.0 - k / 18.0) * 0.24 * a
        ctx.new_path()
        ctx.move_to(rcx, rcy)
        ctx.arc(rcx, rcy, rmax, ang - (k + 1) * 0.045, ang - k * 0.045)
        ctx.close_path()
        ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], wa)
        ctx.fill()

    # Radar blips
    blips = [(rcx + 110, rcy - 95, C_CORAL, 1.0), (rcx - 130, rcy + 70, C_CORAL, 1.0 - slay), (rcx + 55, rcy + 145, C_GOLD, 1.0)]
    for bx, by, col, vis in blips:
        if vis > 0.05:
            pulse = 1.0 + 0.35 * math.sin(lt * 6.0 + bx)
            ctx.new_path()
            ctx.arc(bx, by, 14 * pulse, 0, math.tau)
            ctx.set_source_rgba(col[0], col[1], col[2], 0.28 * vis * a)
            ctx.fill()
            ctx.new_path()
            ctx.arc(bx, by, 7, 0, math.tau)
            ctx.set_source_rgba(col[0], col[1], col[2], vis * a)
            ctx.fill()

    draw_text(ctx, "VAMPIRE RADAR", rcx, rcy + rmax + 54, 24, color=C_MINT, alpha=a, align="center")

    # Right: Tracked Recurring Subscriptions with live Slay interaction
    rx, rw = 770, 1020
    subs = [
        ("Streaming Pro", "$20 / mo", "$240 / yr", False),
        ("Mystery Snack Box", "$29 / mo", "$348 / yr", True),
        ("Forgotten Fitness App", "$15 / mo", "$180 / yr", False),
    ]
    for idx, (name, mo, yr, is_slayed) in enumerate(subs):
        ps = ease_out_cubic(seg(lt, 0.4 + idx * 0.35, 0.55))
        sy = 295 + idx * 136 + lerp(24, 0, ps)
        slayed_now = is_slayed and slay > 0.25
        rounded_rect(ctx, rx, sy, rw, 114, 22)
        ctx.set_source_rgba(C_SURFACE[0], C_SURFACE[1], C_SURFACE[2], 0.95 * ps * a)
        ctx.fill_preserve()
        bcol = C_EMERALD if slayed_now else (C_CORAL if is_slayed else C_MUTED)
        ctx.set_source_rgba(bcol[0], bcol[1], bcol[2], (0.75 if slayed_now else 0.30) * ps * a)
        ctx.set_line_width(2.2)
        ctx.stroke()

        draw_text(ctx, ("SLAYED  " if slayed_now else "") + name, rx + 32, sy + 52, 30, color=C_MINT if slayed_now else C_TEXT, alpha=ps * a)
        draw_text(ctx, f"{mo}   •   {yr} annual drain", rx + 32, sy + 88, 22, color=C_MUTED, alpha=ps * a, bold=False)

        # Action pill on right
        btn_txt = "+$348/yr Saved!" if slayed_now else "Slay"
        btn_bg = C_EMERALD if slayed_now else (0.957, 0.247, 0.369)
        btn_tc = (0.02, 0.12, 0.08) if slayed_now else C_TEXT
        draw_pill(ctx, rx + rw - 28, sy + 30, btn_txt, btn_bg, btn_bg, btn_tc, size=22, alpha=ps * a, align="right")

    # Bottom Pro Moat Strip (Pattern Coach + Encrypted Backup + Duo)
    p_moat = ease_out_cubic(seg(lt, 4.4, 0.75))
    moat_y = 735
    rounded_rect(ctx, rx, moat_y, rw, 210, 24)
    ctx.set_source_rgba(C_SURFACE_HI[0], C_SURFACE_HI[1], C_SURFACE_HI[2], 0.95 * p_moat * a)
    ctx.fill_preserve()
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.45 * p_moat * a)
    ctx.set_line_width(2.0)
    ctx.stroke()

    draw_text(ctx, "ON-DEVICE PATTERN COACH & ZERO-TRUST PRIVACY", rx + 32, moat_y + 46, 19, color=C_MINT, alpha=p_moat * a)
    draw_text(ctx, "Spots late-night impulse windows & weekend spikes locally.", rx + 32, moat_y + 92, 28, color=C_TEXT, alpha=p_moat * a)
    draw_text(ctx, "Pair a Furlo Duo partner  •  Export passphrase-encrypted FLBK1 backups.", rx + 32, moat_y + 136, 23, color=C_MUTED, alpha=p_moat * a, bold=False)
    draw_text(ctx, "Annual Savings Found: $348/yr -> 23% of Kyoto Trip Funded", rx + 32, moat_y + 180, 24, color=C_GOLD, alpha=p_moat * a)


def render_scene_7(ctx: cairo.Context, lt: float):
    """0:47 - 0:53 (6s) | Sunday Impulse Rescue Receipt + 4 Calm Themes"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.5))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 5.3, 0.7))
    a = fade_in * fade_out

    draw_glow_orb(ctx, W * 0.34, H * 0.52, 560, C_EMERALD, 0.22 * a)
    draw_glow_orb(ctx, W * 0.74, H * 0.52, 520, C_VIOLET, 0.20 * a)

    draw_text(ctx, "WEEKLY REWARD & PERSONALIZATION", 130, 150, 22, color=C_MINT, alpha=a)
    draw_text(ctx, "Celebrate Every Sunday. Style It Your Way.", 130, 215, 54, color=C_TEXT, alpha=a)

    # Left: Thermal Paper Sunday Rescue Receipt rising smoothly
    p_rec = ease_out_cubic(seg(lt, 0.25, 0.85))
    rx, rw, rh = 160, 680, 650
    ry = lerp(360, 285, p_rec)
    rounded_rect(ctx, rx, ry, rw, rh, 28)
    ctx.set_source_rgba(C_SURFACE_HI[0], C_SURFACE_HI[1], C_SURFACE_HI[2], 0.98 * p_rec * a)
    ctx.fill_preserve()
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.65 * p_rec * a)
    ctx.set_line_width(2.5)
    ctx.stroke()

    draw_text(ctx, "SUNDAY IMPULSE RESCUE RECEIPT", rx + rw / 2, ry + 64, 22, color=C_MINT, alpha=p_rec * a, align="center", family=FONT_MONO)
    draw_text(ctx, "Vault Guardian", rx + rw / 2, ry + 124, 46, color=C_TEXT, alpha=p_rec * a, align="center")

    # Dashed divider
    ctx.save()
    ctx.set_dash([10.0, 8.0])
    ctx.set_source_rgba(1, 1, 1, 0.22 * p_rec * a)
    ctx.set_line_width(2.0)
    ctx.move_to(rx + 42, ry + 162)
    ctx.line_to(rx + rw - 42, ry + 162)
    ctx.stroke()
    ctx.restore()

    rows = [
        ("Items Resisted This Week", "4 impulses", C_TEXT),
        ("Total Dollars Rescued", "$284.00", C_MINT),
        ("Honest Check-In Streak", "12 Days", C_GOLD),
        ("Dream Goal Funded", "Kyoto Trip • 64%", C_LAVENDER),
    ]
    for i, (k, v, col) in enumerate(rows):
        pr = ease_out_cubic(seg(lt, 0.75 + i * 0.25, 0.45))
        row_y = ry + 230 + i * 78
        draw_text(ctx, k, rx + 46, row_y, 26, color=C_MUTED, alpha=pr * a, bold=False)
        draw_text(ctx, v, rx + rw - 46, row_y, 30 if i == 1 else 26, color=col, alpha=pr * a, align="right", family=FONT_MONO)

    rounded_rect(ctx, rx + 46, ry + rh - 108, rw - 92, 68, 18)
    ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], p_rec * a)
    ctx.fill()
    draw_text(ctx, "Share Receipt to Stories / TikTok", rx + rw / 2, ry + rh - 64, 24, color=(0.02, 0.12, 0.08), alpha=p_rec * a, align="center")

    # Right: 4 Switchable WCAG-AA Theme Cards
    tx, tw = 930, 850
    draw_text(ctx, "4 WCAG-AA SWITCHABLE THEMES", tx, 315, 22, color=C_LAVENDER, alpha=a)
    themes = [
        ("Emerald Mint", "Calm midnight slate & crisp emerald", C_BG, C_EMERALD, C_TEXT),
        ("Warm Oatmeal", "Editorial paper light mode", C_CREAM, (0.02, 0.59, 0.41), (0.10, 0.10, 0.12)),
        ("Nordic Frost", "Crisp daylight minimalist clarity", C_FROST, (0.15, 0.39, 0.92), (0.06, 0.09, 0.16)),
        ("Neon Cyber", "High-energy electric violet & mint", (0.05, 0.03, 0.14), (0.20, 0.95, 0.65), C_TEXT),
    ]
    for i, (name, sub, bg, acc, tc) in enumerate(themes):
        pt = ease_out_cubic(seg(lt, 0.6 + i * 0.38, 0.55))
        ty = 345 + i * 150 + lerp(24, 0, pt)
        rounded_rect(ctx, tx, ty, tw, 128, 22)
        ctx.set_source_rgba(bg[0], bg[1], bg[2], pt * a)
        ctx.fill_preserve()
        ctx.set_source_rgba(acc[0], acc[1], acc[2], 0.85 * pt * a)
        ctx.set_line_width(3.0)
        ctx.stroke()

        # Theme accent swatch circle
        ctx.new_path()
        ctx.arc(tx + 54, ty + 64, 24, 0, math.tau)
        ctx.set_source_rgba(acc[0], acc[1], acc[2], pt * a)
        ctx.fill()
        draw_text(ctx, name, tx + 102, ty + 58, 32, color=tc, alpha=pt * a)
        sub_col = (0.35, 0.40, 0.48) if bg[0] > 0.7 else C_MUTED
        draw_text(ctx, sub, tx + 102, ty + 94, 22, color=sub_col, alpha=pt * a, bold=False)


def render_scene_8(ctx: cairo.Context, lt: float):
    """0:53 - 1:00 (7s) | Wave 1 Genesis Founders High-Converting Sign-Up CTA"""
    fade_in = ease_out_cubic(seg(lt, 0.0, 0.6))
    fade_out = 1.0 - ease_in_out_cubic(seg(lt, 6.45, 0.55))
    a = fade_in * fade_out

    draw_glow_orb(ctx, W * 0.32, H * 0.42, 680, C_EMERALD, 0.26 * a)
    draw_glow_orb(ctx, W * 0.72, H * 0.55, 680, C_GOLD, 0.22 * a)

    # Frosted Luxury Founding Member Pass Card
    cw, ch = 1360, 770
    cx = (W - cw) / 2
    p_card = ease_out_back(seg(lt, 0.1, 0.8), s=1.1)
    cy = lerp(220, 155, p_card)

    rounded_rect(ctx, cx, cy, cw, ch, 38)
    ctx.set_source_rgba(0.067, 0.098, 0.165, 0.96 * a)
    ctx.fill_preserve()
    pat = cairo.LinearGradient(cx, cy, cx + cw, cy + ch)
    pat.add_color_stop_rgba(0.0, C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], 0.95 * a)
    pat.add_color_stop_rgba(0.55, C_MINT[0], C_MINT[1], C_MINT[2], 0.85 * a)
    pat.add_color_stop_rgba(1.0, C_GOLD[0], C_GOLD[1], C_GOLD[2], 0.95 * a)
    ctx.set_source(pat)
    ctx.set_line_width(4.0)
    ctx.stroke()

    # Brand mark + Eyebrow
    draw_brand_mark(ctx, cx + 88, cy + 82, 54, alpha=a)
    draw_text(ctx, "Furlo", cx + 132, cy + 86, 36, color=C_TEXT, alpha=a)
    draw_text(ctx, "by Enclined", cx + 234, cy + 86, 22, color=C_MUTED, alpha=a, bold=False)

    draw_pill(
        ctx, cx + cw - 52, cy + 54,
        "WAVE 1 • GENESIS FOUNDERS (FIRST 100 ONLY)",
        (0.961, 0.620, 0.043), (0.961, 0.620, 0.043), (0.08, 0.05, 0.01),
        size=20, alpha=a, align="right",
    )

    # Main Offer Typography
    p_off = ease_out_cubic(seg(lt, 0.55, 0.75))
    draw_text(ctx, "60 Days Free", W / 2, cy + 245, 108, color=C_TEXT, alpha=p_off * a, align="center")
    draw_text(ctx, "$2/mo Locked Forever", W / 2, cy + 338, 72, color=C_MINT, alpha=p_off * a, align="center")
    draw_text(
        ctx,
        "or $19/year  •  Resisting ONE $25 impulse pays for an entire year",
        W / 2, cy + 402, 30, color=(0.99, 0.86, 0.54), alpha=p_off * a, bold=False, align="center",
    )

    # Scarcity Bar (74 / 100 Spots Claimed)
    bar_w = 880
    bar_x = (W - bar_w) / 2
    bar_y = cy + 448
    fill = ease_out_cubic(seg(lt, 1.15, 1.4)) * 0.74
    rounded_rect(ctx, bar_x, bar_y, bar_w, 26, 13)
    ctx.set_source_rgba(1, 1, 1, 0.10 * a)
    ctx.fill()
    rounded_rect(ctx, bar_x, bar_y, bar_w * fill, 26, 13)
    bpat = cairo.LinearGradient(bar_x, 0, bar_x + bar_w, 0)
    bpat.add_color_stop_rgba(0.0, C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
    bpat.add_color_stop_rgba(1.0, C_GOLD[0], C_GOLD[1], C_GOLD[2], a)
    ctx.set_source(bpat)
    ctx.fill()
    spots = int(round(fill * 100))
    draw_text(
        ctx,
        f"{spots} / 100 Genesis Spots Claimed  •  Only {100 - spots} Left Before Wave 2",
        W / 2, bar_y + 62, 24, color=C_TEXT, alpha=a, align="center",
    )

    # Pulsing Primary Sign-Up CTA Pill
    p_cta = ease_out_back(seg(lt, 1.85, 0.7))
    pulse = 1.0 + 0.025 * math.sin(lt * 5.0)
    cta_w, cta_h = 720 * pulse * clamp01(p_cta), 92 * pulse * clamp01(p_cta)
    if cta_w > 10:
        cta_x = W / 2 - cta_w / 2
        cta_y = cy + 568 - (cta_h - 92) / 2
        rounded_rect(ctx, cta_x, cta_y, cta_w, cta_h, cta_h / 2)
        ctx.set_source_rgba(C_EMERALD[0], C_EMERALD[1], C_EMERALD[2], a)
        ctx.fill()
        draw_text(
            ctx,
            "Start Free at enclined.com/furlo  ->",
            W / 2, cta_y + cta_h / 2 + 12, 34 * pulse, color=(0.02, 0.12, 0.08), alpha=a, align="center",
        )

    # Trust Strip
    draw_text(
        ctx,
        "Free Core Forever   •   3 Golden Ticket Invites   •   Zero Bank Logins   •   Cancel in 1 Tap",
        W / 2, cy + ch - 42, 22, color=C_MUTED, alpha=a, bold=False, align="center",
    )


def render_frame(ctx: cairo.Context, t: float):
    # Base canvas gradient
    pat = cairo.LinearGradient(0, 0, W, H)
    pat.add_color_stop_rgb(0.0, C_BG_DARK[0], C_BG_DARK[1], C_BG_DARK[2])
    pat.add_color_stop_rgb(1.0, C_BG[0], C_BG[1], C_BG[2])
    ctx.set_source(pat)
    ctx.rectangle(0, 0, W, H)
    ctx.fill()
    draw_subtle_grid(ctx, alpha=0.04)

    if t < 6.0:
        render_scene_1(ctx, t)
    elif t < 12.0:
        render_scene_2(ctx, t - 6.0)
    elif t < 19.0:
        render_scene_3(ctx, t - 12.0)
    elif t < 30.0:
        render_scene_4(ctx, t - 19.0)
    elif t < 39.0:
        render_scene_5(ctx, t - 30.0)
    elif t < 47.0:
        render_scene_6(ctx, t - 39.0)
    elif t < 53.0:
        render_scene_7(ctx, t - 47.0)
    else:
        render_scene_8(ctx, t - 53.0)

    draw_progress_bar_footer(ctx, t)


# --- Lush Minimalist Ambient Fintech Audio + UI SFX Synthesizer ---

def add_note(buf: np.ndarray, start_s: float, dur_s: float, freq: float, amp: float, pan: float = 0.0, bright: float = 0.3):
    i0 = int(start_s * SAMPLE_RATE)
    n = int(dur_s * SAMPLE_RATE)
    if i0 >= len(buf) or n <= 0:
        return
    i1 = min(len(buf), i0 + n)
    t = np.arange(i1 - i0) / SAMPLE_RATE
    env = np.minimum(t / 0.02, 1.0) * np.exp(-t * (3.2 / max(dur_s, 0.25)))
    sig = (
        np.sin(2 * np.pi * freq * t)
        + bright * 0.45 * np.sin(2 * np.pi * freq * 2.0 * t) * np.exp(-t * 4.0)
        + bright * 0.18 * np.sin(2 * np.pi * freq * 3.0 * t) * np.exp(-t * 7.0)
    ) * env * amp
    l_gain = math.cos((pan + 1.0) * math.pi / 4.0)
    r_gain = math.sin((pan + 1.0) * math.pi / 4.0)
    buf[i0:i1, 0] += sig * l_gain
    buf[i0:i1, 1] += sig * r_gain


def add_pad_chord(buf: np.ndarray, start_s: float, dur_s: float, freqs, amp: float = 0.06):
    i0 = int(start_s * SAMPLE_RATE)
    n = int(dur_s * SAMPLE_RATE)
    if i0 >= len(buf) or n <= 0:
        return
    i1 = min(len(buf), i0 + n)
    t = np.arange(i1 - i0) / SAMPLE_RATE
    att = np.minimum(t / 0.85, 1.0)
    rel = np.minimum((dur_s - t) / 1.1, 1.0)
    env = np.clip(att * rel, 0.0, 1.0)
    chord_l = np.zeros_like(t)
    chord_r = np.zeros_like(t)
    for idx, f in enumerate(freqs):
        # Gentle stereo detune for warm analog pad sheen
        chord_l += np.sin(2 * np.pi * (f * 0.999) * t) + 0.18 * np.sin(2 * np.pi * (f * 2.0) * t)
        chord_r += np.sin(2 * np.pi * (f * 1.001) * t) + 0.18 * np.sin(2 * np.pi * (f * 2.0) * t)
    scale = (amp / max(len(freqs), 1)) * env
    buf[i0:i1, 0] += chord_l * scale
    buf[i0:i1, 1] += chord_r * scale


def synthesize_audio(wav_path: str):
    n_samples = int(DURATION * SAMPLE_RATE)
    buf = np.zeros((n_samples, 2), dtype=np.float64)

    # Warm uplifting progression (C minor 9 -> Ab maj7 -> Eb maj9 -> Bb6), 4s per chord
    chords = [
        [130.81, 196.00, 233.08, 293.66, 311.13],  # Cm9
        [103.83, 155.56, 207.65, 246.94, 311.13],  # Abmaj7
        [155.56, 233.08, 293.66, 349.23, 392.00],  # Ebmaj9
        [116.54, 174.61, 233.08, 293.66, 349.23],  # Bb6
    ]
    for bar in range(15):
        st = bar * 4.0
        amp = 0.085 if bar >= 3 else 0.06
        add_pad_chord(buf, st, 4.4, chords[bar % 4], amp=amp)

    # Soft marimba/kalimba rhythmic pulse starting at Furlo Reveal (t=12s)
    arp_notes = [311.13, 392.00, 466.16, 587.33, 466.16, 392.00, 523.25, 466.16]
    t_cur = 12.0
    step_idx = 0
    while t_cur < 58.0:
        f = arp_notes[step_idx % len(arp_notes)]
        pan = -0.25 if step_idx % 2 == 0 else 0.25
        add_note(buf, t_cur, 0.42, f, amp=0.042, pan=pan, bright=0.35)
        t_cur += 0.5
        step_idx += 1

    # Targeted UI & Conversion Beat SFX
    add_note(buf, 1.15, 0.35, 622.25, amp=0.09, pan=0.0, bright=0.5)  # 11:14 PM Cart ping
    for idx in range(3):
        add_note(buf, 6.3 + idx * 0.32, 0.15, 240.0 - idx * 25, amp=0.07, bright=0.1)  # Pain ticks
    add_note(buf, 9.3, 0.9, 523.25, amp=0.09, bright=0.4)            # Calm reframe chime
    add_note(buf, 12.2, 0.9, 587.33, amp=0.11, bright=0.55)          # Furlo reveal
    add_note(buf, 19.6, 0.8, 523.25, amp=0.10, bright=0.45)          # Vault park chime
    add_note(buf, 23.0, 0.45, 783.99, amp=0.11, pan=0.2, bright=0.5) # Vault Buddy vote pop
    # Skip & Save celebratory ascending major-9th arpeggio (t=26.2s)
    for k, nf in enumerate([523.25, 659.25, 783.99, 987.77, 1174.66]):
        add_note(buf, 26.2 + k * 0.08, 0.95, nf, amp=0.10, pan=(k - 2) * 0.2, bright=0.6)
    add_note(buf, 31.6, 0.7, 659.25, amp=0.09, bright=0.45)          # Weekend buffer rise
    add_note(buf, 39.5, 0.5, 880.00, amp=0.08, pan=-0.3, bright=0.3) # Radar sonar ping
    # Vampire Slay victory double-chime (t=42.9s)
    add_note(buf, 42.9, 0.5, 587.33, amp=0.11, bright=0.55)
    add_note(buf, 43.05, 0.8, 880.00, amp=0.12, bright=0.6)
    add_note(buf, 47.4, 0.8, 698.46, amp=0.09, bright=0.45)          # Sunday Receipt glide
    # Final Wave 1 resolving Emerald-Gold chord (t=53.2s)
    for k, nf in enumerate([261.63, 392.00, 523.25, 659.25, 783.99]):
        add_note(buf, 53.2 + k * 0.06, 3.2, nf, amp=0.075, pan=(k - 2) * 0.18, bright=0.4)

    # Gentle fade-in (0.4s) & fade-out (1.2s) + soft limiter
    fade_in_n = int(0.4 * SAMPLE_RATE)
    fade_out_n = int(1.2 * SAMPLE_RATE)
    buf[:fade_in_n] *= np.linspace(0.0, 1.0, fade_in_n)[:, None]
    buf[-fade_out_n:] *= np.linspace(1.0, 0.0, fade_out_n)[:, None]

    peak = np.max(np.abs(buf)) + 1e-9
    buf = np.tanh((buf / peak) * 0.92) * 0.85
    pcm = (buf * 32767.0).astype(np.int16)

    with wave.open(wav_path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm.tobytes())


def main():
    OUT_MP4.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmpdir:
        wav_path = os.path.join(tmpdir, "soundtrack.wav")
        print("Synthesizing stereo ambient soundtrack & UI SFX...")
        synthesize_audio(wav_path)

        ffmpeg_cmd = [
            "ffmpeg",
            "-y",
            "-f", "rawvideo",
            "-vcodec", "rawvideo",
            "-pix_fmt", "bgra",
            "-s", f"{W}x{H}",
            "-r", str(FPS),
            "-i", "-",
            "-i", wav_path,
            "-c:v", "libx264",
            "-preset", "medium",
            "-crf", "20",
            "-pix_fmt", "yuv420p",
            "-c:a", "aac",
            "-b:a", "192k",
            "-movflags", "+faststart",
            "-shortest",
            str(OUT_MP4),
        ]

        print(f"Rendering {TOTAL_FRAMES} frames ({W}x{H} @ {FPS}fps) -> {OUT_MP4}")
        proc = subprocess.Popen(
            ffmpeg_cmd,
            stdin=subprocess.PIPE,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
        )
        assert proc.stdin is not None

        surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
        ctx = cairo.Context(surface)

        for frame_idx in range(TOTAL_FRAMES):
            t = frame_idx / FPS
            render_frame(ctx, t)
            surface.flush()
            proc.stdin.write(surface.get_data())
            if (frame_idx + 1) % 300 == 0:
                print(f"  Rendered {frame_idx + 1}/{TOTAL_FRAMES} frames ({(frame_idx + 1)/FPS:.0f}s)")

        proc.stdin.close()
        stderr = proc.stderr.read().decode("utf-8", errors="ignore") if proc.stderr else ""
        ret = proc.wait()
        if ret != 0:
            raise RuntimeError(f"ffmpeg failed ({ret}):\n{stderr}")

    size_mb = OUT_MP4.stat().st_size / (1024 * 1024)
    print(f"Done! Built {OUT_MP4} ({size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
