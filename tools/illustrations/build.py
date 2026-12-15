# Dental Trait Recorder: trait catalogue + one illustration per grade.
#
#   python build.py <assets_dir> <review_html>
#
# Writes <assets_dir>/<trait_id>/<code>.svg, <assets_dir>/traits.json (the catalogue the app reads,
# with the scoring definition of every grade) and a review sheet with every drawing.
# Grade wording paraphrases Scott & Irish (2017) Human Tooth Crown and Root Morphology, which
# follows Turner, Nichol & Scott (1991) and the ASU plaques. Breakpoints: Irish et al. (2020), Table 3.
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import drawers as D  # noqa: E402
from drawers import (svg, txt, crown, relief, fissure, tri, band, mound, pit, closed_path, open_path,  # noqa: E402
                     outline_again, um_draw, lm_draw, up_base2, ui_lingual, UI_PTS, UPM_PTS, ENAMEL, INK)

# ----------------------------------------------------------------------------------------------
# Colour: the drawings were made in orange; DTR uses the garnet palette of the logo.
# ----------------------------------------------------------------------------------------------
GARNET, GARNET_DARK, WHEAT = '#8E2A3B', '#6A1D2B', '#D9B98A'
RECOLOUR = {
    '#d9480f': GARNET, '#b9471a': GARNET_DARK, '#7a3a1a': '#4E1520',
    '#f8c9a8': '#EDCFD4', '#f6b48a': '#E3AEB8', '#eea578': '#D48E9B', '#fff6ee': '#FCF3F4', '#fff3e8': '#FCF1F3',
    '#b88f6a': '#9A6B74',
    '#dbe4ee': '#F3E7D2', '#6d84a0': '#A8854E',                      # reference cusp (cusp 6) in wheat
    '#333': '#2A1A1C', '#444': '#3D2B2E', '#555': '#5A4649', '#777': '#7A6669', '#999': '#9C8C8E',
    '#9a9a9a': '#9C8C8E', '#7a7a7a': '#7A6669', '#ddd': '#E5DAD3', '#e3e3e3': '#E5DAD3',
}
ACC, ACCF, ROOT, MUTE = GARNET, '#EDCFD4', '#F1E8DC', '#7A6669'


def recolour(s):
    return re.sub(r'#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b', lambda m: RECOLOUR.get(m.group(0).lower(), m.group(0)), s)


# ----------------------------------------------------------------------------------------------
# Frame for the new drawings: orientation words around the drawing, grade underneath.
# ----------------------------------------------------------------------------------------------
LAB = '#5A4649'


def panel(inner, grade, w=124, h=124, head='', left='', right='', top='', bottom='', cap=''):
    T = 26 if top else 14
    out = f'<g transform="translate(0,{T})">{inner}</g>'
    if head:
        out += txt(w / 2, 10, head, 8, LAB)
    if top:
        out += txt(w / 2, 22, top, 8.5, LAB)
    mid = T + min(h, 110) / 2
    if left:
        out += txt(6, mid, left, 9, LAB)
    if right:
        out += txt(w - 6, mid, right, 9, LAB)
    y = T + h
    if bottom:
        y += 10
        out += txt(w / 2, y, bottom, 8.5, LAB)
    if cap:
        y += 11
        out += txt(w / 2, y, cap, 7.5, '#3D2B2E')
    H = y + 20
    out += (f'<text x="{w/2}" y="{H-4}" text-anchor="middle" font-family="Arial" font-size="13" '
            f'font-weight="bold" fill="{INK}">{grade}</text>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:g} {H:g}" width="{w:g}" height="{H:g}">{out}</svg>'


def path(d, fill=ENAMEL, stroke=INK, sw=2, extra=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" {extra}/>'


def scaled(pts, s, dx, dy, ox=0, oy=0):
    return [((x - ox) * s + dx, (y - oy) * s + dy) for x, y in pts]


def hl_line(d, w=2.6, op=0.85):
    return f'<path d="{d}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-linecap="round" stroke-opacity="{op}"/>'


def root_shape(d, highlight=False):
    return path(d, ROOT, ACC if highlight else INK, 1.8 if highlight else 1.5)


def gtag(grade, label):
    return label if label != grade else grade


# ======================================= INCISORS ===============================================

def labial_convexity(code):
    g = int(code)
    b = [0, 3, 6, 9, 12, 15][g]
    outline = (f'M14,30 C40,{30-b*1.6} 80,{30-b*1.6} 106,30 C110,34 108,40 102,42 '
               f'C80,46 40,46 18,42 C12,40 10,34 14,30 Z')
    body = path(outline) + hl_line(f'M14,30 C40,{30-b*1.6} 80,{30-b*1.6} 106,30', 3, 1)
    body += f'<path d="M14,30 L106,30" fill="none" stroke="{MUTE}" stroke-width="1" stroke-dasharray="2 2"/>'
    cap = ['flat', 'trace', 'weak', 'moderate', 'pronounced', 'very pronounced'][g]
    return panel(f'<g transform="translate(0,6)">{body}</g>', code, 120, 56, head='seen from INCISAL',
                 top='LABIAL', bottom='LINGUAL', left='M', right='D', cap=cap)


TD_RIDGES = {0: [], 1: ['s'], 2: ['s', 's'], 3: ['m', 's'], 4: ['m', 'm'], 5: ['m', 'p'], 6: ['p', 'p']}


def tuberculum_dentale(code):
    g = int(code)
    spec = {'s': (3.0, 11), 'm': (4.6, 16), 'p': (6.4, 22)}
    rs = TD_RIDGES[g]
    xs = [60] if len(rs) == 1 else [54, 66]
    extra = ''
    for x, r in zip(xs, rs):
        w, ln = spec[r]
        extra += band([(x, 75), (x + (x - 60) * 0.12, 75 - ln / 2), (x + (x - 60) * 0.2, 75 - ln)], [w, w * 0.7, 0.8])
    cap = {0: 'no ridges', 1: 'one slight ridge', 2: 'two slight ridges', 3: 'moderate + slight',
           4: 'two moderate', 5: 'moderate + pronounced', 6: 'two pronounced'}[g]
    return D.svg(ui_lingual(extra) + txt(60, 128, cap, 7.5, '#3D2B2E'), code, 120, 146)


# upper lateral incisor variants: UI1 (ghost, for size) + UI2, lingual view
def _ui(s, dx, dy):
    return scaled(UI_PTS, s, dx, dy, 25, 8)


def ui2_variants(code):
    g = int(code)
    ui1 = closed_path(_ui(0.6, 8, 18))
    body = (f'<path d="M24,62 C26,74 28,82 33,88 C38,82 40,74 42,62" fill="{ROOT}" stroke="{MUTE}" stroke-width="1" stroke-dasharray="3 2"/>'
            + path(ui1, '#F4EEE6', MUTE, 1.3) + txt(33, 100, 'UI1', 7.5, MUTE))
    norm = _ui(0.46, 64, 22)
    root2 = f'<path d="M75,55 C76,66 78,74 81,80 C84,74 86,66 87,55" fill="{ROOT}" stroke="{INK}" stroke-width="1" stroke-dasharray="3 2"/>'
    if g == 0:
        d = closed_path(norm)
        body += root2 + crown(d)
    elif g == 1:
        d = closed_path(_ui(0.27, 72, 28))
        body += f'<path d="M77,47 C78,54 79,59 81,62 C83,59 84,54 85,47" fill="{ROOT}" stroke="{INK}" stroke-width="1" stroke-dasharray="3 2"/>'
        body += crown(d) + outline_again(d).replace(INK, ACC)
    elif g == 2:
        d = closed_path(norm)
        body += path(d, 'none', ACC, 1.4, 'stroke-dasharray="3 3"') + txt(81, 44, 'absent', 8, ACC)
    elif g == 3:
        d = closed_path([(81, 18), (86, 26), (90, 42), (88, 54), (81, 58), (74, 54), (72, 42), (76, 26)])
        body += root2 + crown(d) + outline_again(d).replace(INK, ACC)
    elif g == 6:
        d = closed_path([(66, 24), (78, 20), (96, 25), (93, 36), (97, 44), (86, 56), (76, 56), (70, 44)])
        body += root2 + path(d, ACCF, ACC, 1.5) + txt(81, 46, '?', 14, ACC)
    else:
        d = closed_path(norm)
        body += root2 + crown(d)
        if g == 4:
            body += mound(81, 40, 5.5, 12, apex=True, groove=False)
        else:
            body += band([(81, 54), (81, 40), (81, 25)], [7, 6, 5])
    body += txt(81, 100, 'UI2', 7.5, INK)
    cap = ['normal', 'diminutive (< ½ UI1)', 'congenitally absent', 'peg-shaped', 'talon cusp', 'triform',
           'other unusual form'][g]
    return panel(body, code, 120, 104, head='seen from LINGUAL', left='M', right='D', cap=cap)


UI1_LABIAL_PTS = [(22, 12), (26, 6), (60, 5), (94, 6), (98, 12), (96, 36), (88, 60), (76, 76), (60, 80), (44, 76),
                  (32, 60), (24, 36)]


def midline_diastema(code):
    g = int(code)
    gap = 2 if g == 0 else 14
    body = ''
    for side in (-1, 1):
        x0 = 60 + side * (gap / 2)
        pts = [(x0 + side * (x - 22) * 0.48, 16 + (y - 5) * 0.62) for x, y in UI1_LABIAL_PTS]
        cx = x0 + side * 18
        body += (f'<path d="M{cx-9},62 C{cx-8},80 {cx-4},92 {cx},98 C{cx+4},92 {cx+8},80 {cx+9},62" fill="{ROOT}" '
                 f'stroke="{INK}" stroke-width="1" stroke-dasharray="3 2"/>')
        d = closed_path(pts)
        body += crown(d) + outline_again(d)
    body += f'<path d="M60,6 L60,104" stroke="{MUTE}" stroke-width="0.8" stroke-dasharray="2 2"/>'
    y = 38
    body += (f'<path d="M{60-gap/2-9},{y} L{60-gap/2},{y} M{60+gap/2},{y} L{60+gap/2+9},{y}" stroke="{ACC}" stroke-width="1.6"/>'
             f'<path d="M{60-gap/2},{y-5} L{60-gap/2},{y+5} M{60+gap/2},{y-5} L{60+gap/2},{y+5}" stroke="{ACC}" stroke-width="1.6"/>')
    body += txt(60, 112, 'space < 0.5 mm' if g == 0 else 'space > 0.5 mm', 8, ACC)
    return panel(body, code, 120, 116, head='seen from LABIAL', cap='no diastema' if g == 0 else 'diastema')


# ======================================= CANINE / PREMOLAR ROOTS =================================

def lc_root_number(code):
    g = int(code)
    cr = closed_path([(58, 6), (68, 18), (75, 36), (74, 52), (60, 56), (44, 52), (42, 36), (48, 18)])
    if g == 1:
        roots = root_shape('M44,52 C44,80 50,104 58,122 C66,104 74,80 74,52 Z')
        roots += f'<path d="M59,62 C59,80 59,96 58,112" stroke="#9C8C78" stroke-width="1" fill="none"/>'
    else:
        roots = (root_shape('M44,52 C44,78 46,102 50,120 C54,112 56,100 57,88 C59,100 62,110 68,118 C72,100 74,78 74,52 Z', True))
        roots += hl_line('M50,120 C54,112 56,100 57,88 C59,100 62,110 68,118', 2.2)
    body = roots + crown(cr) + outline_again(cr)
    cap = 'one root' if g == 1 else 'two roots (B and L)'
    return panel(body, code, 120, 126, head='seen from MESIAL', left='B', right='L', cap=cap)


def _premolar_mesial(s=0.78, dx=13, dy=4):
    pts = scaled(UPM_PTS, s, dx, dy)
    d = closed_path(pts)
    return crown(d) + relief(d, cusps=[(dx + 35 * s, dy + 22 * s, 14), (dx + 85 * s, dy + 26 * s, 11)], rim=False) + outline_again(d)


def up_root_number(code):
    g = int(code)
    top = 64
    if g == 1:
        r = root_shape(f'M30,{top} C30,92 44,116 58,124 C72,116 88,92 88,{top} Z')
        r += f'<path d="M59,{top+6} C59,90 59,104 58,118" stroke="#9C8C78" stroke-width="1.2" fill="none"/>'
    elif g == 2:
        r = root_shape(f'M30,{top} C30,92 36,112 42,124 C48,116 54,104 58,94 C62,104 68,116 76,124 C84,110 88,92 88,{top} Z', True)
        r += hl_line('M42,124 C48,116 54,104 58,94 C62,104 68,116 76,124', 2.2)
    else:
        r = root_shape(f'M30,{top} C30,96 34,114 37,124 C40,116 42,106 43,98 C45,108 47,116 50,124 C53,114 55,104 58,94 '
                       f'C62,104 68,116 76,124 C84,110 88,92 88,{top} Z', True)
        r += hl_line('M37,124 C40,116 42,106 43,98 C45,108 47,116 50,124 C53,114 55,104 58,94 C62,104 68,116 76,124', 2.2)
    body = r + _premolar_mesial()
    cap = ['', 'one root', 'two roots (B + L)', 'three roots (2 B + 1 L)'][g]
    return panel(body, code, 120, 128, head='seen from MESIAL', left='B', right='L', cap=cap)


LP1_PTS = [(30, 60), (26, 42), (32, 24), (42, 10), (50, 14), (58, 26), (66, 34), (76, 38), (84, 46), (84, 58), (60, 64)]


def tomes_root(code):
    g = int(code)
    cr = closed_path(LP1_PTS)
    top = 58
    if g < 5:
        r = root_shape(f'M30,{top} C30,88 42,112 56,124 C70,112 84,86 84,{top} Z')
        if g:
            depth = [0, 0.8, 1.6, 2.6, 2.6][g]
            y1 = [0, 82, 90, 104, 104][g]
            r += (f'<path d="M62,{top+6} L62,{y1}" stroke="{ACC}" stroke-width="{2+depth*2}" stroke-opacity="0.35" stroke-linecap="round"/>'
                  f'<path d="M62,{top+6} L62,{y1}" stroke="{GARNET_DARK}" stroke-width="{0.8+depth*0.5}" stroke-linecap="round"/>')
            if g == 4:
                r += f'<path d="M48,{top+8} L48,96" stroke="{ACC}" stroke-width="1.6" stroke-dasharray="3 2"/>'
    else:
        r = root_shape(f'M30,{top} C30,90 38,112 48,124 C54,112 58,100 62,90 C64,100 68,108 72,114 C80,98 84,80 84,{top} Z', True)
        r += hl_line('M48,124 C54,112 58,100 62,90 C64,100 68,108 72,114', 2.2)
    body = r + crown(cr) + relief(cr, cusps=[(42, 22, 14), (78, 44, 8)], rim=False) + outline_again(cr)
    cap = ['no groove', 'slight V groove', 'deeper V groove', 'deep groove, ≥ ⅓ of root', 'mesial + distal grooves',
           'two roots'][g]
    return panel(body, code, 120, 128, head='seen from MESIAL', left='B', right='L', cap=cap)


# ======================================= MOLAR ROOTS ============================================

UMB_PTS = [(14, 62), (12, 44), (18, 28), (30, 16), (44, 14), (56, 24), (60, 30), (66, 22), (78, 14), (92, 16),
           (104, 28), (108, 44), (106, 62), (60, 66)]
LMB2_PTS = [(14, 60), (12, 42), (18, 26), (30, 16), (42, 16), (50, 24), (56, 30), (62, 24), (74, 16), (88, 18),
            (100, 28), (106, 44), (104, 60), (60, 64)]


def _molar_side(pts):
    d = closed_path(pts)
    return crown(d) + relief(d, cusps=[(32, 26, 20), (86, 26, 20)], rim=False) + fissure([(58, 28), (59, 40), (60, 50)]) + outline_again(d)


def um_root_number(code):
    g = int(code)
    t = 60
    if g == 1:
        r = root_shape(f'M18,{t} C18,90 40,118 60,124 C80,118 104,90 104,{t} Z')
        r += (f'<path d="M44,{t+8} C46,90 50,104 54,116 M76,{t+8} C74,90 70,104 66,116" stroke="#9C8C78" stroke-width="1" fill="none"/>')
    elif g == 2:
        r = root_shape(f'M18,{t} C18,92 22,112 28,122 C34,112 40,100 46,90 C50,104 62,118 78,124 C96,108 104,90 104,{t} Z', True)
        r += hl_line('M28,122 C34,112 40,100 46,90 C50,104 62,118 78,124', 2.2)
        r += f'<path d="M80,{t+8} C80,90 79,104 78,116" stroke="#9C8C78" stroke-width="1" fill="none"/>'
    else:
        r = (f'<path d="M46,{t} C46,96 54,118 62,126 C70,118 76,96 76,{t} Z" fill="{ROOT}" stroke="{ACC}" stroke-width="1.4" stroke-dasharray="3 2"/>'
             + root_shape(f'M18,{t} C18,92 22,112 26,122 C32,110 38,96 42,{t+8} Z', True)
             + root_shape(f'M80,{t+8} C84,96 88,110 94,120 C100,106 104,90 104,{t} Z', True)
             + txt(61, 110, 'P', 7, ACC))
    body = r + _molar_side(UMB_PTS)
    cap = ['', 'one root', 'two roots', 'three roots'][g]
    return panel(body, code, 122, 128, head='seen from BUCCAL', left='M', right='D', cap=cap)


def lm_root_number(code):
    g = int(code)
    t = 58
    if g == 1:
        r = root_shape(f'M16,{t} C16,92 34,118 56,124 C78,120 102,94 102,{t} Z', True)
        r += f'<path d="M58,{t+6} C58,84 58,100 57,116" stroke="#9C8C78" stroke-width="1.1" fill="none"/>'
        cap = 'one root (fused, C-shaped)'
    else:
        r = root_shape(f'M16,{t} C16,92 22,114 32,124 C38,110 42,96 50,82 C60,82 66,96 74,122 C90,112 102,92 102,{t} Z', True)
        r += hl_line('M32,124 C38,110 42,96 50,82 C60,82 66,96 74,122', 2.2)
        cap = 'two roots (M + D)'
    body = r + _molar_side(LMB2_PTS)
    return panel(body, code, 122, 128, head='seen from BUCCAL', left='M', right='D', cap=cap)


def three_rooted_lm(code):
    g = int(code)
    t = 58
    if g == 1:
        r = root_shape(f'M16,{t} C16,92 34,118 56,124 C78,120 102,94 102,{t} Z')
    else:
        r = root_shape(f'M16,{t} C16,92 22,114 32,124 C38,110 42,96 50,82 C60,82 66,96 74,122 C90,112 102,92 102,{t} Z')
        if g == 3:
            r += root_shape(f'M80,{t+4} C78,82 82,100 90,110 C96,98 98,80 96,{t+2} Z', True)
            r += txt(90, 120, 'DL', 7, ACC)
    body = r + _molar_side(LMB2_PTS)
    cap = ['', 'one root', 'two roots (M + D)', 'extra distolingual root'][g]
    return panel(body, code, 122, 128, head='seen from LINGUAL', left='M', right='D', cap=cap)


# ======================================= UPPER MOLAR CROWNS =====================================

META = {'0': (0, 'absent'), '1': (0, 'ridge, no free apex'), '2': (0.18, 'faint cuspule, free apex'),
        '3': (0.4, 'weak cusp'), '3.5': (0.58, 'between 3 and 4'), '4': (0.76, 'large cusp'),
        '5': (1.0, 'pronounced (= large UM1 hypocone)')}


def metacone(code):
    me, cap = META[code]
    body = (D.ghost_um() if code != '5' else '') + um_draw(me=me, hl='me' if me > 0 else None)
    if code == '1':
        body += band([(62, 20), (68, 30), (72, 42)], [2, 3.5, 2])
    return svg(body + txt(62, 120, cap, 7.5, '#3D2B2E'), code, 124, 138)


HYPO_CAP = {'0': 'absent (three cusps)', '1': 'outline only', '2': 'small conical cuspule', '3': 'reduced, ovate, free apex',
            '3.5': 'reduced but moderate', '4': 'well developed', '5': 'pronounced (≥ trigon cusps)'}


def hypocone(code):
    hy = {'0': 0, '1': 0, '2': 0.2, '3': 0.4, '3.5': 0.6, '4': 0.8, '5': 1.0}[code]
    body = (D.ghost_um() if code != '5' else '') + um_draw(hy=hy, hl='hy' if hy > 0 else None)
    if code == '1':
        body += band([(70, 66), (76, 78), (80, 90)], [2, 3.5, 2])
    return svg(body + txt(62, 120, HYPO_CAP[code], 7.5, '#3D2B2E'), code, 124, 138)


def bifurcated_hypocone(code):
    body = um_draw(hy=1.0, hl='hy')
    if code == '1':
        body += fissure([(78, 70), (86, 86), (92, 102)], 1.4) + hl_line('M78,70 C82,78 88,92 92,102', 2.4)
    cap = 'one hypocone' if code == '0' else 'hypocone split in two'
    return svg(body + txt(62, 120, cap, 7.5, '#3D2B2E'), code, 124, 138)


def cusp5_um(code):
    g = int(code)
    c5 = [0, 0.15, 0.35, 0.55, 0.78, 1.0][g]
    body = um_draw(c5=c5, hl='c5' if g else None)
    cap = ['one distal groove only', 'slight conule', 'trace conule', 'small cuspule', 'small cusp', 'medium cusp'][g]
    return svg(body + txt(64, 120, cap, 7.5, '#3D2B2E'), code, 128, 138)


TUB_POS = {'protoconule': (21, 74), 'mesial_accessory_tubercle': (19, 57), 'mesial_paracone_tubercle': (21, 40)}


def marginal_tubercle(which):
    def draw(code):
        body = um_draw()
        for k, (x, y) in TUB_POS.items():
            if k == which and code == '1':
                body += mound(x + 3, y, 4.5, 5.5, groove=True)
            elif k == which:
                body += f'<circle cx="{x+3}" cy="{y}" r="5" fill="none" stroke="{ACC}" stroke-width="1" stroke-dasharray="2 2"/>'
        cap = 'absent' if code == '0' else 'present'
        return svg(body + txt(62, 120, cap, 7.5, '#3D2B2E'), code, 124, 138)
    return draw


def _um_small(s, dx, dy, **kw):
    return f'<g transform="translate({dx},{dy}) scale({s})">{um_draw(labels=False, **kw)}</g>'


def prm_m3(code):
    g = int(code)
    body = _um_small(0.5, 4, 8) + txt(32, 72, 'M2', 7.5, MUTE)
    if g == 0:
        body += _um_small(0.42, 64, 12, hy=0.6)
    elif g == 1:
        body += _um_small(0.27, 72, 20, hy=0)
    elif g == 2:
        d = closed_path([(84, 24), (92, 28), (95, 36), (91, 44), (83, 45), (76, 40), (76, 31)])
        body += crown(d) + relief(d, cusps=[(85, 34, 8)], rim=False) + outline_again(d).replace(INK, ACC)
    else:
        d = closed_path(scaled(D.um_geom()[0], 0.42, 64, 12))
        body += path(d, 'none', ACC, 1.3, 'stroke-dasharray="3 3"') + txt(88, 40, 'absent', 8, ACC)
    body += txt(88, 72, 'M3', 7.5, INK)
    cap = ['present, normal', 'reduced (~½ size)', 'peg-shaped (one cusp)', 'congenitally absent'][g]
    return panel(body, code, 120, 76, head='seen from OCCLUSAL', top='BUCCAL', bottom='LINGUAL', left='M', right='D', cap=cap)


# ======================================= PREMOLAR CROWNS ========================================

def premolar_accessory_cusps(code):
    g = int(code)
    sides = {0: (), 1: ('m',), 2: ('d',), 3: ('m', 'd')}[g]
    r = 5
    sul_l, sul_r = (30 + r if 'm' in sides else 30), (90 - r if 'd' in sides else 90)
    extra = ''
    for side, cx, s_ in (('m', 25 + r * 0.6, 1), ('d', 95 - r * 0.6, -1)):
        if side not in sides:
            continue
        ex = cx + s_ * (r + 2)
        extra += fissure([(ex, 55), (ex - s_ * 2, 55 - r - 1), (cx - s_ * 1, 55 - r - 3)], 0.9)
        extra += fissure([(ex, 55), (ex - s_ * 2, 55 + r + 1), (cx - s_ * 1, 55 + r + 3)], 0.9)
        extra += mound(cx, 55, r * 0.75, r, apex=True, groove=False)
    body = up_base2(extra, sulcus=[(sul_l, 55), (44, 57), (60, 56), (76, 57), (sul_r, 55)], ends=not sides)
    cap = ['absent', 'mesial accessory cusp', 'distal accessory cusp', 'mesial + distal'][g]
    return panel(body, code, 120, 104, head='seen from OCCLUSAL', top='BUCCAL', bottom='LINGUAL', left='M', right='D', cap=cap)


PAR_GRADES = ['0', 'T', '1', '2', '3', '4']


def premolar_ridge(locus):
    x = 42 if locus == 'mesial' else 78

    def draw(code):
        extra = ''
        if code != '0':
            if code == 'T':
                extra = band([(x + (2 if x < 60 else -2), 20), (x, 30), (x - (1 if x < 60 else -1), 38)], [2.6, 2.2, 1.2])
            else:
                w = {'1': 1.6, '2': 2.6, '3': 3.8, '4': 5.2}[code]
                extra = band([(x + (3 if x < 60 else -3), 18), (x + (1 if x < 60 else -1), 34), (x, 52)], [w, w, w * 0.7])
        body = up_base2(extra)
        cap = {'0': 'no ridge', 'T': 'truncated (does not reach sulcus)', '1': 'trace', '2': 'small, thin',
               '3': 'medium, moderately thick', '4': 'pronounced, thick'}[code]
        return panel(body, code, 120, 104, head='seen from OCCLUSAL', top='BUCCAL', bottom='LINGUAL', left='M', right='D', cap=cap)
    return draw


# ======================================= LOWER MOLAR CROWNS =====================================

def deflecting_wrinkle(code):
    g = int(code)
    body = lm_draw()
    if g == 0:
        body += band([(32, 96), (35, 80), (40, 66), (46, 58)], [3, 2.6, 2, 1.4])
    elif g == 1:
        body += band([(32, 96), (34, 86), (37, 78), (41, 70), (46, 60)], [3.4, 3, 1.2, 3, 1.6])
    elif g == 2:
        body += band([(32, 96), (35, 80), (44, 68), (52, 64)], [4, 3.6, 3, 1.6])
    else:
        body += band([(32, 96), (35, 80), (44, 67), (54, 60), (61, 52)], [4.4, 4, 3.6, 3, 2])
    cap = ['straight ridge', 'straight, constricted', 'deflected, no contact', 'deflected, touches cusp 3'][g]
    return svg(body + txt(62, 120, cap, 7.5, '#3D2B2E'), code, 124, 138)


def lm_axis_row(rot):
    out = ''
    centres = [(30, 40), (68, 40), (106, 40)]
    for i, (cx, cy) in enumerate(centres):
        a = rot if i == 2 else 0
        out += (f'<g transform="rotate({a} {cx} {cy}) translate({cx-18},{cy-17}) scale(0.3)">'
                f'{lm_draw(hld=0.9 if i < 2 else 0.6, labels=False)}</g>')
    out += f'<path d="M12,40 L128,40" stroke="{MUTE}" stroke-width="1" stroke-dasharray="3 2"/>'
    if rot:
        import math
        a = math.radians(rot)
        x1, y1 = 106 - 22 * math.cos(a), 40 - 22 * math.sin(a)
        x2, y2 = 106 + 22 * math.cos(a), 40 + 22 * math.sin(a)
        out += f'<path d="M{x1:.1f},{y1:.1f} L{x2:.1f},{y2:.1f}" stroke="{ACC}" stroke-width="1.8"/>'
        out += txt(106, 14, '≥ 10°', 8, ACC)
    for i, lab in enumerate(['M1', 'M2', 'M3']):
        out += txt(centres[i][0], 76, lab, 7.5, MUTE if i < 2 else INK)
    return out


def torsomolar_angle(code):
    body = lm_axis_row(0 if code == '0' else 16)
    cap = 'M3 in line (< 10°)' if code == '0' else 'M3 rotated ≥ 10°'
    return panel(body, code, 136, 80, head='seen from OCCLUSAL', top='BUCCAL', bottom='LINGUAL', left='M', right='D', cap=cap)


# ======================================= SKELETAL TRAITS ========================================

def palatine_torus(code):
    g = int(code)
    arch = ('M20,98 C14,64 22,30 44,16 C52,11 68,11 76,16 C98,30 106,64 100,98 L88,98 C92,68 86,42 72,30 '
            'C66,26 54,26 48,30 C34,42 28,68 32,98 Z')
    body = path(arch, '#F1E8DC', INK, 1.6)
    for i in range(7):
        t = i / 6
        for sx in (-1, 1):
            x = 60 + sx * (18 + 22 * t ** 0.8)
            y = 22 + 70 * t
            body += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="4.2" fill="{ENAMEL}" stroke="{MUTE}" stroke-width="0.8"/>'
    body += f'<path d="M60,30 L60,98" stroke="{MUTE}" stroke-width="0.8" stroke-dasharray="2 2"/>'
    if g:
        rx, ry, cy = [0, 3, 5, 8, 11][g], [0, 12, 18, 26, 32][g], [0, 74, 70, 64, 62][g]
        body += (f'<ellipse cx="60" cy="{cy}" rx="{rx}" ry="{ry}" fill="{ACCF}" stroke="{ACC}" stroke-width="1.4"/>'
                 f'<ellipse cx="59" cy="{cy-ry*0.3:.1f}" rx="{rx*0.4:.1f}" ry="{ry*0.5:.1f}" fill="#FCF3F4" fill-opacity="0.8"/>')
    # cross-section of the palate under the arch
    h = [0, 2, 5, 9, 14][g]
    body += (f'<path d="M24,128 C40,112 52,110 {60-rx_(g)},110 C{58-rx_(g)*0.4},{110-h} {62+rx_(g)*0.4},{110-h} {60+rx_(g)},110 '
             f'C68,110 80,112 96,128" fill="none" stroke="{INK}" stroke-width="1.6"/>')
    if g:
        body += (f'<path d="M{60-rx_(g)},110 C{58-rx_(g)*0.4},{110-h} {62+rx_(g)*0.4},{110-h} {60+rx_(g)},110 Z" '
                 f'fill="{ACCF}" stroke="{ACC}" stroke-width="1.4"/>')
    body += txt(60, 140, 'cross-section', 7, MUTE)
    cap = ['absent', 'small, 1–2 mm high', 'moderate, 2–5 mm', 'marked, 5–10 mm', 'very marked, > 10 mm'][g]
    return panel(body, code, 120, 142, head='palate seen from BELOW', top='ANTERIOR', cap=cap)


def rx_(g):
    return [0, 4, 6, 9, 12][g]


def mandibular_torus(code):
    g = int(code)
    outer = ('M10,120 C8,80 16,42 34,22 C44,12 54,9 60,9 C66,9 76,12 86,22 C104,42 112,80 110,120 '
             'L94,120 C94,86 88,56 76,40 C70,32 64,30 60,30 C56,30 50,32 44,40 C32,56 26,86 26,120 Z')
    body = path(outer, '#F1E8DC', INK, 1.6)
    teeth = []
    for i in range(8):
        t = i / 7
        for sx in (-1, 1):
            x = 60 + sx * (9 + 33 * t ** 0.75)
            y = 18 + 92 * t ** 1.15
            teeth.append((x, y))
            body += f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{3.2 + 2.6*t:.1f}" fill="{ENAMEL}" stroke="{MUTE}" stroke-width="0.8"/>'
    body += txt(60 - 30, 34, 'C', 6.5, MUTE) + txt(60 - 34, 92, 'M1', 6.5, MUTE) + txt(60 - 38, 116, 'M2', 6.5, MUTE)
    # lobes on the lingual (inner) surface
    spec = {1: [(0.28, 3, 6)], 2: [(0.26, 4, 7), (0.38, 3.5, 6)], 3: [(0.26, 5, 8), (0.4, 5, 9), (0.56, 4.5, 8)],
            4: [(0.24, 6, 9), (0.38, 6, 10), (0.54, 6, 10), (0.72, 5.5, 10)]}.get(g, [])
    for t, rx, ry in spec:
        for sx in (-1, 1):
            x = 60 + sx * (9 + 33 * t ** 0.75 - 9 - rx * 0.3)
            y = 18 + 92 * t ** 1.15 + 6
            body += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{rx}" ry="{ry}" fill="{ACCF}" stroke="{ACC}" stroke-width="1.3"/>'
    cap = ['absent (palpate)', 'small, below C–P1', 'moderate, may be 2 lobes', 'marked, C to M1', 'very marked, C to M2'][g]
    return panel(body, code, 120, 124, head='mandible seen from ABOVE', top='ANTERIOR', cap=cap)


def rocker_jaw(code):
    g = int(code)
    k = [0, 6, 13][g]                 # how much the ends of the lower border rise
    base = 104

    def low(x):                      # lower border: lowest at the middle of the body when convex
        t = (x - 62) / 50
        return base - k * t * t + (0 if k else 2 * t * t)

    xs = list(range(12, 113, 10))
    border = ' '.join(f'L{x},{low(x):.1f}' for x in xs)
    d = (f'M12,{low(12)-14:.1f} C10,{low(12)-6:.1f} 10,{low(12)-1:.1f} 12,{low(12):.1f} {border} '
         f'C114,{low(112)-8:.1f} 112,{low(112)-26:.1f} 108,{low(112)-46:.1f} '
         f'C106,{low(112)-56:.1f} 106,{low(112)-66:.1f} 110,{low(112)-74:.1f} '   # condyle
         f'C104,{low(112)-76:.1f} 100,{low(112)-70:.1f} 98,{low(112)-62:.1f} '      # sigmoid notch
         f'C96,{low(112)-68:.1f} 92,{low(112)-74:.1f} 86,{low(112)-80:.1f} '        # coronoid
         f'C88,{low(112)-62:.1f} 88,{low(112)-48:.1f} 82,{low(112)-38:.1f} '
         f'C64,{low(62)-34:.1f} 36,{low(36)-32:.1f} 18,{low(12)-26:.1f} Z')
    body = (f'<path d="M4,{base} L120,{base}" stroke="{MUTE}" stroke-width="1.4"/>'
            + path(d, '#F1E8DC', INK, 1.6)
            + txt(22, base - 36, 'chin', 6.5, MUTE) + txt(104, base - 14, 'angle', 6.5, MUTE))
    if g:
        body += (f'<path d="M14,{low(12)+2:.1f} L14,{base:.1f} M110,{low(112)+2:.1f} L110,{base:.1f}" stroke="{ACC}" '
                 f'stroke-width="1" stroke-dasharray="2 2"/>'
                 f'<path d="M44,{base+10} q18,9 36,0" fill="none" stroke="{ACC}" stroke-width="1.6"/>'
                 f'<path d="M44,{base+10} l5,-2 M44,{base+10} l3,4 M80,{base+10} l-5,-2 M80,{base+10} l-3,4" stroke="{ACC}" stroke-width="1.6"/>')
        body += hl_line(f'M12,{low(12):.1f} {border}', 2.4)
    cap = ['stable on a flat surface', 'near rocker (rocks ≈1 s)', 'rocker (rocks > 1 s)'][g]
    return panel(body, code, 124, 124, head='mandible seen from the SIDE', cap=cap)


# ======================================= CATALOGUE ==============================================
# Each trait: grades as (grade, definition). 'codes' maps a grade to the integer code the app exports
# when the grade is not a plain integer. 'irish2020' = presence range of Irish et al. 2020, Table 3.

def G(*pairs):
    return [(g, d) for g, d in pairs]


SI = 'Scott & Irish 2017'
TRAITS = [
    # ---------------------------------------------------------------- incisors
    dict(id='winging', name='Winging', group='Incisors', teeth='UI1', key='UI1', view='incisal view of both UI1',
         source=f'Turner et al. 1991; {SI} ch. 1', draw=D.winging, orient=None,
         grades=G(('1A', 'Bilateral winging, both incisors rotated mesiolingually, angle > 20°.'),
                  ('1B', 'Bilateral winging, angle < 20°.'),
                  ('2', 'Unilateral winging: only one incisor rotated.'),
                  ('3', 'Straight: both incisors along the arch line.'),
                  ('4', 'Counter-winging: one or both incisors rotated distolingually.')),
         codes={'1A': 1, '1B': 2, '2': 3, '3': 4, '4': 5}, irish2020='1A–1B', book_breakpoint='Bilateral (1A, 1B).',
         note='Scott & Irish (2017) also propose a scale from the angle between the incisors (0 ≥ 180°, 1 160–180°, 2 135–159°, 3 < 135°). DTR records the Turner scale used in published tables.'),
    dict(id='labial_convexity', name='Labial convexity', group='Incisors', teeth='UI1', key='UI1', view='incisal view',
         source=f'Nichol et al. 1984; {SI} ch. 2', draw=labial_convexity, orient='own',
         grades=G(('0', 'Labial surface flat.'), ('1', 'Trace convexity.'), ('2', 'Weak convexity.'),
                  ('3', 'Moderate convexity.'), ('4', 'Pronounced convexity.'),
                  ('5', 'Very pronounced convexity, as in earlier hominins (not on the plaque).')),
         irish2020='2–4', book_breakpoint='Not stated; Irish 2020 uses 2–4.'),
    dict(id='shoveling', name='Shoveling', group='Incisors', teeth='UI1, UI2', key='UI1', view='lingual + incisal view',
         source=f'Scott 1973; {SI} ch. 4', draw=lambda c: D.shoveling(int(c)), orient='lingual+incisal',
         grades=G(('0', 'Absent: lingual surface essentially flat (the plaque shows very slight ridges).'),
                  ('1', 'Trace: mesial and distal ridges visible but slight.'),
                  ('2', 'Low moderate: ridges more pronounced, reaching further toward the cingulum.'),
                  ('3', 'High moderate: ridges almost meet at the cingulum.'),
                  ('4', 'Low pronounced: well-developed ridges converging at the cingulum.'),
                  ('5', 'Medium pronounced: stronger ridges that meet at the cingulum.'),
                  ('6', 'High pronounced: strong ridges meeting at the cingulum, almost folding over.'),
                  ('7', 'Extreme: beyond grade 6; on UI2, barrel-shaped (ridges meet near the incisal edge).')),
         irish2020='3–6', book_breakpoint='2+ or 3+. Do not score when a quarter to a third of the crown is worn.'),
    dict(id='double_shoveling', name='Double shoveling', group='Incisors', teeth='UI1, UI2', key='UI1', view='labial view',
         source=f'Turner et al. 1991; {SI} ch. 5', draw=lambda c: D.double_shoveling(int(c)), orient='labial+incisal',
         grades=G(('0', 'Absent: labial surface smooth.'), ('1', 'Faint ridging, clearer on the mesial side.'),
                  ('2', 'Trace: a little more distinct than 1.'), ('3', 'Slight: ridges can be felt with a finger.'),
                  ('4', 'Moderate: ridges along at least half of the crown height.'),
                  ('5', 'Pronounced: ridges from the incisal edge to the cervical line.'),
                  ('6', 'Very pronounced mesial and distal labial ridges.')),
         irish2020='2–6', book_breakpoint='2+.'),
    dict(id='interruption_groove', name='Interruption groove', group='Incisors', teeth='UI1, UI2', key='UI2', view='lingual view',
         source=f'Turner 1967; {SI} ch. 6', draw=D.interruption_groove, orient='lingual',
         grades=G(('0', 'No groove on the lingual marginal ridges or the cingulum.'),
                  ('M', 'Groove crosses the mesiolingual marginal ridge.'),
                  ('D', 'Groove crosses the distolingual marginal ridge.'),
                  ('MD', 'Grooves on both marginal ridges.'),
                  ('Med', 'Groove on the middle of the cingulum, sometimes running onto the root.')),
         codes={'M': 1, 'D': 2, 'MD': 3, 'Med': 4}, irish2020='any groove', book_breakpoint='Any groove = present.'),
    dict(id='tuberculum_dentale', name='Tuberculum dentale', group='Incisors', teeth='UI1, UI2', key='UI2', view='lingual view',
         source=f'Turner et al. 1991; {SI} ch. 7', draw=tuberculum_dentale, orient='lingual',
         grades=G(('0', 'No ridges on the cingulum.'), ('1', 'One slight ridge.'),
                  ('2', 'Two slight ridges, or one moderate ridge.'),
                  ('3', 'One moderate and one slight ridge, or one pronounced ridge.'),
                  ('4', 'Two moderate ridges, or one slight and one pronounced.'),
                  ('5', 'One moderate and one pronounced ridge.'),
                  ('6', 'Two pronounced ridges, or three slight or moderate ridges.')),
         irish2020='2–6', book_breakpoint='2+.',
         note='The same scale is used on UI1 and UI2.'),
    dict(id='ui2_variants', name='Upper lateral incisor variants', group='Incisors', teeth='UI2', key='UI2', view='lingual view',
         source=f'{SI} ch. 23', draw=ui2_variants, orient='own',
         grades=G(('0', 'Normal form and size.'), ('1', 'Normal form but small: less than half the mesiodistal width of UI1.'),
                  ('2', 'Congenitally absent.'), ('3', 'Peg-shaped: conical, usually without other features.'),
                  ('4', 'Talon cusp: like a tuberculum dentale but far larger.'),
                  ('5', 'Triform: large lingual structure from the cingulum to the incisal edge.'),
                  ('6', 'Unusual form that fits none of the above.')),
         irish2020='1 or 3 (reduced or peg)', book_breakpoint='Not ranked: report all variants together or each one.'),
    dict(id='midline_diastema', name='Midline diastema', group='Incisors', teeth='UI1', key='UI1', view='labial view',
         source=f'Lavelle 1970; {SI} ch. 26', draw=midline_diastema, orient='own',
         grades=G(('0', 'No diastema: space between the UI1s under 0.5 mm.'),
                  ('1', 'Diastema: space of 0.5 mm or more.')),
         irish2020='≥ 0.5 mm', book_breakpoint='Presence. Measure with needle-point calipers halfway between the neck and the incisal edge.'),
    # ---------------------------------------------------------------- canines
    dict(id='mesial_canine_ridge', name='Mesial canine ridge (Bushman canine)', group='Canines', teeth='UC', key='UC', view='lingual view',
         source=f'Morris 1975; {SI} ch. 8', draw=lambda c: D.mesial_canine_ridge(int(c)), orient='lingual',
         grades=G(('0', 'Mesial and distal lingual ridges the same size; neither joins the tuberculum dentale.'),
                  ('1', 'Mesial ridge larger than the distal one, weakly joined to the tuberculum dentale.'),
                  ('2', 'Mesial ridge larger, moderately joined to the tuberculum dentale.'),
                  ('3', 'Mesial ridge much larger and fully merged with the tuberculum dentale.')),
         irish2020='1–3', book_breakpoint='1+.'),
    dict(id='distal_accessory_ridge', name='Distal accessory ridge', group='Canines', teeth='UC, LC', key='UC', view='lingual view',
         source=f'Scott 1973, 1977; {SI} ch. 9', draw=lambda c: D.distal_accessory_ridge(int(c)), orient='lingual',
         grades=G(('0', 'Absent.'), ('1', 'Faint (only on unworn teeth; not on the UC plaque).'), ('2', 'Slight.'),
                  ('3', 'Moderate.'), ('4', 'Strong.'), ('5', 'Pronounced.')),
         irish2020='2–5', book_breakpoint='2+.'),
    dict(id='lc_root_number', name='Lower canine root number', group='Canines', teeth='LC', key='LC', view='mesial view',
         source=f'{SI} ch. 39', draw=lc_root_number, orient='own',
         grades=G(('1', 'One root, with or without grooves between the buccal and lingual cones.'),
                  ('2', 'Two roots: buccal and lingual cones separated for at least ¼ to ⅓ of the root length.')),
         irish2020='2', book_breakpoint='Any two distinct roots.'),
    # ---------------------------------------------------------------- premolars
    dict(id='premolar_ridge_mesial', name='Premolar accessory ridge, mesial', group='Premolars', teeth='UP1, UP2, LP1, LP2', key='UP2',
         view='occlusal view', source=f'Burnett et al. 2010; {SI} ch. 10', draw=premolar_ridge('mesial'), orient='own',
         grades=G(('0', 'No ridge on the mesial part of the buccal cusp.'),
                  ('T', 'Truncated ridge: does not run all the way from the buccal cusp to the sagittal sulcus.'),
                  ('1', 'Trace: slight continuous ridge to the sagittal sulcus.'), ('2', 'Small: thin continuous ridge.'),
                  ('3', 'Medium: moderately thick continuous ridge.'), ('4', 'Pronounced: thick continuous ridge.')),
         codes={'T': 1, '1': 2, '2': 3, '3': 4, '4': 5}, irish2020=None, book_breakpoint='2+.'),
    dict(id='premolar_ridge_distal', name='Premolar accessory ridge, distal', group='Premolars', teeth='UP1, UP2, LP1, LP2', key='UP2',
         view='occlusal view', source=f'Burnett et al. 2010; {SI} ch. 10', draw=premolar_ridge('distal'), orient='own',
         grades=G(('0', 'No ridge on the distal part of the buccal cusp.'),
                  ('T', 'Truncated ridge: does not run all the way from the buccal cusp to the sagittal sulcus.'),
                  ('1', 'Trace: slight continuous ridge to the sagittal sulcus.'), ('2', 'Small: thin continuous ridge.'),
                  ('3', 'Medium: moderately thick continuous ridge.'), ('4', 'Pronounced: thick continuous ridge.')),
         codes={'T': 1, '1': 2, '2': 3, '3': 4, '4': 5}, irish2020=None, book_breakpoint='2+.'),
    dict(id='premolar_accessory_cusps', name='Premolar accessory cusps', group='Premolars', teeth='UP1, UP2', key='UP1', view='occlusal view',
         source=f'Turner 1967; {SI} ch. 11', draw=premolar_accessory_cusps, orient='own',
         grades=G(('0', 'No accessory cusp.'),
                  ('1', 'Well-defined mesial accessory cusp with a cusp tip you can feel.'),
                  ('2', 'Well-defined distal accessory cusp.'),
                  ('3', 'Both mesial and distal accessory cusps.')),
         irish2020=None, book_breakpoint='Any accessory cusp. It must be set off from both main cusps by grooves.'),
    dict(id='distosagittal_ridge', name='Distosagittal ridge (Uto-Aztecan premolar)', group='Premolars', teeth='UP1', key='UP1',
         view='occlusal view', source=f'Morris et al. 1978; {SI} ch. 12', draw=lambda c: D.distosagittal_ridge(int(c)), orient='occ',
         grades=G(('0', 'Absent.'),
                  ('1', 'Present: buccal cusp strongly rotated distally, with a ridge from the buccal cusp to the distal margin and a pit or sulcus beside it.')),
         irish2020=None, book_breakpoint='Presence.'),
    dict(id='odontome', name='Odontome', group='Premolars', teeth='UP1, UP2, LP1, LP2', key='—', view='occlusal view',
         source='Turner et al. 1991', draw=lambda c: D.odontome(int(c)), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Odontome present in the central sulcus.')),
         irish2020='present', book_breakpoint='Presence.'),
    dict(id='up_root_number', name='Upper premolar root number', group='Premolars', teeth='UP1, UP2', key='UP1', view='mesial view',
         source=f'Turner 1981; {SI} ch. 21', draw=up_root_number, orient='own',
         grades=G(('1', 'One root: grooves between the cones, no separation.'),
                  ('2', 'Two roots: buccal and lingual roots separated for ¼ to ⅓ of the root length.'),
                  ('3', 'Three roots: the buccal root split in two, plus one lingual root.')),
         irish2020='2+', book_breakpoint='Two or three roots.'),
    dict(id='lingual_cusp_variation', name='Lower premolar lingual cusps', group='Premolars', teeth='LP1, LP2', key='LP2', view='occlusal view',
         source=f'Scott 1973; {SI} ch. 27', draw=D.lingual_cusp_variation, orient=None,
         grades=G(('0', 'One lingual cusp (plaque grade 0).'), ('1', 'One lingual cusp (plaque grade 1).'),
                  ('2', 'Two lingual cusps (plaque 2): mesial cusp much larger.'), ('3', 'Two lingual cusps (plaque 3).'),
                  ('4', 'Two lingual cusps (plaque 4).'), ('5', 'Two lingual cusps (plaque 5): about equal.'),
                  ('6', 'Two lingual cusps (plaque 6).'), ('7', 'Two lingual cusps (plaque 7): distal cusp larger.'),
                  ('8', 'Three lingual cusps (plaque 8).'), ('9', 'Three lingual cusps (plaque 9).')),
         irish2020='2–9', book_breakpoint='Plaque grades 2–9 (two or three lingual cusps).',
         note='The book reports a simplified count: 1 = plaque 0–1, 2 = plaque 2–7, 3 = plaque 8–9. DTR records the plaque grade, and the Excel file gives the count.'),
    dict(id='tomes_root', name="Tomes' root", group='Premolars', teeth='LP1', key='LP1', view='mesial view',
         source=f'Turner et al. 1991; {SI} ch. 38', draw=tomes_root, orient='own',
         grades=G(('0', 'Slight or no groove on the mesial surface of the root.'), ('1', 'Slight V-shaped groove between the root cones.'),
                  ('2', 'Deeper V-shaped groove.'), ('3', 'Deep groove along at least a third of the root.'),
                  ('4', 'Deep grooves on both the mesial and the distal surfaces of the root.'),
                  ('5', 'Two roots: a large buccal root and a smaller mesiolingual root.')),
         irish2020='3–5', book_breakpoint='Only grade 5 is a true extra root; grades 1–3 are grooves.'),
    # ---------------------------------------------------------------- upper molars
    dict(id='metacone', name='Metacone', group='Upper molars', teeth='UM1, UM2, UM3', key='UM3', view='occlusal view',
         source=f'Turner et al. 1991; {SI} ch. 13', draw=metacone, orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'A ridge where the metacone would be, no free apex.'),
                  ('2', 'Faint cuspule with a free apex.'), ('3', 'Weak cusp.'),
                  ('3.5', 'Between grades 3 and 4.'), ('4', 'Large cusp.'),
                  ('5', 'Pronounced: as large as a big UM1 hypocone.')),
         codes={'3.5': 4, '4': 5, '5': 6}, irish2020=None, book_breakpoint='Not stated.'),
    dict(id='hypocone', name='Hypocone', group='Upper molars', teeth='UM1, UM2, UM3', key='UM2', view='occlusal view',
         source=f'Larsen 1978, Turner et al. 1991; {SI} ch. 14', draw=hypocone, orient='occ',
         grades=G(('0', 'No hypocone at all: a three-cusped tooth.'),
                  ('1', 'Only an outline on the distolingual side of the trigon.'),
                  ('2', 'Small conical cuspule with a free apex.'),
                  ('3', 'Reduced but normal ovate shape, with a free apex.'),
                  ('3.5', 'Reduced, but moderate rather than slight.'),
                  ('4', 'Well developed.'), ('5', 'Pronounced: as large as or larger than the trigon cusps.')),
         codes={'3.5': 4, '4': 5, '5': 6}, irish2020='3–5', book_breakpoint='To stay comparable with workers who follow Dahlberg, Scott & Turner (1997) report grades 0–1 (three-cusped UM2). Grades 2–6 of 0–6 can be used instead to estimate the frequency of four-cusped upper molars.',
         note='The book renumbers the plaque to whole numbers (3.5 → 4, 4 → 5, 5 → 6), which are the codes DTR records. DTR shows the plaque grade next to each code.'),
    dict(id='bifurcated_hypocone', name='Bifurcated hypocone', group='Upper molars', teeth='UM1, UM2, UM3', key='UM2', view='occlusal view',
         source=f'{SI} ch. 15', draw=bifurcated_hypocone, orient='occ',
         grades=G(('0', 'Hypocone not divided.'), ('1', 'A distinct groove splits the hypocone into two roughly equal parts.')),
         irish2020=None, book_breakpoint='Grade 1.'),
    dict(id='cusp5_um', name='Cusp 5 (metaconule)', group='Upper molars', teeth='UM1, UM2, UM3', key='UM1', view='occlusal view',
         source=f'Harris & Bailit 1980; {SI} ch. 16', draw=cusp5_um, orient='occ',
         grades=G(('0', 'Absent: only one vertical groove on the distal surface, between hypocone and metacone.'),
                  ('1', 'Slight conule.'), ('2', 'Trace conule.'),
                  ('3', 'Small cuspule.'), ('4', 'Small cusp.'), ('5', 'Medium cusp.')),
         irish2020='2–5', book_breakpoint='1+. Do not score worn teeth.'),
    dict(id='protoconule', name='Protoconule', group='Upper molars', teeth='UM1', key='UM1', view='occlusal view',
         source=f'Kanazawa et al. 1990; {SI} ch. 17', draw=marginal_tubercle('protoconule'), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Tubercle on the mesial marginal ridge, attached to the protocone.')),
         irish2020=None, book_breakpoint='Presence.'),
    dict(id='mesial_accessory_tubercle', name='Mesial accessory tubercle', group='Upper molars', teeth='UM1', key='UM1', view='occlusal view',
         source=f'Kanazawa et al. 1990; {SI} ch. 17', draw=marginal_tubercle('mesial_accessory_tubercle'), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Tubercle on the mesial marginal ridge, between the protoconule and the mesial paracone tubercle.')),
         irish2020=None, book_breakpoint='Presence.'),
    dict(id='mesial_paracone_tubercle', name='Mesial paracone tubercle', group='Upper molars', teeth='UM1', key='UM1', view='occlusal view',
         source=f'Kanazawa et al. 1990; {SI} ch. 17', draw=marginal_tubercle('mesial_paracone_tubercle'), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Tubercle on the mesial marginal ridge, attached to the paracone.')),
         irish2020=None, book_breakpoint='Presence.'),
    dict(id='carabelli', name="Carabelli's trait", group='Upper molars', teeth='UM1, UM2, UM3', key='UM1', view='lingual view',
         source=f'Dahlberg 1956; {SI} ch. 18', draw=lambda c: D.carabelli(int(c)), orient='lingual',
         grades=G(('0', 'No groove or pit on the lingual surface of the protocone.'),
                  ('1', 'A vertical groove with a slight bulge distal to it.'), ('2', 'A pit.'),
                  ('3', 'Slight, but more distinct than 1 and 2 (small Y-shaped depression).'),
                  ('4', 'Largest form without a free apex: Y or "bird-wing" shape.'),
                  ('5', 'Small tubercle with a free apex.'), ('6', 'Moderate tubercle with a free apex.'),
                  ('7', 'Pronounced tubercle with a free apex.')),
         irish2020='3–7', book_breakpoint='Some use 2+; Scott & Turner 1997 report 5–7.'),
    dict(id='parastyle', name='Parastyle', group='Upper molars', teeth='UM1, UM2, UM3', key='UM3', view='buccal view',
         source=f'Turner et al. 1991; {SI} ch. 19', draw=lambda c: D.parastyle(int(c)), orient='buccal',
         grades=G(('0', 'Buccal surfaces of the paracone and metacone smooth.'),
                  ('1', 'Small pit near the buccal groove.'), ('2', 'Small cusp, no free apex.'),
                  ('3', 'Medium cusp with a free apex.'), ('4', 'Large cusp with a free apex.'),
                  ('5', 'Very large cusp, may spread over both buccal cusps.'),
                  ('6', 'Peg-shaped crown fused to the root of UM2 or UM3 (paramolar tubercle).')),
         irish2020='3–5', book_breakpoint='2+.'),
    dict(id='enamel_extension', name='Enamel extension', group='Upper molars', teeth='UM, LM (buccal)', key='UM1', view='buccal view',
         source=f'Pedersen 1949, Turner et al. 1991; {SI} ch. 20', draw=lambda c: D.enamel_extension(int(c)), orient='buccal',
         grades=G(('0', 'Cervical enamel line straight.'), ('1', 'Enamel runs about 1 mm toward the root furcation.'),
                  ('2', 'About 2 mm.'), ('3', '4 mm or more.')),
         irish2020='1–3', book_breakpoint='2+. Enamel pearls are not part of this scale.'),
    dict(id='um_root_number', name='Upper molar root number', group='Upper molars', teeth='UM1, UM2, UM3', key='UM2', view='buccal view',
         source=f'{SI} ch. 22', draw=um_root_number, orient='own',
         grades=G(('1', 'One root: cones separated only by grooves.'),
                  ('2', 'Two roots: one root separate, the other two fused.'),
                  ('3', 'Three roots, each separate for at least ¼ to ⅓ of the root length.')),
         irish2020='3', book_breakpoint='Three-rooted UM2. Can be scored from the sockets if thin bone clearly separates three roots.'),
    dict(id='prm_m3', name='Pegged, reduced or missing third molar', group='Upper molars', teeth='UM3, LM3', key='UM3', view='occlusal view',
         source=f'{SI} ch. 24', draw=prm_m3, orient='own',
         grades=G(('0', 'Third molar present and normal.'), ('1', 'Reduced: about half the normal size, two or more cusps.'),
                  ('2', 'Peg-shaped: a single cusp.'), ('3', 'Congenitally absent.')),
         irish2020='3 (absent)', book_breakpoint='Record each form; often combined for comparisons. Score agenesis only in adults (20+).'),
    # ---------------------------------------------------------------- lower molars
    dict(id='anterior_fovea', name='Anterior fovea', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='occlusal view',
         source=f'Turner et al. 1991; {SI} ch. 28', draw=lambda c: D.anterior_fovea(int(c)), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Trace, with a slight mesial marginal ridge.'),
                  ('2', 'Essential ridges of the trigonid and the marginal ridge better developed.'),
                  ('3', 'Pronounced essential ridges and a well-developed marginal ridge: a distinct fovea.'),
                  ('4', 'Pronounced ridges enclosing a well-defined fovea.')),
         irish2020='2–4', book_breakpoint='3–4.'),
    dict(id='groove_pattern', name='Groove pattern', group='Lower molars', teeth='LM1, LM2, LM3', key='LM2', view='occlusal view',
         source=f'Gregory & Hellman 1926; {SI} ch. 30', draw=D.groove_pattern, orient='occ',
         grades=G(('X', 'Cusps 1 and 4 in contact.'), ('Y', 'Cusps 2 and 3 in contact.'),
                  ('+', 'Cusps 1, 2, 3 and 4 meet at one point.')),
         codes={'X': 1, 'Y': 2, '+': 3}, irish2020='Y', book_breakpoint='Frequency of Y on LM2.'),
    dict(id='cusp_number', name='Cusp number', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1, LM2', view='occlusal view',
         source='Turner et al. 1991', draw=D.cusp_number, orient='occ',
         grades=G(('4', 'Four cusps (no hypoconulid).'), ('5', 'Five cusps.'), ('6', 'Six cusps (cusp 6 present).')),
         irish2020='LM1 6; LM2 5–6', book_breakpoint='LM1 6 cusps; LM2 5 or more.'),
    dict(id='cusp5_lm', name='Cusp 5 (hypoconulid)', group='Lower molars', teeth='LM1, LM2, LM3', key='LM2', view='occlusal view',
         source=f'Turner et al. 1991; {SI} ch. 32', draw=lambda c: D.cusp5_lm(int(c)), orient='occ',
         grades=G(('0', 'Hypoconulid absent: four-cusped tooth.'), ('1', 'Trace expression.'), ('2', 'Slight.'),
                  ('3', 'Moderate.'), ('4', 'Strong.'), ('5', 'Pronounced.')),
         irish2020=None,
         book_breakpoint='1+: any hypoconulid, from very small to very large, makes the tooth five-cusped. '
                         'Scott & Turner (1997) report its absence instead (four-cusped LM1 and LM2), which stresses how far a group '
                         'has moved from the ancestral five-cusped lower molar (100% of LMs in hominoids and early hominins).',
         note='Also called cusp 5 (Gregory & Hellman) or hypoconulid (Osborn).'),
    dict(id='cusp6', name='Cusp 6 (entoconulid)', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='occlusal view',
         source=f'Turner et al. 1969; {SI} ch. 36', draw=lambda c: D.cusp6(int(c)), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Cusp 6 less than half the size of cusp 5.'), ('2', 'Cusp 6 about half of cusp 5.'),
                  ('3', 'Cusps 5 and 6 about equal.'), ('4', 'Cusp 6 slightly larger than cusp 5.'),
                  ('5', 'Cusp 6 much larger than cusp 5.')),
         irish2020=None, book_breakpoint='1+. Score only when cusp 5 is present.'),
    dict(id='cusp7', name='Cusp 7 (metaconulid)', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='occlusal view',
         source=f'Turner et al. 1970; {SI} ch. 37', draw=D.cusp7, orient='occ',
         grades=G(('0', 'No accessory cusp between cusps 2 and 4.'), ('1', 'Small wedge-shaped cusp between cusps 2 and 4.'),
                  ('1A', 'No wedge-shaped cusp, but a groove on the lingual surface of cusp 2.'),
                  ('2', 'Distinct but small cusp.'), ('3', 'Moderate cusp.'), ('4', 'Large cusp.')),
         codes={'1A': 2, '2': 3, '3': 4, '4': 5}, irish2020='2–4', book_breakpoint='1+, without 1A.'),
    dict(id='deflecting_wrinkle', name='Deflecting wrinkle', group='Lower molars', teeth='LM1', key='LM1', view='occlusal view',
         source=f'Turner et al. 1991; {SI} ch. 33', draw=deflecting_wrinkle, orient='occ',
         grades=G(('0', 'Essential ridge of the metaconid runs straight to the central fossa.'),
                  ('1', 'Straight ridge with a constriction at its midpoint.'),
                  ('2', 'Ridge bends at its midpoint toward the central fossa but does not touch the hypoconid.'),
                  ('3', 'Strong bend at the midpoint; the ridge touches the hypoconid.')),
         irish2020='2–3', book_breakpoint='2+.'),
    dict(id='distal_trigonid_crest', name='Distal trigonid crest', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='occlusal view',
         source=f'Hanihara 1961; {SI} ch. 34', draw=lambda c: D.distal_trigonid_crest(int(c)), orient='occ',
         grades=G(('0', 'Absent.'), ('1', 'Distal ridges of the protoconid and metaconid joined across the groove.')),
         irish2020='present', book_breakpoint='Presence.'),
    dict(id='mid_trigonid_crest', name='Mid-trigonid crest', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1, LM2', view='occlusal view',
         source=f'{SI} ch. 34', draw=D.mid_trigonid_crest, orient='occ',
         grades=G(('0', 'Absent.'), ('1A', 'Crest from the protoconid tip to the metaconid tip (first plaque form).'),
                  ('1B', 'Crest from the protoconid tip to the metaconid tip (second plaque form).')),
         codes={'1A': 1, '1B': 2}, irish2020=None, book_breakpoint='Presence.',
         note='The book gives no wording that separates 1A from 1B; compare with the plaque.'),
    dict(id='protostylid', name='Protostylid', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='buccal view',
         source=f'Dahlberg 1956; {SI} ch. 35', draw=lambda c: D.protostylid(int(c)), orient='buccal',
         grades=G(('0', 'No pit or positive expression on the buccal surface.'),
                  ('1', 'Buccal pit: a pit of varying size around the midpoint of the crown, in the protoconid–hypoconid interlobal groove.'),
                  ('2', 'A very slight swelling, with a groove running mesially from the buccal groove.'),
                  ('3', 'Slight positive expression on the mesiobuccal cusp.'), ('4', 'Moderate positive expression.'),
                  ('5', 'Strong positive expression.'), ('6', 'Pronounced positive expression.'),
                  ('7', 'The most distinctive form of protostylid, expressed as a tubercle.')),
         irish2020='3–6', book_breakpoint='Not stated.'),
    dict(id='lm_root_number', name='Lower molar root number', group='Lower molars', teeth='LM1, LM2, LM3', key='LM2', view='buccal view',
         source=f'Turner 1967; {SI} ch. 41', draw=lm_root_number, orient='own',
         grades=G(('1', 'One root: mesial and distal roots fused on the buccal or lingual side, or both (C-shaped).'),
                  ('2', 'Two roots, separate for at least ¼ to ⅓ of the root length.')),
         irish2020='2', book_breakpoint='Any fusion down to the apex counts as one-rooted.'),
    dict(id='three_rooted_lm', name='Three-rooted lower molar', group='Lower molars', teeth='LM1, LM2, LM3', key='LM1', view='lingual view',
         source=f'Turner 1971; {SI} ch. 40', draw=three_rooted_lm, orient='own',
         grades=G(('1', 'One root.'), ('2', 'Two roots, mesial and distal.'),
                  ('3', 'Three roots: an extra, smaller distolingual root.')),
         irish2020='3', book_breakpoint='Presence of the distolingual root. A distal root split halfway across does not count.'),
    dict(id='torsomolar_angle', name='Torsomolar angle', group='Lower molars', teeth='LM3', key='LM3', view='occlusal view',
         source=f'Neiberger 1978; {SI} ch. 42', draw=torsomolar_angle, orient='own',
         grades=G(('0', 'LM3 in line with LM1 and LM2 (rotated less than 10°).'),
                  ('1', 'LM3 rotated 10° or more, buccally or lingually.')),
         irish2020='present', book_breakpoint='Presence. Only fully erupted LM3s with complete roots; not with crowding or drift.'),
    # ---------------------------------------------------------------- jaws
    dict(id='palatine_torus', name='Palatine torus', group='Jaws', teeth='palate', key='—', view='inferior view of the palate',
         source=f'Turner et al. 1991; {SI} ch. 3', draw=palatine_torus, orient='own',
         grades=G(('0', 'Absent.'), ('1', 'Small: raised 1–2 mm.'), ('2', 'Moderate: 2–5 mm.'),
                  ('3', 'Marked: covers more of the palate, 5–10 mm.'), ('4', 'Very marked: over 10 mm high and broad.')),
         irish2020='2–3', book_breakpoint='Not stated.'),
    dict(id='mandibular_torus', name='Mandibular torus', group='Jaws', teeth='mandible', key='—', view='mandible from above',
         source=f'Turner et al. 1991; {SI} ch. 29', draw=mandibular_torus, orient='own',
         grades=G(('0', 'Absent (check by touch).'), ('1', 'Small: slight bump below LC and LP1.'),
                  ('2', 'Moderate: larger, sometimes two small lobes.'), ('3', 'Marked: from LC to LM1.'),
                  ('4', 'Very marked: from LC to LM2, lobes nearly joined.')),
         irish2020='2–3', book_breakpoint='2+. Do not confuse with pleated hyperostosis of the alveolar bone.'),
    dict(id='rocker_jaw', name='Rocker jaw', group='Jaws', teeth='mandible', key='—', view='mandible from the side',
         source=f'{SI} ch. 31', draw=rocker_jaw, orient='own',
         grades=G(('0', 'Stable on a flat surface.'), ('1', 'Near rocker: rocks for about a second when pushed.'),
                  ('2', 'Rocker: lower border so convex that it rocks for more than a second.')),
         irish2020='1–2', book_breakpoint='1+. Adults only.'),
]

GROUPS = ['Incisors', 'Canines', 'Premolars', 'Upper molars', 'Lower molars', 'Jaws']


def label_for(t, grade):
    c = t.get('codes', {}).get(grade)
    return f'{c} = {grade}' if c is not None else grade


def code_for(t, grade):
    c = t.get('codes', {}).get(grade)
    return str(c) if c is not None else grade


def render(t, grade):
    s = t['draw'](grade)
    if t['orient'] not in (None, 'own'):
        s = D.orient(s, t['orient'])
    lab = label_for(t, grade)
    if lab != grade:
        k = s.rfind(f'>{grade}</text>')
        s = s[:k] + f'>{lab}</text>' + s[k + len(grade) + 8:]
    return recolour(s)


# ---------------------------------------------------------------- machine-readable fields for the app
BOOK_TO_APP = {'UP1': 'UP3', 'UP2': 'UP4', 'LP1': 'LP3', 'LP2': 'LP4'}
INDIVIDUAL_LEVEL = {'palatine_torus', 'mandibular_torus', 'rocker_jaw'}
NOMINAL = {'interruption_groove', 'groove_pattern', 'ui2_variants'}
APPLIES_OVERRIDE = {'enamel_extension': ['UM1', 'UM2', 'UM3', 'LM1', 'LM2', 'LM3']}
KEY_OVERRIDE = {'odontome': ['UP3', 'UP4', 'LP3', 'LP4']}
# Irish et al. 2020, Table 3, as present codes in this app's coding.
IRISH2020_CODES = {
    'winging': {'UI1': [1, 2]}, 'labial_convexity': {'UI1': [2, 3, 4]}, 'shoveling': {'UI1': [3, 4, 5, 6]},
    'double_shoveling': {'UI1': [2, 3, 4, 5, 6]}, 'interruption_groove': {'UI2': [1, 2, 3, 4]},
    'tuberculum_dentale': {'UI2': [2, 3, 4, 5, 6]}, 'ui2_variants': {'UI2': [1, 3]}, 'midline_diastema': {'UI1': [1]},
    'mesial_canine_ridge': {'UC': [1, 2, 3]}, 'distal_accessory_ridge': {'UC': [2, 3, 4, 5]}, 'lc_root_number': {'LC': [2]},
    'odontome': {k: [1] for k in ('UP3', 'UP4', 'LP3', 'LP4')}, 'up_root_number': {'UP3': [2, 3]},
    'lingual_cusp_variation': {'LP4': list(range(2, 10))}, 'tomes_root': {'LP3': [3, 4, 5]},
    'hypocone': {'UM2': [3, 4, 5, 6]}, 'cusp5_um': {'UM1': [2, 3, 4, 5]}, 'carabelli': {'UM1': [3, 4, 5, 6, 7]},
    'parastyle': {'UM3': [3, 4, 5]}, 'enamel_extension': {'UM1': [1, 2, 3]}, 'um_root_number': {'UM2': [3]},
    'prm_m3': {'UM3': [3]}, 'anterior_fovea': {'LM1': [2, 3, 4]}, 'groove_pattern': {'LM2': [2]},
    'cusp_number': {'LM1': [6], 'LM2': [5, 6]}, 'cusp7': {'LM1': [3, 4, 5]}, 'deflecting_wrinkle': {'LM1': [2, 3]},
    'distal_trigonid_crest': {'LM1': [1]}, 'protostylid': {'LM1': [3, 4, 5, 6]}, 'lm_root_number': {'LM2': [2]},
    'three_rooted_lm': {'LM1': [3]}, 'torsomolar_angle': {'LM3': [1]},
    'palatine_torus': {'—': [2, 3]}, 'mandibular_torus': {'—': [2, 3]}, 'rocker_jaw': {'—': [1, 2]},
}


def _slots(text):
    return [BOOK_TO_APP.get(x.strip(), x.strip()) for x in text.split(',') if x.strip()]


def app_fields(t):
    tid = t['id']
    if tid in INDIVIDUAL_LEVEL:
        applies, keys = [], ['—']
    else:
        applies = APPLIES_OVERRIDE.get(tid) or _slots(t['teeth'])
        keys = KEY_OVERRIDE.get(tid) or _slots(t['key'])
    nominal = tid in NOMINAL
    renumbered = nominal or any(label_for(t, g) != g for g, _ in t['grades'])
    return dict(level='individual' if tid in INDIVIDUAL_LEVEL else 'tooth', applies=applies, key_teeth=keys,
                nominal=nominal, renumbered=renumbered, irish2020_codes=IRISH2020_CODES.get(tid, {}))


def main():
    import wording
    wording.apply(TRAITS)
    assets, review = sys.argv[1], sys.argv[2]
    os.makedirs(assets, exist_ok=True)
    meta, html = [], []
    css = ('body{font-family:Arial,sans-serif;margin:28px;color:#2A1A1C;background:#F4EEE6}'
           'h1{font-size:21px;color:#6A1D2B}h2{font-size:17px;margin:30px 0 6px;color:#8E2A3B;border-bottom:1px solid #D9B98A}'
           'h3{font-size:14.5px;margin:20px 0 2px}p{margin:2px 0 6px;font-size:12.5px;max-width:980px;text-align:justify}'
           '.meta{color:#7A6669;font-size:11.5px}.row{display:flex;gap:8px;flex-wrap:wrap;align-items:flex-start}'
           '.card{background:#fff;border:1px solid #E5DAD3;border-radius:6px;padding:4px;width:150px}'
           '.card svg{display:block;margin:auto}.card .def{font-size:10.5px;line-height:1.3;margin-top:3px;text-align:left}')
    html.append(f'<!DOCTYPE html><html><head><meta charset="utf-8"><title>Dental Trait Recorder: trait illustrations</title>'
                f'<style>{css}</style></head><body><h1>Dental Trait Recorder: traits, grades and illustrations</h1>'
                f'<p>{len(TRAITS)} traits. Garnet marks what is scored. Each drawing names the side it is seen from; '
                f'M = mesial, D = distal, B = buccal, L = lingual. When a grade is not a whole number, the label reads '
                f'"code = grade": the code is what the Excel file holds.</p>')
    for grp in GROUPS:
        html.append(f'<h2>{grp}</h2>')
        for t in [x for x in TRAITS if x['group'] == grp]:
            d = os.path.join(assets, 'svg')
            os.makedirs(d, exist_ok=True)
            cards = []
            for grade, definition in t['grades']:
                s = render(t, grade)
                open(os.path.join(d, f'{t["id"]}__{code_for(t, grade)}.svg'), 'w', encoding='utf-8', newline='\n').write(s)
                cards.append(f'<div class="card">{s}<div class="def"><b>{label_for(t, grade)}</b> {definition}</div></div>')
            meta.append({
                'id': t['id'], 'name': t['name'], 'group': grp, 'teeth': t['teeth'], 'key_tooth': t['key'],
                'view': t['view'], 'source': t['source'],
                'grades': [{'grade': g, 'code': int(code_for(t, g)), 'label': label_for(t, g), 'definition': df,
                            'svg': f'assets/traits/svg/{t["id"]}__{code_for(t, g)}.svg'}
                           for g, df in t['grades']],
                'breakpoint': t['book_breakpoint'], 'irish2020': t['irish2020'], 'note': t.get('note'),
                **app_fields(t),
            })
            html.append(f'<h3>{t["name"]}</h3><p class="meta">Observed on {t["teeth"]} · key tooth {t["key"]} · '
                        f'{t["view"]} · {t["source"]}</p>'
                        f'<p class="meta">Breakpoint: {t["book_breakpoint"]}'
                        + (f' Irish et al. 2020: {t["irish2020"]}.' if t['irish2020'] else '') + '</p>'
                        + (f'<p>{t["note"]}</p>' if t.get('note') else '')
                        + f'<div class="row">{"".join(cards)}</div>')
    html.append('</body></html>')
    open(os.path.join(assets, 'traits.json'), 'w', encoding='utf-8', newline='\n').write(
        json.dumps(meta, indent=1, ensure_ascii=False))
    os.makedirs(os.path.dirname(review), exist_ok=True)
    open(review, 'w', encoding='utf-8', newline='\n').write(''.join(html))
    print(len(TRAITS), 'traits,', sum(len(t['grades']) for t in TRAITS), 'drawings')


if __name__ == '__main__':
    main()
