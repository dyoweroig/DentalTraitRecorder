# Tooth drawing functions (natural morphology), one SVG per grade.
# Imported by build.py, which recolours the output, adds the remaining traits and writes the app assets.
import os, sys, json, math

INK, ENAMEL, FISS, ACC, ACCF, MUTE = '#333', '#fbf8f2', '#7a7a7a', '#d9480f', '#f8c9a8', '#9a9a9a'


def svg(body, label, w=120, h=132):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">'
            f'{body}<text x="{w/2}" y="{h-4}" text-anchor="middle" font-family="Arial" font-size="13" '
            f'font-weight="bold" fill="{INK}">{label}</text></svg>')


def lobes(circles, core=None):
    """Union outline of overlapping cusp circles: stroked layer, then fill-only layer on top."""
    out = ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{ENAMEL}" stroke="{INK}" stroke-width="4"/>'
                  for x, y, r in circles if r > 0)
    out += ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{ENAMEL}"/>' for x, y, r in circles if r > 0)
    if core:
        out += f'<polygon points="{" ".join(f"{x},{y}" for x, y in core)}" fill="{ENAMEL}"/>'
    return out


def txt(x, y, s, size=8, color=MUTE, anchor='middle'):
    return f'<text x="{x}" y="{y}" font-family="Arial" font-size="{size}" fill="{color}" text-anchor="{anchor}">{s}</text>'


def line(d, color=FISS, w=1.3, extra=''):
    return f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{w}" stroke-linecap="round" {extra}/>'


def acc_line(d, w=2.5):
    return line(d, ACC, w)


def acc_shape(d, w=2):
    return f'<path d="{d}" fill="{ACCF}" stroke="{ACC}" stroke-width="{w}"/>'


def cusp(x, y, r, highlight=False):
    """A cusp circle drawn on top of an occlusal outline (highlighted = being scored)."""
    if r <= 0:
        return ''
    if highlight:
        return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
    return ''

# =====================================================================================
# UPPER INCISOR — lingual view (incisal up) and incisal cross-section
# =====================================================================================
UI1_CROWN = ('M24,14 C24,10 28,8 34,8 L86,8 C92,8 96,10 96,14 '
             'C96,36 88,58 76,74 C72,80 66,84 60,84 C54,84 48,80 44,74 C32,58 24,36 24,14 Z')
UI1_ROOT = 'M46,78 C48,92 52,106 60,112 C68,106 72,92 74,78'
UI1_CING = 'M48,72 C52,80 68,80 72,72'


def ui1_base(fill=ENAMEL):
    return (f'<path d="{UI1_ROOT}" fill="#f3eee6" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>'
            f'<path d="{UI1_CROWN}" fill="{fill}" stroke="{INK}" stroke-width="2"/>')


def shoveling_lingual(g):
    w = [0, 1.5, 2.5, 3.5, 4.5, 6, 7.5, 9][g]
    shade = ['#fbf8f2', '#f6efe4', '#f1e7d9', '#ecdfcd', '#e6d5bf', '#dfc9af', '#d6bb9c', '#ccab88'][g]
    body = ui1_base() + line(UI1_CING)
    if g:
        fossa = (f'M{27+w*1.6},13 L{93-w*1.6},13 C{92-w*1.4},34 {85-w},54 {72-w*.4},70 '
                 f'C66,74 54,74 {48+w*.4},70 C{35+w},54 {28+w*1.4},34 {27+w*1.6},13 Z')
        body += f'<path d="{fossa}" fill="{shade}"/>'
        body += (f'<path d="M27,12 C27,34 34,56 47,72" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.6" stroke-linecap="round"/>'
                 f'<path d="M93,12 C93,34 86,56 73,72" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.6" stroke-linecap="round"/>')
    if g == 7:
        body += f'<path d="M47,72 C53,77 67,77 73,72" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.6" stroke-linecap="round"/>'
    return body


def incisal_section(depth, ridge, labial_bulge=6, ridge_side='lingual'):
    """Crown cross-section from incisal: labial up, lingual down.
    depth: hollow of the lingual face; ridge: marginal ridge projection."""
    d, r, b = depth, ridge, labial_bulge
    outline = (f'M14,{14+6-b} C40,{4+6-b-b*0.4} 80,{4+6-b-b*0.4} 106,{14+6-b} C112,18 110,{30+r} 102,{34+r} '
               f'C96,{36+r} 92,34 88,33 C74,{33-d} 46,{33-d} 32,33 '
               f'C28,34 24,{36+r} 18,{34+r} C10,{30+r} 8,18 14,{14+6-b} Z')
    return outline


def shoveling_incisal(g):
    d = [0, 2, 4, 6, 8, 11, 14, 17][g]
    r = [0, 1, 2, 3, 4, 5, 6, 7][g]
    body = f'<path d="{incisal_section(d, r)}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
    if g:
        body += (acc_line(f'M32,33 C46,{33-d} 74,{33-d} 88,33') +
                 f'<path d="M12,26 C12,{32+r} 24,{36+r} 32,33" fill="none" stroke="{ACC}" stroke-width="{1+r*0.5}" stroke-opacity="0.7"/>'
                 f'<path d="M108,26 C108,{32+r} 96,{36+r} 88,33" fill="none" stroke="{ACC}" stroke-width="{1+r*0.5}" stroke-opacity="0.7"/>')
    body += txt(60, 2, 'labial') + txt(60, 52, 'lingual')
    return body


def shoveling(g):
    return svg(shoveling_lingual(g) + f'<g transform="translate(0,128)">{shoveling_incisal(g)}</g>', str(g), 120, 200)


# labial view of UI1 (for double shoveling, peg)
UI1_LABIAL = ('M22,12 C22,8 26,6 32,6 L88,6 C94,6 98,8 98,12 C98,36 90,60 78,76 '
              'C72,82 48,82 42,76 C30,60 22,36 22,12 Z')


def double_shoveling(g):
    w = [0, 1.5, 2.5, 3.5, 5, 6.5, 8][g]
    body = (f'<path d="{UI1_ROOT}" fill="#f3eee6" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>'
            f'<path d="{UI1_LABIAL}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>')
    if g:
        # ridges start at the cervical margin and run up the labial mesial/distal borders
        h = [0, 22, 32, 42, 54, 64, 70][g]   # how far up the crown the ridge reaches
        y0 = 78
        body += (f'<path d="M44,{y0} C34,{y0-h*0.5} 28,{y0-h*0.8} 26,{y0-h}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.65" stroke-linecap="round"/>'
                 f'<path d="M76,{y0} C86,{y0-h*0.5} 92,{y0-h*0.8} 94,{y0-h}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.65" stroke-linecap="round"/>')
    body += txt(60, 124, 'labial view')
    return svg(body, str(g), 120, 140)


def labial_convexity(g):
    b = [0, 3, 6, 9, 12][g]   # bulge of the labial face, seen from incisal
    outline = (f'M14,30 C40,{30-b*1.6} 80,{30-b*1.6} 106,30 C110,34 108,40 102,42 '
               f'C80,46 40,46 18,42 C12,40 10,34 14,30 Z')
    body = f'<path d="{outline}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
    body += acc_line(f'M14,30 C40,{30-b*1.6} 80,{30-b*1.6} 106,30', 3)
    body += line('M14,30 L106,30', MUTE, 1, 'stroke-dasharray="2 2"')
    body += txt(60, 8, 'labial') + txt(60, 58, 'lingual') + txt(60, 72, 'incisal view')
    return svg(body, str(g), 120, 92)


def winging(code):
    # two UI1 cross-sections seen from incisal; angle of each tooth to the arch line
    ang = {'1A': (-26, 26), '1B': (-12, 12), '2': (-18, 0), '3': (0, 0), '4': (14, -14)}[code]
    body = line('M8,52 L112,52', MUTE, 1, 'stroke-dasharray="2 2"')
    for cx, a in ((36, ang[0]), (84, ang[1])):
        body += (f'<g transform="rotate({a} {cx} 50)">'
                 f'<path d="M{cx-22},50 C{cx-12},42 {cx+12},42 {cx+22},50 C{cx+12},56 {cx-12},56 {cx-22},50 Z" '
                 f'fill="{ACCF if a else ENAMEL}" stroke="{ACC if a else INK}" stroke-width="2"/></g>')
    body += txt(60, 14, 'labial') + txt(60, 82, 'lingual') + txt(60, 96, 'incisal view, both UI1')
    return svg(body, code, 120, 116)


def interruption_groove(code):
    body = ui1_base() + line(UI1_CING) + \
        line('M27,12 C27,34 34,56 47,72', '#e3d6c4', 4) + line('M93,12 C93,34 86,56 73,72', '#e3d6c4', 4)
    grooves = {
        'M': ['M44,62 C46,72 50,80 54,86'],
        'D': ['M76,62 C74,72 70,80 66,86'],
        'MD': ['M44,62 C46,72 50,80 54,86', 'M76,62 C74,72 70,80 66,86'],
        'Med': ['M60,66 L60,90'],
        '0': [],
    }[code]
    for d in grooves:
        body += acc_line(d, 3)
    body += txt(30, 124, 'M', 9) + txt(90, 124, 'D', 9) + txt(60, 124, 'lingual view', 8)
    return svg(body, code, 120, 140)


def tuberculum_dentale(g):
    body = ui1_base() + line('M27,12 C27,34 34,56 47,72', '#e3d6c4', 4) + line('M93,12 C93,34 86,56 73,72', '#e3d6c4', 4)
    body += line(UI1_CING)
    if g in (1, 2, 3, 4):
        n, w, ln = {1: (1, 1.2, 8), 2: (1, 2, 12), 3: (2, 2.5, 16), 4: (3, 3, 20)}[g]
        xs = {1: [60], 2: [60], 3: [55, 65], 4: [52, 60, 68]}[g]
        for x in xs:
            body += acc_line(f'M{x},76 L{x},{76-ln}', w)
    if g == 5:
        body += acc_shape('M50,76 C52,64 68,64 70,76 Z')
    if g == 6:
        body += acc_shape('M46,78 C46,58 74,58 74,78 Z') + f'<circle cx="60" cy="64" r="2" fill="{ACC}"/>'
    body += txt(60, 124, 'lingual view')
    return svg(body, str(g), 120, 140)


UI2_NORMAL = ('M28,14 C28,10 32,8 38,8 L82,8 C88,8 92,10 92,14 C92,36 84,58 74,72 '
              'C68,78 52,78 46,72 C36,58 28,36 28,14 Z')


def peg_incisor(g):
    if g == 0:
        crown = UI2_NORMAL
    elif g == 1:
        crown = ('M36,22 C36,18 40,16 44,16 L76,16 C80,16 84,18 84,22 C84,40 78,58 70,70 '
                 'C66,74 54,74 50,70 C42,58 36,40 36,22 Z')
    else:
        crown = 'M60,18 C68,18 76,40 76,56 C76,68 70,74 60,74 C50,74 44,68 44,56 C44,40 52,18 60,18 Z'
    body = (f'<path d="M48,70 C50,90 54,104 60,110 C66,104 70,90 72,70" fill="#f3eee6" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>'
            f'<path d="{crown}" fill="{ACCF if g else ENAMEL}" stroke="{ACC if g else INK}" stroke-width="2"/>')
    body += txt(60, 124, ['normal', 'reduced', 'peg'][g])
    return svg(body, str(g), 120, 140)

# =====================================================================================
# UPPER CANINE — lingual view (cusp tip up, mesial left)
# =====================================================================================
UC = ('M30,40 L60,8 L92,36 C96,52 88,72 76,86 C70,92 50,92 44,86 C32,72 26,54 30,40 Z')


def uc_base():
    return (f'<path d="M46,86 C48,100 54,110 60,116 C66,110 72,100 74,86" fill="#f3eee6" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>'
            f'<path d="{UC}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
            + line('M60,10 C60,40 60,64 60,82', FISS, 2)          # median ridge
            + line('M33,42 C38,60 44,74 50,84', FISS, 1.2)        # mesial marginal ridge
            + line('M89,38 C86,58 80,74 70,84', FISS, 1.2)        # distal marginal ridge
            + line('M48,82 C54,90 66,90 72,82', FISS, 1.2))       # cingulum


def mesial_canine_ridge(g):
    body = uc_base()
    if g:
        w = [0, 3, 5, 7][g]
        body += f'<path d="M33,42 C38,60 44,74 52,84" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.7" stroke-linecap="round"/>'
        if g >= 2:
            body += acc_shape(f'M46,80 C48,{90-g} 58,{90-g} 60,84 Z')   # joins a tubercle at the cingulum
    body += txt(36, 128, 'M', 9) + txt(86, 128, 'D', 9) + txt(60, 128, 'lingual view')
    return svg(body, str(g), 120, 144)


def distal_accessory_ridge(g):
    body = uc_base()
    if g:
        w = [0, 1, 2, 3, 4.5, 6][g]
        ln = [0, 14, 22, 30, 38, 46][g]
        body += f'<path d="M74,28 C74,{28+ln*0.5} 72,{28+ln*0.8} 70,{28+ln}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.75" stroke-linecap="round"/>'
    body += txt(36, 128, 'M', 9) + txt(86, 128, 'D', 9) + txt(60, 128, 'lingual view')
    return svg(body, str(g), 120, 144)

# =====================================================================================
# UPPER PREMOLAR — occlusal view (buccal up, mesial left)
# =====================================================================================
UP = 'M20,40 C20,20 40,12 60,12 C80,12 100,20 100,40 L100,70 C100,92 80,104 60,104 C40,104 20,92 20,70 Z'


def up_base():
    return (f'<path d="{UP}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
            + line('M24,56 C40,60 80,60 96,56')                    # sagittal sulcus
            + txt(60, 30, 'buccal cusp', 7) + txt(60, 92, 'lingual cusp', 7))


def premolar_accessory_cusps(g):
    body = up_base()
    if g:
        r = [0, 3, 5, 7][g]
        body += (f'<circle cx="{24+r}" cy="56" r="{r}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
                 f'<circle cx="{96-r}" cy="56" r="{r}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>')
        body += line(f'M{24+2*r},50 L{24+2*r},62', ACC, 1.5) + line(f'M{96-2*r},50 L{96-2*r},62', ACC, 1.5)
    body += txt(14, 60, 'M', 9) + txt(106, 60, 'D', 9)
    return svg(body, str(g), 120, 124)


def distosagittal_ridge(g):
    body = f'<path d="{UP}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
    if g == 0:
        body += line('M24,56 C40,60 80,60 96,56')
    else:
        body += line('M24,56 C40,60 62,60 74,64 C82,70 90,82 94,88')   # sulcus deflected distolingually
        body += acc_line('M60,16 C66,34 72,52 80,62 C86,66 92,62 98,56', 3.5)  # ridge from buccal cusp tip distally
    body += txt(60, 30, 'buccal cusp', 7) + txt(14, 60, 'M', 9) + txt(106, 60, 'D', 9)
    return svg(body, str(g), 120, 124)


def odontome(g):
    body = up_base()
    if g:
        body += (f'<circle cx="60" cy="58" r="8" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
                 f'<circle cx="60" cy="58" r="2" fill="{ACC}"/>')
    return svg(body, str(g), 120, 124)

# =====================================================================================
# UPPER MOLAR — occlusal view (buccal up, mesial left): PA paracone, ME metacone,
# PR protocone, HY hypocone
# =====================================================================================

def um_occlusal(me=22, hy=22, c5=0, hl=None, labels=True):
    circles = [(40, 40, 25), (80, 40, me), (42, 80, 28), (80, 82, hy)]
    body = lobes(circles, core=[(40, 40), (80 if me else 60, 40), (80 if hy else 60, 82), (42, 80)])
    if c5:
        body += lobes([(102, 62, c5)])
    # fissures: buccal groove, central fossa, distolingual groove
    body += line('M60,18 L60,52 M60,52 L36,60 L18,60 M60,52 L70,66')
    if hy > 4:
        body += line(f'M70,66 C78,72 {84+hy*0.3},76 {96+hy*0.2},{100-hy*0.3}')
    if hl == 'me' and me:
        body += f'<circle cx="80" cy="40" r="{me}" fill="{ACCF}" fill-opacity="0.75" stroke="{ACC}" stroke-width="2"/>'
    if hl == 'hy' and hy:
        body += f'<circle cx="80" cy="82" r="{hy}" fill="{ACCF}" fill-opacity="0.75" stroke="{ACC}" stroke-width="2"/>'
    if hl == 'c5' and c5:
        body += f'<circle cx="102" cy="62" r="{c5}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
    if labels:
        body += txt(36, 44, 'pa') + txt(38, 86, 'pr')
        if me > 8:
            body += txt(82, 44, 'me')
        if hy > 8:
            body += txt(82, 86, 'hy')
    return body


def metacone(g):
    me = [0, 0, 11, 15, 19, 23][g]
    body = um_occlusal(me=me, hl='me')
    if g == 1:
        body += acc_line('M64,22 C66,30 66,40 64,50', 3.5)     # ridge only, distal edge of paracone
    return svg(body, str(g), 124, 128)


def hypocone(code):
    hy = {'0': 0, '1': 0, '2': 9, '3': 14, '3.5': 18, '4': 22, '5': 26}[code]
    body = um_occlusal(hy=hy, hl='hy')
    if code == '1':
        body += acc_line('M66,62 C68,72 68,84 64,98', 3.5)
    return svg(body, code, 124, 132)


def cusp5_um(g):
    c5 = [0, 3, 5, 7, 9, 11][g]
    body = um_occlusal(c5=c5, hl='c5')
    return svg(body, str(g), 128, 128)


# Carabelli — lingual view of UM + small occlusal locator (from the pilot)
UML = ('M14,74 C10,58 12,40 18,30 C24,18 32,12 40,12 C50,12 58,20 64,30 '
       'C70,24 78,20 86,22 C96,24 104,34 106,48 C108,60 108,68 106,74')
ROOTS = 'M20,77 C22,90 26,98 30,100 M50,79 C52,92 56,98 58,100 M78,79 C80,90 84,96 88,98'


def um_lingual(extra):
    return (f'<path d="{ROOTS}" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            f'<path d="{UML} C80,80 40,80 14,74 Z" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
            + line('M64,30 C63,42 62,54 62,66') + extra)


CARA = {
    0: '',
    1: acc_line('M30,36 C32,46 33,54 32,64'),
    2: f'<ellipse cx="33" cy="52" rx="4" ry="5" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>',
    3: acc_line('M26,38 L33,48 L40,38 M33,48 L33,60'),
    4: f'<path d="M22,34 L33,47 L44,34 Z" fill="{ACCF}"/>' + acc_line('M20,32 L33,48 L46,32 M33,48 L33,68', 4),
    5: acc_shape('M20,62 C20,50 28,42 36,44 C44,46 46,56 44,66'),
    6: acc_shape('M18,66 C14,50 24,36 36,40 C48,44 50,58 46,68') + f'<circle cx="32" cy="46" r="2" fill="{ACC}"/>',
    7: acc_shape('M14,70 C6,50 18,28 36,32 C54,36 56,58 50,72', 2.4) + f'<circle cx="32" cy="38" r="2.4" fill="{ACC}"/>',
}


def carabelli(g):
    loc = (f'<g transform="translate(40,106) scale(0.36)">{um_occlusal(labels=False)}'
           f'<circle cx="24" cy="92" r="13" fill="none" stroke="{ACC}" stroke-width="6"/></g>')
    body = um_lingual(CARA[g]) + txt(18, 8, 'M', 8) + txt(104, 8, 'D', 8) + loc
    return svg(body, str(g), 120, 168)


# UM buccal view (parastyle, enamel extension)
UMB = ('M14,70 C10,56 12,38 18,28 C24,16 32,12 40,12 C50,12 56,20 60,28 '
       'C66,20 74,14 84,14 C96,16 104,30 106,44 C108,56 108,64 106,70')


def um_buccal(extra='', cej='M14,70 C40,76 80,76 106,70'):
    return (f'<path d="M20,73 C22,88 26,98 30,102 M54,75 C56,88 58,96 60,100 M84,74 C86,88 90,96 94,100" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            f'<path d="{UMB} C80,76 40,76 14,70 Z" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
            + line('M60,28 C60,40 60,52 60,62') + extra)


def parastyle(g):
    extra = ''
    if g == 1:
        extra = f'<circle cx="54" cy="50" r="3" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>'
    elif g >= 2:
        r = [0, 0, 5, 7, 9, 11, 9][g]
        cx, cy = 38, 56
        if g == 6:
            extra = acc_shape(f'M{cx-8},{cy+12} C{cx-10},{cy-6} {cx+10},{cy-6} {cx+8},{cy+12} Z') + \
                f'<circle cx="{cx}" cy="{cy-2}" r="2" fill="{ACC}"/>'
        else:
            extra = f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
            if g == 5:
                extra += f'<circle cx="{cx}" cy="{cy-3}" r="2" fill="{ACC}"/>'
    body = um_buccal(extra) + txt(18, 8, 'M', 8) + txt(104, 8, 'D', 8) + txt(60, 118, 'buccal view')
    return svg(body, str(g), 120, 136)


def enamel_extension(g):
    drop = [0, 6, 12, 22][g]
    cej = f'M14,70 C34,74 50,75 {60-6},75 L60,{75+drop} L{60+6},75 C70,75 86,74 106,70'
    body = (f'<path d="M20,73 C22,88 26,98 30,104 M84,74 C86,88 90,98 94,104" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            f'<path d="{UMB} C80,76 40,76 14,70 Z" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>')
    if g:
        body += acc_shape(f'M54,74 L60,{75+drop} L66,74 Z')
    body += line('M60,28 C60,40 60,52 60,62') + line('M50,104 C54,92 66,92 70,104', MUTE, 1.2, 'stroke-dasharray="2 2"')
    body += txt(60, 120, 'buccal view')
    return svg(body, str(g), 120, 138)

# =====================================================================================
# LOWER MOLAR — occlusal view (buccal up, mesial left)
# prd protoconid, med metaconid, hyd hypoconid, end entoconid, hld hypoconulid
# =====================================================================================

def lm_occlusal(hld=14, c6=0, c7=0, gp='Y', hl=None, labels=True, n4=False):
    circles = [(36, 40, 24), (36, 80, 24), (74, 40, 22), (74, 82, 22)]
    if hld and not n4:
        circles.append((100, 58, hld))
    if c6:
        circles.append((98, 82, c6))
    if c7:
        circles.append((56, 100, c7))
    body = lobes(circles, core=[(36, 40), (74, 40), (74, 82), (36, 80)])
    a, b = {'Y': (50, 62), '+': (56, 56), 'X': (62, 50)}[gp]
    body += line(f'M16,60 L88,60 M{a},60 L{a},18 M{b},60 L{b},102', FISS, 1.6)
    if hld and not n4:
        body += line('M86,60 L96,36')
    if c6:
        body += line('M88,72 L100,96')
    if hl == 'hld' and hld:
        body += f'<circle cx="100" cy="58" r="{hld}" fill="{ACCF}" fill-opacity="0.8" stroke="{ACC}" stroke-width="2"/>'
    if hl == 'c6' and c6:
        body += f'<circle cx="98" cy="82" r="{c6}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
    if hl == 'c7' and c7:
        body += f'<circle cx="56" cy="100" r="{c7}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
    if labels:
        body += txt(32, 44, '1') + txt(32, 86, '2') + txt(78, 44, '3') + txt(78, 86, '4')
        if hld and not n4 and hld > 6:
            body += txt(104, 62, '5')
    return body


def groove_pattern(code):
    a, b = {'Y': (50, 62), '+': (56, 56), 'X': (62, 50)}[code]
    body = lm_occlusal(gp=code)
    if a != b:
        body += acc_line(f'M{min(a,b)},60 L{max(a,b)},60', 4)
    else:
        body += f'<circle cx="{a}" cy="60" r="4" fill="{ACC}"/>'
    return svg(body, code, 124, 132)


def cusp_number(n):
    n = int(n)
    if n == 4:
        body = lm_occlusal(n4=True)
    elif n == 5:
        body = lm_occlusal(hld=14, hl='hld')
    else:
        body = lm_occlusal(hld=14, c6=9, hl='c6') + f'<circle cx="100" cy="58" r="14" fill="{ACCF}" fill-opacity="0.8" stroke="{ACC}" stroke-width="2"/>' + txt(104, 62, '5')
    return svg(body, str(n), 124, 132)


def cusp5_lm(g):
    hld = [0, 5, 8, 11, 14, 17][g]
    return svg(lm_occlusal(hld=hld, hl='hld', n4=(g == 0)), str(g), 128, 132)


def cusp6(g):
    c6 = [0, 4, 6, 8, 10, 12][g]
    return svg(lm_occlusal(c6=c6, hl='c6'), str(g), 128, 132)


def cusp7(code):
    if code == '1A':
        body = lm_occlusal() + acc_shape('M48,96 C50,108 62,108 64,96 Z')   # tipless cusp on lingual groove
    else:
        c7 = {'0': 0, '1': 4, '2': 6, '3': 8, '4': 11}[code]
        body = lm_occlusal(c7=c7, hl='c7')
    return svg(body, code, 124, 136)


def anterior_fovea(g):
    body = lm_occlusal()
    if g:
        w = [0, 4, 8, 12, 16][g]
        if g == 1:
            body += acc_line('M20,58 L32,60', 2.5)
        else:
            body += f'<ellipse cx="20" cy="60" rx="{w*0.45}" ry="{w*0.8}" fill="#b9471a" fill-opacity="{0.3+g*0.12}" stroke="{ACC}" stroke-width="2"/>'
            body += acc_line(f'M{20+w*0.45+2},{60-w*0.9} C{24+w*0.5},60 {24+w*0.5},60 {20+w*0.45+2},{60+w*0.9}', 2)
    body += txt(8, 62, 'M', 8, MUTE, 'start')
    return svg(body, str(g), 124, 132)


def deflecting_wrinkle(g):
    body = lm_occlusal()
    path = {
        0: 'M36,92 L38,66',
        1: 'M36,92 C37,84 37,76 38,66',
        2: 'M36,92 C38,80 42,70 50,64',
        3: 'M36,92 C38,78 44,68 56,64 C64,64 70,70 72,74',
    }[g]
    body += acc_line(path, 4 if g else 2.5)
    if g == 1:
        body += f'<ellipse cx="37" cy="79" rx="5" ry="2" fill="{ENAMEL}"/>' + acc_line('M33,79 L41,79', 1.2)
    return svg(body, str(g), 124, 132)


def distal_trigonid_crest(g):
    body = lm_occlusal()
    body += line('M40,24 C44,34 46,42 46,50', FISS, 1.8) + line('M40,96 C44,86 46,78 46,70', FISS, 1.8)
    if g:
        body += acc_line('M46,46 C48,54 48,66 46,74', 4)
    return svg(body, str(g), 124, 132)


def mid_trigonid_crest(code):
    body = lm_occlusal()
    if code == '1A':
        body += acc_line('M26,48 C28,56 28,64 26,72', 3.5)          # crest from the mesial ridges
    elif code == '1B':
        body += acc_line('M34,48 C36,56 36,64 34,72', 4.5)          # crest of the central (essential) ridges
    return svg(body, code, 124, 132)


# LM buccal view (protostylid)
LMB = ('M14,72 C10,56 12,38 18,28 C24,18 32,14 40,14 C50,14 54,22 58,28 '
       'C64,20 72,16 80,16 C88,16 94,22 98,30 C104,40 108,54 106,72')


def protostylid(g):
    body = (f'<path d="M24,76 C26,90 28,98 32,104 M88,76 C90,90 92,98 94,104" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            f'<path d="{LMB} C80,78 40,78 14,72 Z" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>')
    groove = 'M58,28 C58,40 58,52 58,64'
    if g == 0:
        body += line(groove)
    elif g == 1:
        body += line(groove) + f'<circle cx="58" cy="62" r="3" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>'
    elif g == 2:
        body += line('M58,28 C58,40 58,50 56,56') + acc_line('M56,56 C52,60 46,62 40,62', 3)
    elif g in (3, 4, 5):
        body += line(groove)
        reach = {3: 48, 4: 40, 5: 30}[g]
        body += acc_line(f'M58,60 C50,58 {reach+6},56 {reach},{56-(g-3)*6}', 2 + g * 0.5)
    else:
        r = 9 if g == 6 else 13
        body += line(groove) + acc_shape(f'M{40-r},66 C{40-r},{66-2*r} {40+r},{66-2*r} {40+r},66 Z')
        if g == 7:
            body += f'<circle cx="40" cy="{66-1.6*r}" r="2.4" fill="{ACC}"/>'
    body += txt(18, 8, 'M', 8) + txt(104, 8, 'D', 8) + txt(60, 120, 'buccal view')
    return svg(body, str(g), 120, 138)

# =====================================================================================
# LOWER PREMOLAR — occlusal view: lingual cusp variation (provisional)
# =====================================================================================
LP = 'M22,44 C22,22 42,12 60,12 C78,12 98,22 98,44 C98,74 82,100 60,100 C38,100 22,74 22,44 Z'


def lingual_cusp_variation(code):
    body = f'<path d="{LP}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>' + txt(60, 34, 'buccal cusp', 7)
    if code == 'A':
        body += line('M30,56 C46,62 74,62 90,56')                  # no lingual cusp, just a ridge
    elif code == '0':
        body += line('M30,56 C46,62 74,62 90,56') + f'<circle cx="60" cy="80" r="5" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
    else:
        k = int(code)
        if k == 1:
            body += line('M30,56 C46,62 74,62 90,56') + f'<circle cx="60" cy="80" r="12" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
        else:
            # two lingual cusps: mesial larger at low grades, equal ~5, distal larger towards 9
            t = (k - 2) / 7
            rm, rd = 13 - 7 * t, 6 + 7 * t
            body += line('M30,56 C46,62 74,62 90,56')
            body += (f'<circle cx="46" cy="80" r="{rm:.1f}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
                     f'<circle cx="74" cy="80" r="{rd:.1f}" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>')
    body += txt(14, 60, 'M', 9) + txt(106, 60, 'D', 9)
    return svg(body, code, 120, 120)

# =====================================================================================
# ===================== NATURAL MORPHOLOGY (overrides the circle-based drawers) =====================
_uid = [0]


def uid(p):
    _uid[0] += 1
    return f'{p}{_uid[0]}'


def _seg(pts, closed):
    """Catmull-Rom through pts -> list of cubic segments 'C ...'."""
    n = len(pts)
    out = []
    rng = range(n) if closed else range(n - 1)
    for i in rng:
        p0 = pts[i - 1] if (closed or i > 0) else pts[i]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if (closed or i + 2 < n) else pts[(i + 1) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        out.append(f'C{c1[0]:.1f},{c1[1]:.1f} {c2[0]:.1f},{c2[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}')
    return out


def closed_path(pts):
    return f'M{pts[0][0]:.1f},{pts[0][1]:.1f} ' + ' '.join(_seg(pts, True)) + ' Z'


def open_path(pts):
    return f'M{pts[0][0]:.1f},{pts[0][1]:.1f} ' + ' '.join(_seg(pts, False))


def crown(d, gid=None):
    """Crown fill with a soft radial gradient (cusps light, edges a little darker)."""
    g = uid('g')
    return (f'<defs><radialGradient id="{g}" cx="50%" cy="48%" r="60%">'
            f'<stop offset="0.55" stop-color="{ENAMEL}"/><stop offset="1" stop-color="#ece1cf"/></radialGradient></defs>'
            f'<path d="{d}" fill="url(#{g})" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/>')


def wobble(pts, amp=1.3):
    """Insert slightly offset midpoints so a groove meanders like a real fissure."""
    out = [pts[0]]
    for i in range(len(pts) - 1):
        (x1, y1), (x2, y2) = pts[i], pts[i + 1]
        L = max(((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5, 1e-6)
        if L > 8:
            k = amp * (1 if (i + int(x1 + y1)) % 2 else -1)
            out.append(((x1 + x2) / 2 - k * (y2 - y1) / L, (y1 + y2) / 2 + k * (x2 - x1) / L))
        out.append(pts[i + 1])
    return out


def fissure(pts, w=1.3):
    """A groove: shaded valley + thin dark line."""
    d = open_path(wobble(pts))
    return (f'<path d="{d}" fill="none" stroke="#d8c7ad" stroke-width="5" stroke-linecap="round" stroke-opacity="0.55"/>'
            f'<path d="{d}" fill="none" stroke="#bfa98a" stroke-width="2.2" stroke-linecap="round" stroke-opacity="0.6"/>'
            f'<path d="{d}" fill="none" stroke="#6f6253" stroke-width="{w*0.85:.2f}" stroke-linecap="round"/>')


def ridge(pts, w=2.2):
    """A low ridge: light crest line with a faint shadow."""
    d = open_path(pts)
    return (f'<path d="{d}" fill="none" stroke="#e6dac7" stroke-width="{w+3}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="#ffffff" stroke-width="{w}" stroke-linecap="round"/>')


def tint(crown_d, region_d, op=0.7):
    """Orange tint of one region of the crown (region clipped to the crown outline)."""
    c = uid('c')
    return (f'<defs><clipPath id="{c}"><path d="{crown_d}"/></clipPath></defs>'
            f'<g clip-path="url(#{c})"><path d="{region_d}" fill="#f6b48a" fill-opacity="{op}"/></g>')


def relief(d, cusps=(), fossae=(), rim=True):
    """Natural relief clipped to the crown: light cusp mounds, shaded fossae, light marginal rim."""
    c, gm, gf = uid('c'), uid('m'), uid('f')
    out = (f'<defs><clipPath id="{c}"><path d="{d}"/></clipPath>'
           f'<radialGradient id="{gm}"><stop offset="0" stop-color="#ffffff" stop-opacity="0.95"/>'
           f'<stop offset="0.45" stop-color="#ffffff" stop-opacity="0.45"/><stop offset="1" stop-color="#ffffff" stop-opacity="0"/></radialGradient>'
           f'<radialGradient id="{gf}"><stop offset="0" stop-color="#b59b78" stop-opacity="0.55"/>'
           f'<stop offset="0.5" stop-color="#c9b393" stop-opacity="0.25"/><stop offset="1" stop-color="#c9b393" stop-opacity="0"/></radialGradient></defs>'
           f'<g clip-path="url(#{c})">')
    if rim:
        out += (f'<path d="{d}" fill="none" stroke="#d9c9b0" stroke-width="13" stroke-opacity="0.35"/>'
                f'<path d="{d}" fill="none" stroke="#ffffff" stroke-width="8" stroke-opacity="0.7"/>')
    for f in fossae:
        if len(f) == 4:
            out += f'<ellipse cx="{f[0]}" cy="{f[1]}" rx="{f[2]}" ry="{f[3]}" fill="url(#{gf})"/>'
        else:
            out += f'<circle cx="{f[0]}" cy="{f[1]}" r="{f[2]}" fill="url(#{gf})"/>'
    for x, y, r in cusps:
        if r > 0:
            out += f'<circle cx="{x}" cy="{y}" r="{r}" fill="url(#{gm})"/>'
    return out + '</g>'


def tri(pts, w=1.4):
    """Triangular / essential ridge: light crest with soft shadow on one side."""
    d = open_path(pts)
    return (f'<path d="{d}" fill="none" stroke="#dccbb1" stroke-width="{w+2.6}" stroke-linecap="round" stroke-opacity="0.45" transform="translate(0.8,0.8)"/>'
            f'<path d="{d}" fill="none" stroke="#ffffff" stroke-width="{w}" stroke-linecap="round" stroke-opacity="0.9"/>')


def supp(pts):
    """Fine supplemental groove."""
    return f'<path d="{open_path(pts)}" fill="none" stroke="#9c8c78" stroke-width="0.7" stroke-linecap="round"/>'


def pit(x, y, r=1.8):
    return f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r*0.8}" fill="#5e5245"/>'


def tint_lobe(crown_d, region_d, cx, cy, rx, ry, op=0.75):
    """Tint only a lobe (ellipse) inside the fissure-bounded region of the crown."""
    c1, c2 = uid('c'), uid('c')
    return (f'<defs><clipPath id="{c1}"><path d="{crown_d}"/></clipPath><clipPath id="{c2}"><path d="{region_d}"/></clipPath></defs>'
            f'<g clip-path="url(#{c1})"><g clip-path="url(#{c2})"><ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="#f6b48a" fill-opacity="{op}"/></g></g>')


def tint_out(crown_d, region_d):
    """Tint a whole cusp (fissure-bounded region) and outline it in orange."""
    c = uid('c')
    return (f'<defs><clipPath id="{c}"><path d="{crown_d}"/></clipPath></defs>'
            f'<g clip-path="url(#{c})"><path d="{region_d}" fill="#f6b48a" fill-opacity="0.75" stroke="{ACC}" stroke-width="3.2"/></g>')


def outline_again(d):
    return f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="2" stroke-linejoin="round"/>'


def region(fiss_pts, outer):
    """Region path: along the fissure points, then out along the straight 'outer' points (outside the crown)."""
    d = open_path(fiss_pts)
    return d + ' ' + ' '.join(f'L{x},{y}' for x, y in outer) + ' Z'


# ---------------- UPPER MOLAR, occlusal (buccal up, mesial left) ----------------

def um_geom(me=1.0, hy=1.0, c5=0.0):
    s, h = me, hy
    pts = [(13, 56), (16, 34), (27, 19), (42, 13), (55, 19)]                       # paracone, buccal groove notch
    if s > 0:
        pts += [(64, 14 + 4 * (1 - s)), (72 + 10 * s, 13 + 12 * (1 - s)), (82 + 16 * s, 22 + 14 * (1 - s))]
    else:
        pts += [(68, 24), (82, 36)]
    pts += [(92 + 10 * s, 46)]
    if c5 > 0:
        hh, e = 5 + 8 * c5, 4 + 14 * c5
        pts += [(100, 61 - hh), (100 + e * 0.75, 61 - hh * 0.85), (100 + e, 61), (100 + e * 0.75, 61 + hh * 0.85), (100, 61 + hh)]
    if h > 0:
        pts += [(88 + 17 * h, 70 + 6 * h), (82 + 18 * h, 84 + 12 * h), (74 + 11 * h, 95 + 10 * h), (67 + 6 * h, 98 + 2 * h)]
        notch = (67 + 6 * h, 98 + 2 * h)
    else:
        pts += [(88, 76), (76, 94)]
        notch = None
    pts += [(58, 107), (40, 108), (24, 100), (15, 80)]
    C = (52, 50)
    D = (76, 64) if h > 0 else (70, 60)
    return pts, C, D, notch


def um_draw(me=1.0, hy=1.0, c5=0.0, hl=None, labels=True):
    pts, C, D, notch = um_geom(me, hy, c5)
    d = closed_path(pts)
    body = crown(d)
    # highlight regions
    if hl == 'me':
        body += tint_out(d, region([(55, 19), (54, 33), C, (63, 57), D, (86, 57), (90 + 9 * me, 50)],
                                   [(150, 50), (150, -20), (55, -20)]))
    if hl == 'hy' and hy > 0:
        body += tint_out(d, region([D, (75, 82), notch], [(notch[0], 150), (150, 150), (150, 50), (86, 57)]))
    hh, e = 5 + 8 * c5, 4 + 14 * c5
    body += relief(d, cusps=[(32, 30, 22), (80, 28, 20 * me), (36, 84, 26), (90, 88, 20 * hy), (100 + e * 0.5, 61, (4 + hh) * (c5 > 0))],
                   fossae=[(C[0], C[1], 16), (D[0], D[1], 12), (24, 55, 9), (96, 52, 7)])
    if hl == 'c5' and c5 > 0:
        body += tint_out(d, region([(100, 61 - hh), (94, 61 - hh * 0.5), (94, 61 + hh * 0.5), (100, 61 + hh)],
                                   [(150, 61 + hh), (150, 61 - hh)]))
    # triangular ridges from each cusp tip toward the fossae; oblique ridge protocone -> metacone
    body += tri([(30, 26), (40, 40), (48, 48)]) + tri([(38, 90), (44, 72), (50, 56)], 1.6)
    if me > 0.3:
        body += tri([(40, 78), (56, 64), (70, 44), (80, 26)], 2.0)
    if hy > 0.3:
        body += tri([(92, 92), (84, 78), (79, 68)], 1.2)
    body += supp([(40, 22), (44, 30)]) + supp([(24, 70), (32, 66)]) + supp([(60, 96), (58, 86)])
    # grooves
    body += fissure([(55, 19), (54, 33), C])                        # buccal groove
    body += fissure([C, (36, 54), (21, 56)])                        # mesial groove
    body += fissure([C, (63, 57), D], 0.9)                          # crosses the oblique ridge (faint)
    if c5 > 0:
        body += fissure([D, (94, 61 - hh * 0.5), (100, 61 - hh)]) + fissure([D, (94, 61 + hh * 0.5), (100, 61 + hh)])
    else:
        body += fissure([D, (86, 57), (90 + 9 * me, 50)])                    # distal groove
    if hy > 0:
        body += fissure([D, (75, 82), notch])                       # distolingual groove
    body += pit(*C) + pit(*D, 1.5) + pit(24, 55, 1.2)
    body += outline_again(d)
    if labels:
        body += txt(34, 38, 'pa') + txt(38, 86, 'pr')
        if me > 0.3:
            body += txt(78, 34, 'me')
        if hy > 0.3:
            body += txt(90, 86, 'hy')
    return body


def metacone(g):
    me = [0, 0, 0.35, 0.55, 0.8, 1.0][g]
    body = um_draw(me=me, hl='me' if g >= 2 else None)
    if g == 1:
        body += acc_line('M60,22 C66,30 70,38 72,48', 3.5)
    return svg(body, str(g), 124, 128)


def hypocone(code):
    hy = {'0': 0, '1': 0, '2': 0.2, '3': 0.4, '3.5': 0.6, '4': 0.8, '5': 1.0}[code]
    body = um_draw(hy=hy, hl='hy' if hy > 0 else None)
    if code == '1':
        body += acc_line('M70,64 C76,72 80,80 82,90', 3.5)
    return svg(body, code, 124, 128)


def cusp5_um(g):
    c5 = [0, 0.25, 0.4, 0.6, 0.8, 1.0][g]
    body = um_draw(c5=c5, hl='c5')
    if g == 1:
        body += f'<circle cx="103" cy="61" r="2" fill="{ACC}"/>'
    return svg(body, str(g), 128, 128)


# ---------------- UPPER MOLAR, lingual view (Carabelli) and buccal view ----------------
UML_PTS = [(14, 76), (10, 58), (13, 38), (22, 20), (36, 12), (50, 16), (60, 28), (68, 22), (80, 18),
           (94, 22), (104, 36), (108, 56), (106, 76), (82, 82), (40, 82)]


def um_side(extra='', groove_x=60, buccal=False):
    d = closed_path(UML_PTS)
    roots = (f'<path d="M20,80 C22,94 26,102 30,106 M50,82 C54,92 58,98 60,100 M70,82 C66,92 62,98 60,100 '
             f'M90,80 C92,94 92,102 94,106" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>')
    if not buccal:
        roots = (f'<path d="M24,80 C30,96 46,108 60,110 C74,108 90,96 96,80" fill="none" stroke="{INK}" '
                 f'stroke-width="1.3" stroke-dasharray="3 2"/>')
    return (roots + crown(d) + relief(d, cusps=[(34, 26, 24), (84, 26, 24)], fossae=[(60, 30, 8), (60, 76, 30)], rim=False)
            + fissure([(60, 28), (60, 44), (60, 60)]) + extra)


CARA = {
    0: '',
    1: acc_line('M30,30 C32,42 33,52 32,64'),
    2: f'<ellipse cx="33" cy="52" rx="4" ry="5" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>',
    3: acc_line('M26,38 L33,48 L40,38 M33,48 L33,60'),
    4: f'<path d="M22,34 L33,47 L44,34 Z" fill="{ACCF}"/>' + acc_line('M20,32 L33,48 L46,32 M33,48 L33,68', 4),
    5: acc_shape('M20,66 C20,52 28,44 36,46 C44,48 46,58 44,70'),
    6: acc_shape('M18,70 C14,52 24,38 36,42 C48,46 50,60 46,72') + f'<circle cx="32" cy="48" r="2" fill="{ACC}"/>',
    7: acc_shape('M14,74 C6,52 18,30 36,34 C54,38 56,60 50,76', 2.4) + f'<circle cx="32" cy="40" r="2.4" fill="{ACC}"/>',
}


def carabelli(g):
    loc_body = um_draw(labels=False)
    loc = (f'<g transform="translate(38,110) scale(0.36)">{loc_body}'
           f'<circle cx="26" cy="92" r="14" fill="none" stroke="{ACC}" stroke-width="6"/></g>')
    body = um_side(CARA[g]) + outline_again(closed_path(UML_PTS)) + txt(16, 8, 'M', 8) + txt(104, 8, 'D', 8) \
        + txt(34, 8, 'protocone', 6) + loc
    return svg(body, str(g), 120, 170)


def parastyle(g):
    extra = ''
    cx, cy = 34, 54
    if g == 1:
        extra = f'<circle cx="{cx+6}" cy="{cy}" r="3" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>'
    elif 2 <= g <= 5:
        r = [0, 0, 5, 7, 9, 11][g]
        extra = acc_shape(f'M{cx-r},{cy+r*0.7} C{cx-r},{cy-r*1.2} {cx+r},{cy-r*1.2} {cx+r},{cy+r*0.7} C{cx+r*0.5},{cy+r} {cx-r*0.5},{cy+r} {cx-r},{cy+r*0.7} Z')
        if g == 5:
            extra += f'<circle cx="{cx}" cy="{cy-r*0.6}" r="2" fill="{ACC}"/>'
    elif g == 6:
        extra = acc_shape(f'M{cx-8},{cy+14} C{cx-10},{cy-8} {cx+10},{cy-8} {cx+8},{cy+14} Z') + \
            f'<circle cx="{cx}" cy="{cy-4}" r="2" fill="{ACC}"/>'
    body = um_side(extra, buccal=True) + outline_again(closed_path(UML_PTS)) + txt(16, 8, 'M', 8) + txt(104, 8, 'D', 8) \
        + txt(34, 8, 'paracone', 6) + txt(60, 122, 'buccal view')
    return svg(body, str(g), 120, 138)


def enamel_extension(g):
    drop = [0, 6, 12, 22][g]
    body = um_side('', buccal=True) + outline_again(closed_path(UML_PTS))
    if g:
        body += acc_shape(f'M53,80 C56,{82+drop*0.4} 58,{80+drop} 60,{81+drop} C62,{80+drop} 64,{82+drop*0.4} 67,80 Z')
    body += txt(60, 122, 'buccal view')
    return svg(body, str(g), 120, 138)


# ---------------- LOWER MOLAR, occlusal (buccal up, mesial left) ----------------
# 1 protoconid (MB) · 2 metaconid (ML) · 3 hypoconid (DB) · 4 entoconid (DL) · 5 hypoconulid (D)

def lm_geom(hld=1.0, c6=0.0, c7=0.0):
    pts = [(11, 60), (13, 38), (22, 22), (36, 14), (50, 19)]                 # protoconid, MB groove notch
    pts += [(62, 13), (76, 15)]                                              # hypoconid
    if hld > 0:
        pts += [(84, 22), (88 + 6 * hld, 21), (94 + 11 * hld, 30), (97 + 11 * hld, 46), (95 + 8 * hld, 62)]
    else:
        pts += [(90, 22), (100, 36), (102, 54)]
    if c6 > 0:
        hh, e = 4 + 9 * c6, 3 + 14 * c6
        pts += [(98, 76 - hh), (98 + e * 0.8, 76 - hh * 0.8), (98 + e, 76), (97 + e * 0.8, 76 + hh * 0.8), (95, 76 + hh)]
    pts += [(92, 90), (82, 99), (70, 101)]                                   # entoconid
    if c7 > 0:
        pts += [(64, 101), (58, 103 + 6 * c7), (52, 101)]
    else:
        pts += [(58, 99)]                                                    # lingual groove notch
    pts += [(44, 104), (28, 101), (16, 86)]                                  # metaconid
    return pts


def lm_draw(hld=1.0, c6=0.0, c7=0.0, gp='Y', hl=None, labels=True):
    pts = lm_geom(hld, c6, c7)
    d = closed_path(pts)
    hl = (hl,) if isinstance(hl, str) else (hl or ())
    a, b = {'Y': (48, 62), '+': (55, 55), 'X': (62, 48)}[gp]
    body = crown(d)
    Pd = (90, 57)           # distal pit
    if 'hld' in hl and hld > 0:
        body += tint(d, region([(84, 22), (86, 40), Pd, (98, 62), (106, 64)], [(150, 64), (150, -20), (84, -20)]))
    if 'c7' in hl and c7 > 0:
        body += tint(d, region([(52, 101), (55, 90), (58, 86), (61, 90), (64, 101)], [(64, 150), (52, 150)]))
    body += relief(d, cusps=[(28, 30, 20), (66, 26, 18), (98, 44, 13 * hld), (28, 88, 20), (78, 90, 18),
                             (58, 102, 8 * c7)],
                   fossae=[(55, 58, 18), (19, 58, 8), (90, 57, 9)])
    h6, e6 = 4 + 9 * c6, 3 + 14 * c6
    if 'hld_ref' in hl:
        c = uid('c')
        body += (f'<defs><clipPath id="{c}"><path d="{d}"/></clipPath></defs><g clip-path="url(#{c})">'
                 f'<path d="{region([(84, 22), (86, 40), Pd, (94, 62), (93 + 8 * hld, 63)], [(150, 63), (150, -20), (84, -20)])}" '
                 f'fill="#dbe4ee" fill-opacity="0.8" stroke="#6d84a0" stroke-width="2.4" stroke-dasharray="4 2"/></g>')
    if 'c6' in hl and c6 > 0:
        body += tint_out(d, region([(98, 76 - h6), (93, 72), (92, 80), (95, 76 + h6)], [(150, 76 + h6), (150, 76 - h6)]))
    body += (tri([(28, 24), (36, 40), (44, 54)]) + tri([(66, 20), (64, 38), (62, 54)]) + tri([(28, 94), (36, 76), (44, 62)], 1.6)
             + tri([(80, 96), (74, 78), (66, 62)]))
    body += supp([(20, 36), (26, 46)]) + supp([(20, 80), (26, 72)]) + supp([(76, 24), (74, 34)])
    # grooves
    if a == b:
        cen = [(20, 58), (a, 58), Pd]
    else:
        cen = [(20, 58), (min(a, b), 57), (max(a, b), 59), Pd]
    body += fissure(cen)
    body += fissure([(50, 19), ((50 + a) / 2, 38), (a, 58 if a == b else (57 if a < b else 59))])
    lingual_end = (58, 99) if c7 == 0 else (58, 86)
    body += fissure([(b, 58 if a == b else (59 if b > a else 57)), ((b + 58) / 2, 78), lingual_end])
    if c7 > 0:
        body += fissure([(58, 86), (55, 92), (52, 101)]) + fissure([(58, 86), (61, 92), (64, 101)])
    if hld > 0:
        body += fissure([(84, 22), (86, 40), Pd])
        if c6 > 0:
            body += fissure([Pd, (95, 66), (98, 76 - h6)]) + fissure([Pd, (92, 74), (95, 76 + h6)])
        else:
            body += fissure([Pd, (94, 62), (93 + 8 * hld, 63)])
    else:
        body += fissure([Pd, (94, 70), (96, 82)], 1.0)
    body += fissure([(20, 58), (14, 58)], 1.0)
    body += pit(55, 58, 1.6) + pit(20, 58, 1.3) + pit(*Pd, 1.4)
    body += outline_again(d)
    if labels:
        body += txt(32, 38, '1') + txt(32, 86, '2') + txt(68, 36, '3') + txt(76, 86, '4')
        if hld > 0.3:
            body += txt(98, 46, '5')
        if c6 > 0.4:
            body += txt(98 + e6 * 0.5, 79, '6', 7)
        if c7 > 0.4:
            body += txt(58, 100, '7', 7)
    return body


def groove_pattern(code):
    a, b = {'Y': (48, 62), '+': (55, 55), 'X': (62, 48)}[code]
    body = lm_draw(gp=code)
    if a != b:
        body += acc_line(f'M{min(a,b)},58 L{max(a,b)},58', 4)
    else:
        body += f'<circle cx="{a}" cy="58" r="4" fill="{ACC}"/>'
    return svg(body, code, 124, 128)


def cusp_number(n):
    n = int(n)
    if n == 4:
        body = lm_draw(hld=0)
    elif n == 5:
        body = lm_draw(hl='hld')
    else:
        body = lm_draw(c6=0.6, hl=('hld', 'c6'))
    return svg(body, str(n), 124, 128)


def cusp5_lm(g):
    hld = [0, 0.15, 0.35, 0.6, 0.8, 1.0][g]
    return svg(lm_draw(hld=hld, hl='hld'), str(g), 128, 128)


def cusp6(g):
    c6 = [0, 0.2, 0.4, 0.6, 0.8, 1.0][g]
    return svg(lm_draw(c6=c6, hl='c6'), str(g), 128, 128)


def cusp7(code):
    if code == '1A':
        body = lm_draw() + acc_shape('M52,99 C54,108 62,108 64,99 Z')
    else:
        c7 = {'0': 0, '1': 0.2, '2': 0.45, '3': 0.7, '4': 1.0}[code]
        body = lm_draw(c7=c7, hl='c7')
    return svg(body, code, 124, 132)


def anterior_fovea(g):
    body = lm_draw()
    if g == 1:
        body += acc_line('M15,58 L24,58', 2.5)
    elif g:
        w = [0, 0, 5, 8, 11][g]
        body += (f'<path d="M14,{58-w*1.4} C{18+w*0.9},{58-w} {18+w*0.9},{58+w} 14,{58+w*1.4} C12,{58+w} 12,{58-w} 14,{58-w*1.4} Z" '
                 f'fill="#b9471a" fill-opacity="{0.2+g*0.12}" stroke="{ACC}" stroke-width="1.6"/>')
        body += acc_line(f'M{16+w*0.6},{58-w*1.6} C{22+w*0.9},{58-w*0.5} {22+w*0.9},{58+w*0.5} {16+w*0.6},{58+w*1.6}', 2.6)
    body += txt(4, 61, 'M', 8, MUTE, 'start')
    return svg(body, str(g), 124, 128)


def deflecting_wrinkle(g):
    body = lm_draw()
    path = {
        0: [(32, 94), (34, 78), (36, 64)],
        1: [(32, 94), (34, 78), (36, 64)],
        2: [(32, 94), (36, 76), (44, 64)],
        3: [(32, 94), (36, 74), (48, 64), (62, 66), (70, 72)],
    }[g]
    if g == 0:
        body += ridge(path, 2.5) + line(open_path(path), ACC, 1.2)
    else:
        body += acc_line(open_path(path), 4)
    if g == 1:
        body += f'<ellipse cx="34" cy="79" rx="5" ry="2.2" fill="{ENAMEL}"/>'
    return svg(body, str(g), 124, 128)


def distal_trigonid_crest(g):
    body = lm_draw() + ridge([(38, 26), (42, 40), (44, 52)], 2) + ridge([(38, 92), (42, 78), (44, 64)], 2)
    if g:
        body += acc_line('M44,48 C46,54 46,62 44,68', 4.5)
    return svg(body, str(g), 124, 128)


def mid_trigonid_crest(code):
    body = lm_draw()
    if code == '1A':
        body += acc_line('M26,46 C28,54 28,62 26,70', 3.5)
    elif code == '1B':
        body += acc_line('M32,44 C34,54 34,62 32,72', 4.5)
    return svg(body, code, 124, 128)


# ---------------- LOWER MOLAR, buccal view (protostylid) ----------------
LMB_PTS = [(14, 78), (10, 58), (13, 36), (22, 20), (33, 13), (45, 19), (52, 27), (61, 18), (72, 15),
           (82, 24), (92, 22), (102, 30), (108, 50), (106, 78), (82, 84), (40, 84)]


def protostylid(g):
    d = closed_path(LMB_PTS)
    body = (f'<path d="M22,82 C24,96 28,104 32,110 M88,82 C90,96 92,104 94,110" fill="none" stroke="{INK}" '
            f'stroke-width="1.3" stroke-dasharray="3 2"/>') + crown(d) \
        + relief(d, cusps=[(33, 26, 22), (70, 24, 20), (98, 34, 14)], fossae=[(52, 30, 8), (84, 30, 6), (60, 78, 30)], rim=False)
    gpts = [(52, 27), (52, 46), (52, 64)]
    if g == 0:
        body += fissure(gpts)
    elif g == 1:
        body += fissure(gpts) + f'<circle cx="52" cy="62" r="3" fill="#b9471a" stroke="{ACC}" stroke-width="1.5"/>'
    elif g == 2:
        body += fissure([(52, 27), (52, 44), (50, 56)]) + acc_line('M50,56 C46,60 40,62 34,62', 3)
    elif g in (3, 4, 5):
        body += fissure(gpts)
        reach = {3: 42, 4: 34, 5: 24}[g]
        body += acc_line(f'M52,62 C46,60 {reach+6},58 {reach},{56-(g-3)*7}', 2 + g * 0.5)
    else:
        body += fissure(gpts)
        r = 9 if g == 6 else 13
        body += acc_shape(f'M{34-r},70 C{34-r},{70-2*r} {34+r},{70-2*r} {34+r},70 C{34+r*0.4},{72} {34-r*0.4},{72} {34-r},70 Z')
        if g == 7:
            body += f'<circle cx="34" cy="{70-1.5*r}" r="2.4" fill="{ACC}"/>'
    body += outline_again(d) + txt(16, 8, 'M', 8) + txt(104, 8, 'D', 8) + txt(33, 8, 'protoconid', 6) + txt(60, 124, 'buccal view')
    return svg(body, str(g), 120, 140)


# ---------------- UPPER CANINE, lingual view ----------------
UC_PTS = [(60, 7), (47, 18), (33, 32), (27, 50), (31, 68), (41, 82), (52, 90), (68, 90), (79, 81),
          (88, 62), (93, 44), (86, 30), (73, 18)]


def uc_base(extra=''):
    d = closed_path(UC_PTS)
    return (f'<path d="M46,86 C48,100 54,112 60,118 C66,112 72,100 74,86" fill="#f3eee6" stroke="{INK}" stroke-width="1.5" stroke-dasharray="3 2"/>'
            + crown(d) + relief(d, cusps=[(60, 22, 18), (60, 84, 14)], fossae=[(47, 56, 9, 24), (73, 56, 9, 24)])
            + tri([(60, 12), (59, 44), (60, 76)], 2.4)
            + tri([(35, 38), (39, 60), (48, 80)], 1.4) + tri([(85, 36), (81, 60), (72, 80)], 1.4)
            + tri([(48, 80), (60, 86), (72, 80)], 1.4)
            + extra + outline_again(d))


def mesial_canine_ridge(g):
    extra = ''
    if g:
        w = [0, 3, 5, 7][g]
        extra = f'<path d="{open_path([(34, 36), (38, 60), (50, 82)])}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.75" stroke-linecap="round"/>'
        if g >= 2:
            extra += acc_shape(f'M46,80 C48,{90-g} 58,{90-g} 60,84 Z')
    body = uc_base(extra) + txt(30, 130, 'M', 9) + txt(90, 130, 'D', 9) + txt(60, 130, 'lingual view')
    return svg(body, str(g), 120, 146)


def distal_accessory_ridge(g):
    extra = ''
    if g:
        w = [0, 1.2, 2, 3, 4.5, 6][g]
        ln = [0, 14, 22, 30, 38, 46][g]
        extra = f'<path d="{open_path([(70, 26), (70, 26 + ln * 0.5), (68, 26 + ln)])}" fill="none" stroke="{ACC}" stroke-width="{w}" stroke-opacity="0.8" stroke-linecap="round"/>'
    body = uc_base(extra) + txt(30, 130, 'M', 9) + txt(90, 130, 'D', 9) + txt(60, 130, 'lingual view')
    return svg(body, str(g), 120, 146)


# ---------------- UPPER PREMOLAR, occlusal ----------------
UP_PTS = [(18, 50), (22, 30), (36, 16), (60, 11), (84, 16), (98, 30), (102, 50), (98, 72),
          (86, 92), (60, 102), (34, 92), (22, 72)]


def up_base(extra='', sulcus=None):
    d = closed_path(UP_PTS)
    sul = sulcus or [(26, 55), (40, 57), (60, 56), (80, 57), (94, 55)]
    return (crown(d) + relief(d, cusps=[(60, 26, 28), (60, 86, 24)], fossae=[(28, 55, 9), (92, 55, 9), (60, 56, 14)])
            + tri([(60, 16), (60, 34), (60, 50)], 2) + tri([(60, 96), (60, 80), (60, 64)], 2)
            + fissure(sul) + pit(28, 55, 1.3) + pit(92, 55, 1.3) + extra + outline_again(d)
            + txt(60, 26, 'buccal cusp', 6) + txt(60, 92, 'lingual cusp', 6))


def premolar_accessory_cusps(g):
    extra = ''
    if g:
        r = [0, 3, 5, 7][g]
        for cx, s in ((26 + r, 1), (94 - r, -1)):
            extra += (f'<path d="M{cx},{56-r} C{cx+r},{56-r} {cx+r},{56+r} {cx},{56+r} C{cx-r},{56+r} {cx-r},{56-r} {cx},{56-r} Z" '
                      f'fill="{ACCF}" stroke="{ACC}" stroke-width="1.6"/>')
            extra += line(f'M{cx+s*(r+2)},{56-r-2} L{cx+s*(r+2)},{56+r+2}', ACC, 1.4)
    body = up_base(extra) + txt(10, 60, 'M', 9) + txt(110, 60, 'D', 9)
    return svg(body, str(g), 120, 120)


def distosagittal_ridge(g):
    if g == 0:
        body = up_base()
    else:
        body = up_base(acc_line(open_path([(60, 15), (68, 34), (80, 50), (96, 56)]), 4),
                       sulcus=[(26, 55), (40, 57), (58, 58), (72, 66), (86, 80)])
    body += txt(10, 60, 'M', 9) + txt(110, 60, 'D', 9)
    return svg(body, str(g), 120, 120)


def odontome(g):
    extra = ''
    if g:
        extra = (f'<circle cx="60" cy="57" r="8" fill="{ACCF}" stroke="{ACC}" stroke-width="2"/>'
                 f'<circle cx="60" cy="57" r="2" fill="{ACC}"/>')
    return svg(up_base(extra), str(g), 120, 120)


# ---------------- LOWER PREMOLAR, occlusal (lingual cusp variation) ----------------

def lingual_cusp_variation(code):
    # lingual outline depends on lingual cusp number/size
    top = [(20, 52), (26, 30), (42, 16), (60, 12), (78, 16), (94, 30), (100, 52)]
    if code in ('A', '0'):
        low = [(92, 72), (76, 86), (60, 90), (44, 86), (28, 72)]
    elif code == '1':
        low = [(92, 72), (76, 88), (60, 96), (44, 88), (28, 72)]
    else:
        k = int(code)
        t = (k - 2) / 7
        rm, rd = 1 - 0.6 * t, 0.4 + 0.6 * t
        low = [(92, 72), (80, 86 + 8 * rd), (68, 88), (60, 86), (50, 88), (38, 86 + 8 * rm), (26, 72)]
    pts = top + low
    d = closed_path(pts)
    body = crown(d) + relief(d, cusps=[(60, 30, 30), (44, 84, 12), (76, 84, 12)], fossae=[(32, 58, 9), (88, 58, 9)]) \
        + tri([(60, 16), (60, 36), (60, 52)], 2.5)
    if code not in ('A', '0', '1'):
        body += tint(d, 'M0,64 L120,64 L120,140 L0,140 Z')
    elif code == '1':
        body += tint(d, 'M0,66 L120,66 L120,140 L0,140 Z')
    body += fissure([(28, 58), (44, 62), (60, 62), (76, 62), (92, 58)])
    if code == '0':
        body += f'<circle cx="60" cy="78" r="4" fill="{ACCF}" stroke="{ACC}" stroke-width="1.6"/>'
    if code not in ('A', '0', '1'):
        body += fissure([(60, 62), (60, 76), (60, 86)])
    body += outline_again(d) + txt(60, 32, 'buccal cusp', 6) + txt(10, 56, 'M', 9) + txt(110, 56, 'D', 9)
    return svg(body, code, 120, 118)


# ---------------- UI1 incisal-section outline used for winging / labial convexity ----------------

def winging(code):
    ang = {'1A': (-26, 26), '1B': (-12, 12), '2': (-18, 0), '3': (0, 0), '4': (14, -14)}[code]
    sec = incisal_section(0, 0)
    body = line('M6,52 L114,52', MUTE, 1, 'stroke-dasharray="2 2"')
    for cx, a, flip in ((34, ang[0], 1), (86, ang[1], 1)):
        on = a != 0
        body += (f'<g transform="translate({cx},52) rotate({a}) scale(0.44) translate(-60,-22)">'
                 f'<path d="{sec}" fill="{ACCF if on else ENAMEL}" stroke="{ACC if on else INK}" stroke-width="4"/></g>')
    body += txt(60, 20, 'labial') + txt(60, 84, 'lingual') + txt(60, 98, 'incisal view, both UI1')
    return svg(body, code, 120, 116)


# ===================== V3: orientation + improved traits =====================
import re as _re


def band(pts, widths):
    """Tapered raised ridge along pts (widths per point): orange body, white crest, soft shadow."""
    n = len(pts)
    if isinstance(widths, (int, float)):
        widths = [widths] * n
    L, R = [], []
    for i, (x, y) in enumerate(pts):
        a = pts[max(i - 1, 0)]
        b = pts[min(i + 1, n - 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        l = max((dx * dx + dy * dy) ** 0.5, 1e-6)
        nx, ny = -dy / l, dx / l
        w = widths[i] / 2
        L.append((x + nx * w, y + ny * w))
        R.append((x - nx * w, y - ny * w))
    d = closed_path(L + R[::-1])
    crest = open_path(pts)
    cw = max(min(widths) * 0.35, 0.6)
    return (f'<path d="{d}" fill="#b88f6a" fill-opacity="0.25" transform="translate(1,1.2)"/>'
            f'<path d="{d}" fill="{ACCF}" stroke="{ACC}" stroke-width="1.1" stroke-linejoin="round"/>'
            f'<path d="{crest}" fill="none" stroke="#fff6ee" stroke-width="{cw:.2f}" stroke-linecap="round" stroke-opacity="0.9"/>')


def mound(cx, cy, rx, ry, apex=False, groove=True):
    """A small cusp: orange lobe with a light top, a bounding groove and optional free apex."""
    g = uid('mg')
    out = (f'<defs><radialGradient id="{g}" cx="45%" cy="38%" r="65%"><stop offset="0" stop-color="#fff3e8"/>'
           f'<stop offset="0.55" stop-color="{ACCF}"/><stop offset="1" stop-color="#eea578"/></radialGradient></defs>')
    if groove:
        out += f'<ellipse cx="{cx}" cy="{cy}" rx="{rx+1.6}" ry="{ry+1.6}" fill="none" stroke="#6f6253" stroke-width="0.9"/>'
    out += f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="url(#{g})" stroke="{ACC}" stroke-width="1.3"/>'
    if apex:
        out += f'<circle cx="{cx - rx*0.1:.1f}" cy="{cy - ry*0.45:.1f}" r="1.8" fill="{ACC}"/>'
    return out


def ofs(pts, dx=0, dy=0):
    return [(x + dx, y + dy) for x, y in pts]


# ---------------- incisors: lingual view with relief ----------------
UI_PTS = [(26, 10), (60, 8), (94, 10), (95, 30), (88, 52), (78, 70), (68, 80), (60, 82), (52, 80), (42, 70),
          (32, 52), (25, 30)]


def ui_lingual(extra='', root_extra=''):
    d = closed_path(UI_PTS)
    root = (f'<path d="M46,76 C48,94 52,108 60,116 C68,108 72,94 74,76" fill="#f3eee6" stroke="{INK}" '
            f'stroke-width="1.3" stroke-dasharray="3 2"/>')
    return (root + root_extra + crown(d)
            + relief(d, cusps=[(60, 74, 13), (34, 12, 10), (86, 12, 10)], fossae=[(60, 40, 17, 28)])
            + tri([(29, 14), (33, 40), (46, 68)], 2.2) + tri([(91, 14), (87, 40), (74, 68)], 2.2)
            + tri([(48, 70), (60, 76), (72, 70)], 1.6)
            + extra + outline_again(d))


def interruption_groove(code):
    paths = {
        '0': [],
        'M': [[(46, 64), (49, 78), (52, 96)]],
        'D': [[(74, 64), (71, 78), (68, 96)]],
        'MD': [[(46, 64), (49, 78), (52, 96)], [(74, 64), (71, 78), (68, 96)]],
        'Med': [[(60, 62), (60, 80), (60, 100)]],
    }[code]
    extra = ''
    for p in paths:
        extra += fissure(p, 1.6) + f'<path d="{open_path(p)}" fill="none" stroke="{ACC}" stroke-width="2.4" stroke-linecap="round" stroke-opacity="0.85"/>'
    return svg(ui_lingual(extra) + txt(60, 128, 'crown → root', 7), code, 120, 146)


def tuberculum_dentale(g):
    extra = ''
    if g in (1, 2, 3, 4):
        spec = {1: ([60], 3.4, 12), 2: ([60], 4.6, 16), 3: ([55, 65], 5, 20), 4: ([51, 60, 69], 5.4, 24)}[g]
        xs, w, ln = spec
        for x in xs:
            extra += band([(x, 74), (x + (x - 60) * 0.1, 74 - ln / 2), (x + (x - 60) * 0.15, 74 - ln)], [w, w * 0.7, 0.8])
    elif g == 5:
        extra = mound(60, 68, 9, 7, groove=False)
    elif g == 6:
        extra = mound(60, 64, 11, 11, apex=True, groove=False)
    return svg(ui_lingual(extra), str(g), 120, 140)


UIL_PTS = [(24, 10), (60, 6), (96, 10), (97, 30), (90, 54), (80, 72), (70, 80), (60, 82), (50, 80), (40, 72),
           (30, 54), (23, 30)]


def labial_section(g):
    r = [0, 1, 2, 3, 4, 5, 6][g]
    dd = [-8, -6, -4, -2, 0, 2, 4][g]
    out = (f'M12,24 C10,{16-r} 20,{12-r} 28,{14+max(dd,0)*0.3} C44,{18+dd} 76,{18+dd} 92,{14+max(dd,0)*0.3} '
           f'C100,{12-r} 110,{16-r} 108,24 C112,32 100,40 82,44 C72,46 66,52 60,52 C54,52 48,46 38,44 C20,40 8,32 12,24 Z')
    body = f'<path d="{out}" fill="{ENAMEL}" stroke="{INK}" stroke-width="2"/>'
    if g:
        body += (f'<path d="M12,24 C10,{16-r} 20,{12-r} 28,{14+max(dd,0)*0.3}" fill="none" stroke="{ACC}" stroke-width="{1.5+r*0.6}" stroke-opacity="0.75"/>'
                 f'<path d="M92,{14+max(dd,0)*0.3} C100,{12-r} 110,{16-r} 108,24" fill="none" stroke="{ACC}" stroke-width="{1.5+r*0.6}" stroke-opacity="0.75"/>')
    return body + txt(60, 4, 'labial') + txt(60, 62, 'lingual')


def double_shoveling(g):
    d = closed_path(UIL_PTS)
    body = (f'<path d="M46,78 C48,94 52,108 60,116 C68,108 72,94 74,78" fill="#f3eee6" stroke="{INK}" '
            f'stroke-width="1.3" stroke-dasharray="3 2"/>' + crown(d)
            + relief(d, cusps=[(60, 30, 26)], fossae=[(60, 76, 18)], rim=False)
            + supp([(46, 12), (48, 30)]) + supp([(74, 12), (72, 30)]))
    if g:
        h = [0, 22, 32, 44, 54, 64, 72][g]
        w = [0, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5][g]
        y0 = 78
        body += band([(44, y0), (34, y0 - h * 0.5), (27, y0 - h)], [w, w * 0.85, max(w * 0.4, 1)])
        body += band([(76, y0), (86, y0 - h * 0.5), (93, y0 - h)], [w, w * 0.85, max(w * 0.4, 1)])
    body += outline_again(d)
    body += f'<g transform="translate(0,124)">{labial_section(g)}</g>'
    return svg(body, str(g), 120, 202)


def peg_incisor(g):
    if g == 0:
        pts = [(30, 12), (60, 10), (90, 12), (90, 32), (84, 54), (74, 70), (60, 76), (46, 70), (36, 54), (30, 32)]
    elif g == 1:
        pts = [(38, 20), (60, 18), (82, 20), (82, 36), (78, 54), (70, 68), (60, 72), (50, 68), (42, 54), (38, 36)]
    else:
        pts = [(60, 16), (70, 26), (76, 44), (74, 62), (66, 72), (60, 74), (54, 72), (46, 62), (44, 44), (50, 26)]
    d = closed_path(pts)
    body = (f'<path d="M48,70 C50,90 54,104 60,112 C66,104 70,90 72,70" fill="#f3eee6" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            + crown(d) + relief(d, cusps=[(60, 34, 20)], rim=False))
    if g:
        body += tint(d, 'M0,0 L120,0 L120,120 L0,120 Z', 0.55)
    body += outline_again(d) + txt(60, 126, ['normal', 'reduced', 'peg-shaped'][g])
    return svg(body, str(g), 120, 142)


# ---------------- canine: lingual view ----------------
UC2_PTS = [(56, 6), (44, 18), (32, 30), (27, 46), (30, 64), (40, 80), (52, 89), (68, 89), (80, 80),
           (89, 64), (93, 50), (88, 34), (72, 18)]


def uc2_base(extra=''):
    d = closed_path(UC2_PTS)
    return (f'<path d="M46,84 C48,100 54,112 60,120 C66,112 72,100 74,84" fill="#f3eee6" stroke="{INK}" stroke-width="1.3" stroke-dasharray="3 2"/>'
            + crown(d)
            + relief(d, cusps=[(56, 18, 16), (60, 82, 14)], fossae=[(45, 52, 8, 22), (73, 54, 8, 22)])
            + tri([(56, 10), (58, 44), (60, 76)], 3)
            + tri([(34, 30), (35, 56), (46, 80)], 2) + tri([(86, 36), (84, 60), (74, 80)], 2)
            + extra + outline_again(d))


def mesial_canine_ridge(g):
    extra = ''
    if g:
        w = [0, 4, 5.5, 7][g]
        extra = band([(36, 28), (34, 48), (38, 66), (47, 80)], [w * 0.5, w * 0.8, w, w])
        if g >= 2:
            extra += mound(54, 80, 6 + g, 5 + g * 0.6, groove=False)
    return svg(uc2_base(extra), str(g), 120, 140)


def distal_accessory_ridge(g):
    extra = ''
    if g:
        w = [0, 1.6, 2.6, 3.6, 5, 6.5][g]
        ln = [0, 18, 28, 36, 44, 50][g]
        p = [(76, 24), (75, 24 + ln * 0.5), (72, 24 + ln)]
        extra = band(p, [w * 0.6, w, w * 0.5])
    return svg(uc2_base(extra), str(g), 120, 140)


# ---------------- upper premolar ----------------

def up_base2(extra='', sulcus=None, ends=True):
    d = closed_path(UP_PTS)
    sul = sulcus or [(30, 55), (44, 57), (60, 56), (76, 57), (90, 55)]
    return (crown(d) + relief(d, cusps=[(60, 26, 28), (60, 86, 24)], fossae=[(30, 55, 9), (90, 55, 9), (60, 56, 14)])
            + tri([(60, 16), (60, 34), (60, 50)], 2) + tri([(60, 96), (60, 80), (60, 64)], 2)
            + fissure(sul) + (pit(30, 55, 1.3) + pit(90, 55, 1.3) if ends else '') + extra + outline_again(d))


def premolar_accessory_cusps(g):
    if g == 0:
        body = up_base2()
    else:
        r = [0, 3.5, 5, 7][g]
        sul = [(30 + r, 55), (44, 57), (60, 56), (76, 57), (90 - r, 55)]
        extra = ''
        for cx, s in ((25 + r * 0.6, 1), (95 - r * 0.6, -1)):
            ex = cx + s * (r + 2)
            extra += fissure([(ex, 55), (ex - s * 2, 55 - r - 1), (cx - s * 1, 55 - r - 3)], 0.9)
            extra += fissure([(ex, 55), (ex - s * 2, 55 + r + 1), (cx - s * 1, 55 + r + 3)], 0.9)
            extra += mound(cx, 55, r * 0.75, r, groove=False)
        body = up_base2(extra, sulcus=sul, ends=False)
    return svg(body, str(g), 120, 118)


def distosagittal_ridge(g):
    if g == 0:
        body = up_base2()
    else:
        sul = [(30, 55), (44, 57), (58, 58), (70, 66), (80, 78), (84, 88)]
        body = up_base2(band([(61, 20), (70, 32), (80, 44), (91, 52)], [2.5, 5, 5, 2.5]), sulcus=sul)
    return svg(body, str(g), 120, 118)


def odontome(g):
    extra = mound(60, 56, 7, 7, apex=True) if g else ''
    return svg(up_base2(extra), str(g), 120, 118)


# ---------------- metacone (stronger size steps), parastyle, deflecting wrinkle, protostylid ----------------

def metacone(g):
    me = [0, 0, 0.12, 0.38, 0.68, 1.0][g]
    body = um_draw(me=me, hl='me' if g >= 2 else None)
    if g == 1:
        body += band([(62, 20), (68, 30), (72, 42)], [2, 3.5, 2])
    return svg(body, str(g), 124, 128)


def parastyle(g):
    cx, cy = 46, 48   # buccal surface of the paracone, next to the buccal groove
    extra = ''
    if g == 1:
        extra = f'<ellipse cx="{cx+4}" cy="{cy+2}" rx="3" ry="3.6" fill="#7a3a1a" stroke="{ACC}" stroke-width="1.4"/>'
    elif 2 <= g <= 5:
        rx = [0, 0, 4, 6, 8, 10][g]
        extra = mound(cx, cy, rx * 0.85, rx, apex=(g == 5))
    elif g == 6:
        extra = mound(cx, cy + 4, 7, 12, apex=True) + f'<path d="M{cx-6},{cy+15} C{cx-4},{cy+24} {cx+4},{cy+24} {cx+6},{cy+15}" fill="none" stroke="{INK}" stroke-width="1" stroke-dasharray="2 2"/>'
    body = um_side(extra, buccal=True) + outline_again(closed_path(UML_PTS)) + txt(34, 8, 'paracone', 6) + txt(84, 8, 'metacone', 6)
    return svg(body, str(g), 120, 124)


def enamel_extension(g):
    drop = [0, 6, 12, 22][g]
    body = um_side('', buccal=True) + outline_again(closed_path(UML_PTS))
    if g:
        body += band([(60, 79), (60, 79 + drop * 0.5), (60, 80 + drop)], [12, 7, 1.5])
    return svg(body, str(g), 120, 124)


def carabelli(g):
    loc_body = um_draw(labels=False)
    loc = (f'<g transform="translate(38,110) scale(0.36)">{loc_body}'
           f'<circle cx="26" cy="92" r="14" fill="none" stroke="{ACC}" stroke-width="6"/></g>')
    body = um_side(CARA[g]) + outline_again(closed_path(UML_PTS)) + txt(34, 8, 'protocone', 6) + txt(84, 8, 'hypocone', 6) + loc
    return svg(body, str(g), 120, 170)


def deflecting_wrinkle(g):
    body = lm_draw()
    if g == 0:
        body += band([(32, 96), (34, 80), (37, 64)], [3, 2.4, 1.4])
    elif g == 1:
        body += band([(32, 96), (33, 86), (34, 79), (35, 72), (37, 64)], [3.4, 3, 1.2, 3, 1.6])
    elif g == 2:
        body += band([(32, 96), (35, 80), (42, 68), (50, 63)], [4, 3.6, 3, 1.6])
    else:
        body += band([(32, 96), (35, 80), (44, 67), (56, 64), (66, 68), (72, 74)], [4.4, 4, 3.6, 3.2, 2.6, 1.6])
    return svg(body, str(g), 124, 128)


def protostylid(g):
    d = closed_path(LMB_PTS)
    body = (f'<path d="M22,82 C24,96 28,104 32,110 M88,82 C90,96 92,104 94,110" fill="none" stroke="{INK}" '
            f'stroke-width="1.3" stroke-dasharray="3 2"/>') + crown(d) \
        + relief(d, cusps=[(33, 26, 22), (70, 24, 20), (98, 34, 14)], fossae=[(52, 30, 8), (84, 30, 6), (60, 78, 30)], rim=False)
    gpts = [(52, 27), (52, 46), (52, 64)]
    if g == 0:
        body += fissure(gpts)
    elif g == 1:
        body += fissure(gpts) + f'<ellipse cx="52" cy="64" rx="3" ry="3.6" fill="#7a3a1a" stroke="{ACC}" stroke-width="1.4"/>'
    elif g == 2:   # very slight swelling, short groove running mesially from the buccal groove
        p = [(52, 62), (49, 61), (46, 59)]
        body += fissure(gpts) + fissure(p, 1.0) + acc_line(open_path(p), 1.6)
    elif g in (3, 4, 5, 6):   # positive expression on the mesiobuccal cusp, growing with the grade
        body += fissure(gpts)
        reach = {3: 42, 4: 34, 5: 26, 6: 22}[g]
        p = [(52, 62), ((52 + reach) / 2, 60), (reach, 56 - (g - 3) * 6)]
        if g == 6:   # whole mesiobuccal face swollen: shaded relief bounded by the groove
            body += f'<path d="M22,44 C18,54 26,66 40,68 C46,68 50,65 52,62 C40,60 30,54 22,44 Z" fill="{ACC}" fill-opacity="0.22"/>'
        body += fissure(p, 1.2) + acc_line(open_path(p), 1.8 + (g - 3) * 0.6)
    else:         # most distinctive form: a tubercle
        body += fissure(gpts) + mound(34, 52, 12, 12, apex=True)
    body += outline_again(d) + txt(33, 8, 'protoconid', 6) + txt(70, 8, 'hypoconid', 6)
    return svg(body, str(g), 120, 124)


# ---------------- orientation wrapper (applied in main) ----------------
ORIENT = {
    'winging': None, 'labial_convexity': None, 'shoveling': 'lingual+incisal', 'double_shoveling': 'labial+incisal',
    'interruption_groove': 'lingual', 'tuberculum_dentale': 'lingual', 'peg_incisor': 'labial',
    'mesial_canine_ridge': 'lingual', 'distal_accessory_ridge': 'lingual',
    'carabelli': 'lingual', 'premolar_accessory_cusps': None, 'parastyle': 'buccal', 'enamel_extension': 'buccal', 'protostylid': 'buccal',
}
_STRIP = _re.compile(r'<text[^>]*>(?:M|D|lingual view|buccal view|labial view|M lingual view D|incisal view)</text>')


def orient(svgtxt, kind):
    """Add buccal/lingual (and M/D) orientation labels around one drawing."""
    if kind is None:
        return svgtxt
    m = _re.match(r'<svg [^>]*viewBox="0 0 ([\d.]+) ([\d.]+)"[^>]*>(.*)</svg>$', svgtxt, _re.S)
    w, h, inner = float(m.group(1)), float(m.group(2)), m.group(3)
    lab = _re.search(r'<text[^>]*font-weight="bold"[^>]*>([^<]*)</text>$', inner)
    grade = lab.group(1)
    inner = inner[:lab.start()]
    inner = _STRIP.sub('', inner)
    T = 14                       # top band
    content_h = h - 16           # drawing height without the old grade label
    out = f'<g transform="translate(0,{T})">{inner}</g>'
    mid = T + min(content_h, 110) / 2
    side = (txt(5, mid, 'M', 9, '#555') + txt(w - 5, mid, 'D', 9, '#555'))
    if kind == 'occ':
        out += txt(w / 2, 10, 'BUCCAL', 8.5, '#555') + side + txt(w / 2, T + content_h + 9, 'LINGUAL', 8.5, '#555')
        H = T + content_h + 26
    else:
        head = {'lingual': 'seen from LINGUAL', 'buccal': 'seen from BUCCAL', 'labial': 'seen from LABIAL',
                'lingual+incisal': 'LINGUAL view + incisal', 'labial+incisal': 'LABIAL view + incisal'}[kind]
        out += txt(w / 2, 10, head, 8, '#555') + side
        H = T + content_h + 18
    out += (f'<text x="{w/2}" y="{H-4}" text-anchor="middle" font-family="Arial" font-size="13" '
            f'font-weight="bold" fill="{INK}">{grade}</text>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:g} {H:g}" width="{w:g}" height="{H:g}">{out}</svg>')



# ===================== V4 =====================

def ghost_um(**kw):
    """Dashed outline of a molar with that cusp fully developed, for comparison."""
    pts = um_geom(**kw)[0]
    return f'<path d="{closed_path(pts)}" fill="none" stroke="#999" stroke-width="1" stroke-dasharray="3 2"/>'


def metacone(g):
    me = [0, 0, 0.18, 0.45, 0.72, 1.0][g]
    body = (ghost_um() if g < 5 else '') + um_draw(me=me, hl='me' if g >= 2 else None)
    if g == 1:
        body += band([(62, 20), (68, 30), (72, 42)], [2, 3.5, 2])
    body += txt(62, 120, ['absent', 'ridge only', 'faint cuspule', 'small cusp', 'large cusp', 'very large cusp'][g], 8, '#444')
    return svg(body, str(g), 124, 138)


def hypocone(code):
    hy = {'0': 0, '1': 0, '2': 0.2, '3': 0.4, '3.5': 0.6, '4': 0.8, '5': 1.0}[code]
    body = (ghost_um() if code != '5' else '') + um_draw(hy=hy, hl='hy' if hy > 0 else None)
    if code == '1':
        body += band([(70, 66), (76, 78), (80, 90)], [2, 3.5, 2])
    cap = {'0': 'absent', '1': 'ridge only', '2': 'faint cuspule', '3': 'small cusp', '3.5': 'moderate cusp',
           '4': 'large cusp', '5': 'very large cusp'}[code]
    return svg(body + txt(62, 120, cap, 8, '#444'), code, 124, 138)


def cusp5_um(g):
    c5 = [0, 0.15, 0.35, 0.55, 0.78, 1.0][g]
    body = um_draw(c5=c5, hl='c5' if g else None)
    cap = ['absent', 'faint cuspule', 'trace cuspule', 'small cuspule', 'small cusp', 'medium cusp'][g]
    return svg(body + txt(64, 120, cap, 8, '#444'), str(g), 128, 138)


# upper premolar seen from MESIAL: buccal cusp left, lingual cusp right
UPM_PTS = [(24, 74), (17, 54), (20, 32), (28, 16), (35, 9), (43, 16), (50, 24), (60, 27), (70, 24),
           (78, 18), (85, 15), (93, 24), (100, 42), (99, 60), (94, 74), (60, 79)]


def premolar_accessory_cusps(g):
    r = [0, 3.5, 5, 7][g]
    # occlusal view
    if g == 0:
        occ = up_base2()
    else:
        sul = [(30 + r, 55), (44, 57), (60, 56), (76, 57), (90 - r, 55)]
        extra = ''
        for cx, s_ in ((25 + r * 0.6, 1), (95 - r * 0.6, -1)):
            ex = cx + s_ * (r + 2)
            extra += fissure([(ex, 55), (ex - s_ * 2, 55 - r - 1), (cx - s_ * 1, 55 - r - 3)], 0.9)
            extra += fissure([(ex, 55), (ex - s_ * 2, 55 + r + 1), (cx - s_ * 1, 55 + r + 3)], 0.9)
            extra += mound(cx, 55, r * 0.75, r, groove=False)
        occ = up_base2(extra, sulcus=sul, ends=False)
    out = (txt(60, 9, 'occlusal view', 7.5, '#777') + txt(60, 19, 'BUCCAL', 8.5, '#555')
           + f'<g transform="translate(0,16)">{occ}</g>'
           + txt(60, 128, 'LINGUAL', 8.5, '#555') + txt(5, 72, 'M', 9, '#555') + txt(115, 72, 'D', 9, '#555'))
    # mesial view
    d = closed_path(UPM_PTS)
    mv = (f'<path d="M30,76 C34,96 44,108 52,112 M68,112 C76,108 86,96 90,76" fill="none" stroke="{INK}" stroke-width="1.2" stroke-dasharray="3 2"/>'
          + crown(d) + relief(d, cusps=[(35, 22, 18), (85, 26, 14)], fossae=[(60, 70, 26)], rim=False)
          + tri([(26, 30), (40, 22), (54, 26), (60, 27), (66, 26), (78, 22), (92, 30)], 1.8))
    if g:
        mv += mound(60, 27 - r * 0.35, r * 1.05, r * 0.9, groove=False)
    mv += outline_again(d)
    out += (f'<line x1="6" y1="136" x2="114" y2="136" stroke="#ddd"/>'
            + txt(60, 147, 'seen from MESIAL', 8, '#555')
            + f'<g transform="translate(0,152)">{mv}</g>'
            + txt(16, 250, 'BUCCAL', 7.5, '#555') + txt(104, 250, 'LINGUAL', 7.5, '#555'))
    return svg(out, str(g), 120, 270)




def cusp6(g):
    c6 = [0, 0.15, 0.35, 0.55, 0.8, 1.0][g]
    body = lm_draw(hld=0.8, c6=c6, hl=('hld_ref', 'c6') if g else ('hld_ref',))
    cap = ['absent', 'much smaller than 5', 'smaller than 5', 'equal to 5', 'larger than 5', 'much larger than 5'][g]
    return svg(body + txt(64, 120, cap, 8, '#444'), str(g), 128, 138)


# ===================== V5: anatomist corrections =====================
CARA[6] = acc_shape('M18,70 C14,52 24,38 36,42 C48,46 50,60 46,72')   # pronounced tubercle, apex attached (no free apex)


def lingual_cusp_variation(code):
    """A = no distinct lingual cusp · 0-1 one lingual cusp · 2-7 two (mesial larger -> distal larger) · 8-9 three."""
    top = [(20, 52), (26, 30), (42, 16), (60, 12), (78, 16), (94, 30), (100, 52)]
    cusps = []
    if code == 'A':
        low = [(92, 70), (76, 82), (60, 85), (44, 82), (28, 70)]
    elif code in ('0', '1'):
        s_ = 0.5 if code == '0' else 1.0
        low = [(92, 72), (76, 86), (60, 88 + 8 * s_), (44, 86), (28, 72)]
        cusps = [(60, 82, 6 + 6 * s_)]
    else:
        k = int(code)
        if k <= 7:
            t = (k - 2) / 5
            rm, rd = 1 - 0.7 * t, 0.3 + 0.7 * t
            low = [(92, 72), (80, 86 + 9 * rd), (68, 88), (60, 86), (50, 88), (38, 86 + 9 * rm), (26, 72)]
            cusps = [(40, 82, 6 + 7 * rm), (78, 82, 6 + 7 * rd)]
        else:
            low = [(92, 72), (84, 90), (74, 88), (68, 94), (58, 98), (50, 94), (44, 88), (34, 90), (26, 72)]
            cusps = [(36, 82, 8), (58, 86, 9), (82, 82, 8)]
    d = closed_path(top + low)
    body = crown(d) + relief(d, cusps=[(60, 30, 30)] + [(x, y, r + 4) for x, y, r in cusps], fossae=[(32, 58, 9), (88, 58, 9)]) \
        + tri([(60, 16), (60, 36), (60, 52)], 2.5)
    if code != 'A':
        body += tint_out(d, 'M-10,66 L130,66 L130,140 L-10,140 Z')
    body += fissure([(28, 58), (44, 62), (60, 62), (76, 62), (92, 58)])
    if code not in ('A', '0', '1'):
        k = int(code)
        if k <= 7:
            body += fissure([(60, 62), (60, 76), (60, 86)])
        else:
            body += fissure([(46, 64), (47, 78), (46, 88)]) + fissure([(72, 64), (71, 78), (72, 88)])
    body += outline_again(d) + txt(60, 32, 'buccal cusp', 6)
    n = {'A': 'no lingual cusp'}.get(code) or ('1 lingual cusp' if code in ('0', '1') else
                                             ('3 lingual cusps' if int(code) >= 8 else
                                              ('2: mesial larger' if int(code) <= 3 else ('2: about equal' if int(code) <= 5 else '2: distal larger'))))
    return svg(body + txt(60, 108, n, 8, '#444'), code, 120, 124)


def cusp7(code):
    if code == '1A':   # tipless bulge on the lingual surface of cusp 2 (metaconid)
        body = lm_draw() + mound(40, 102, 8, 4, groove=False)
    else:
        c7 = {'0': 0, '1': 0.2, '2': 0.45, '3': 0.7, '4': 1.0}[code]
        body = lm_draw(c7=c7, hl='c7')
    return svg(body, code, 124, 132)


def mesial_canine_ridge(g):
    extra = ''
    if g:
        w = [0, 4, 5.5, 7][g]
        extra = band([(36, 28), (34, 48), (38, 66), (47, 80)], [w * 0.5, w * 0.8, w, w])
        extra += mound(54, 80, 3 + g * 2.2, 2.5 + g * 1.6, groove=False)   # attachment to the tuberculum dentale
    cap = ['ridges equal', 'weakly attached to TD', 'moderately attached', 'fully attached'][g]
    return svg(uc2_base(extra) + txt(60, 124, cap, 7.5, '#444'), str(g), 120, 140)


# app value for each ASUDAS grade that is not a plain integer (same strings as app/lib/schema/asudas.dart)
CODED = {
    'winging': {'1A': '1 = 1A', '1B': '2 = 1B', '2': '3 = 2', '3': '4 = 3', '4': '5 = 4'},
    'interruption_groove': {'M': '1 = M', 'D': '2 = D', 'MD': '3 = MD', 'Med': '4 = Med'},
    'hypocone': {'3.5': '4 = 3.5', '4': '5 = 4', '5': '6 = 5'},
    'lingual_cusp_variation': {'A': '-1 = A'},
    'groove_pattern': {'X': '1 = X', 'Y': '2 = Y', '+': '3 = +'},
    'cusp7': {'1A': '2 = 1A', '2': '3 = 2', '3': '4 = 3', '4': '5 = 4'},
    'mid_trigonid_crest': {'1A': '1 = 1A', '1B': '2 = 1B'},
}

DESC = {
    'interruption_groove': 'Groove interrupting the lingual marginal ridge(s) or the cingulum, often continuing onto the root: M mesiolingual ridge · D distolingual ridge · MD both · Med middle of the cingulum.',
    'tuberculum_dentale': '1 faint ridging · 2 trace ridging · 3 strong ridging · 4 pronounced ridging · 5 weak tubercle/cuspule · 6 strong cuspule with free apex.',
    'mesial_canine_ridge': '"Bushman canine": 0 mesial and distal marginal ridges equal · 1 mesial ridge larger, weakly attached to the tuberculum dentale · 2 moderately attached · 3 much larger, fully attached.',
    'metacone': 'Distobuccal cusp (cusp 3): 0 absent · 1 ridge, no cuspule · 2 faint cuspule · 3 small · 4 large · 5 very large. (A 3.5 grade is still to be checked in Scott & Irish 2017.)',
    'hypocone': 'Distolingual cusp (cusp 4): 0 absent · 1 faint ridging · 2 faint cuspule · 3 small · 3.5 moderate (interpolated, not on the plaque) · 4 large · 5 very large. Codes as rASUDAS: 3.5→4, 4→5, 5→6.',
    'cusp5_um': 'Metaconule, on the distal border between metacone and hypocone: 1 faint cuspule · 2 trace cuspule · 3 small cuspule · 4 small cusp · 5 medium cusp.',
    'carabelli': 'Lingual surface of the protocone: 1 groove · 2 pit · 3 small Y-shaped depression · 4 large Y depression · 5 small tubercle, no free apex · 6 pronounced tubercle, apex attached · 7 free cusp, unattached apex.',
    'parastyle': 'Buccal surface of the paracone (occasionally metacone); key tooth UM3: 1 pit in/near the buccal groove · 2 small cusp, attached apex · 3 medium cusp, free apex · 4 large, free apex · 5 very large, free apex · 6 free peg-shaped crown fused to the root (paramolar).',
    'enamel_extension': 'Buccal surface: enamel running down from the CEJ toward the root furcation: 1 ≈1 mm · 2 ≈2 mm · 3 ≥4 mm, often into the furcation.',
    'lingual_cusp_variation': 'Lingual cusps of LP3/LP4: A no distinct lingual cusp (to verify) · 0–1 one lingual cusp · 2–7 two lingual cusps (low grades mesial larger, high grades distal larger) · 8–9 three lingual cusps. A is coded −1.',
    'anterior_fovea': 'Depression mesial to the trigonid, bounded mesially by the mesial marginal ridge and distally by the joined mesial ridges of protoconid and metaconid: 1 faint groove → 4 large deep fovea.',
    'deflecting_wrinkle': 'Medial (essential) ridge of the metaconid (cusp 2): 0 straight · 1 straight with a midpoint constriction · 2 deflected distally, not touching cusp 4 · 3 deflected and touching the entoconid (cusp 4).',
    'distal_trigonid_crest': 'Crest at the distal border of the trigonid, joining the distal ridges of protoconid and metaconid across the groove.',
    'mid_trigonid_crest': 'Crest connecting the essential ridges of protoconid and metaconid across the middle of the trigonid. 1A and 1B are the two crest forms on the ASU plaque (exact wording to verify).',
    'protostylid': 'Buccal surface of the protoconid: 1 pit in the buccal groove · 2 buccal groove curves distally · 3 faint secondary groove running mesially · 4 more pronounced · 5 strong · 6 groove across most of the cusp 1 buccal face (weak cusp) · 7 cusp with free apex.',
    'cusp7': 'Metaconulid, on the lingual groove between metaconid (2) and entoconid (4): 1 faint cusp · 1A faint tipless cusp, a bulge on the lingual surface of cusp 2 · 2 small · 3 medium · 4 large.',
    'cusp_number': 'Count of main cusps, not an intensity scale: a lower molar always has cusps 1–4, so 4 = no cusp 5 · 5 = cusp 5 present · 6 = cusp 6 also present (cusp 7 not counted). 1–3 do not exist.',
    'groove_pattern': 'Y cusps 2 and 3 in contact · + cusps 1–4 meet at one point · X cusps 1 and 4 in contact. Codes as rASUDAS: 1 = X, 2 = Y, 3 = +.',
}


TRAITS = [
    # (layer name, file id, tooth/view, grades, drawer, reference status, description per grade)
    ('Winging', 'winging', 'UI1 · incisal view', ['1A', '1B', '2', '3', '4'], winging, 'definition only',
     'Rotation of the two central incisors. 1A bilateral winging >20° · 1B bilateral <20° · 2 one tooth rotated · 3 straight · 4 counter-winging.'),
    ('Labial convexity', 'labial_convexity', 'UI1 · incisal view', ['0', '1', '2', '3', '4'], lambda g: labial_convexity(int(g)), 'definition only',
     'Curvature of the labial face seen from incisal: 0 flat → 4 strongly convex.'),
    ('Shoveling', 'shoveling', 'UI1 · lingual + incisal view', [str(i) for i in range(8)], lambda g: shoveling(int(g)), 'plaque photos',
     'Mesial and distal lingual marginal ridges: 0 none → 6 marked; 7 barrel (ridges meet at the cingulum, mostly UI2).'),
    ('Double shoveling', 'double_shoveling', 'UI1 · labial view', [str(i) for i in range(7)], lambda g: double_shoveling(int(g)), 'definition only',
     'Mesial and distal LABIAL marginal ridges: 0 none → 6 extreme, running the full crown height.'),
    ('Interruption groove', 'interruption_groove', 'UI2 · lingual view', ['0', 'M', 'D', 'MD', 'Med'], interruption_groove, 'definition only',
     'Groove crossing the cingulum/marginal ridge onto the root: M mesial · D distal · MD both · Med on the middle of the cingulum.'),
    ('Tuberculum dentale', 'tuberculum_dentale', 'UI1 · lingual view', [str(i) for i in range(7)], lambda g: tuberculum_dentale(int(g)), 'plaque photo (1–4) + figure',
     'Ridges or tubercle on the cingulum: 1 faint ridge · 2 trace · 3 strong ridges · 4 pronounced · 5 weak cusp · 6 strong cusp with free apex.'),
    ('Peg/reduced incisor', 'peg_incisor', 'UI2 · labial view', ['0', '1', '2'], lambda g: peg_incisor(int(g)), 'definition only',
     '0 normal · 1 reduced in size · 2 peg-shaped (conical).'),
    ('Mesial canine ridge', 'mesial_canine_ridge', 'UC · lingual view', ['0', '1', '2', '3'], lambda g: mesial_canine_ridge(int(g)), 'plaque photo',
     '"Bushman canine": mesial marginal ridge larger than the distal one; from 2 it joins the tuberculum dentale.'),
    ('Distal accessory ridge', 'distal_accessory_ridge', 'UC/LC · lingual view', [str(i) for i in range(6)], lambda g: distal_accessory_ridge(int(g)), 'plaque photos',
     'Ridge between the median ridge and the distal marginal ridge: 1 faint → 5 very pronounced.'),
    ('Premolar accessory cusps', 'premolar_accessory_cusps', 'UP3/UP4 · occlusal view', ['0', '1', '2', '3'], lambda g: premolar_accessory_cusps(int(g)), 'one photo (needs graded reference)',
     'Small cusps at the mesial and/or distal end of the sagittal sulcus, on the marginal ridge BETWEEN the buccal and lingual cusps (neither buccal nor lingual). 0 absent → 3 large.'),
    ('Distosagittal ridge', 'distosagittal_ridge', 'UP3 · occlusal view', ['0', '1'], lambda g: distosagittal_ridge(int(g)), 'plaque + photo',
     '"Uto-Aztecan premolar": a ridge from the buccal cusp tip runs distolingually and deflects the sagittal sulcus.'),
    ('Metacone', 'metacone', 'UM · occlusal view', [str(i) for i in range(6)], lambda g: metacone(int(g)), 'plaque photos',
     'Distobuccal cusp (cusp 3): 0 absent · 1 ridge only · 2 faint cuspule · 3 small · 4 large · 5 very large.'),
    ('Hypocone', 'hypocone', 'UM · occlusal view', ['0', '1', '2', '3', '3.5', '4', '5'], hypocone, 'one figure (needs graded reference)',
     'Distolingual cusp (cusp 4): 0 absent · 1 ridge · 2 faint cuspule · 3 small · 3.5 moderate · 4 large · 5 very large.'),
    ('Cusp 5 (metaconule)', 'cusp5_um', 'UM · occlusal view', [str(i) for i in range(6)], lambda g: cusp5_um(int(g)), 'plaque photos',
     'Extra cusp on the distal border between metacone and hypocone: 1 faint cuspule → 5 medium-sized cusp.'),
    ("Carabelli's trait", 'carabelli', 'UM · lingual view', [str(i) for i in range(8)], lambda g: carabelli(int(g)), 'plaque photos',
     'Lingual surface of the protocone: 1 groove · 2 pit · 3 small Y · 4 large Y · 5 small cusp, no free apex · 6 medium cusp with free apex · 7 large free cusp.'),
    ('Parastyle', 'parastyle', 'UM · buccal view', [str(i) for i in range(7)], lambda g: parastyle(int(g)), 'photos (needs graded reference)',
     'Buccal surface of the paracone: 1 pit · 2 small cusp · 3 medium · 4 large · 5 very large with free apex · 6 peg-like cusp.'),
    ('Enamel extension', 'enamel_extension', 'UM/LM/P · buccal view', ['0', '1', '2', '3'], lambda g: enamel_extension(int(g)), 'definition only',
     'Enamel running down from the CEJ toward the root furcation: 1 ≈1 mm · 2 ≈2 mm · 3 >4 mm, often reaching the furcation.'),
    ('Odontome', 'odontome', 'UP/LP · occlusal view', ['0', '1'], lambda g: odontome(int(g)), 'photo',
     'Small conical cusp in the middle of the occlusal surface (sagittal sulcus).'),
    ('Lingual cusp variation', 'lingual_cusp_variation', 'LP3/LP4 · occlusal view', ['A'] + [str(i) for i in range(10)], lingual_cusp_variation, 'none — PROVISIONAL',
     'Number and size of lingual cusps. A/0/1: none or one lingual cusp; 2–9: two lingual cusps, mesial larger at low grades, distal larger at high grades. NEEDS A REFERENCE.'),
    ('Anterior fovea', 'anterior_fovea', 'LM1 · occlusal view', [str(i) for i in range(5)], lambda g: anterior_fovea(int(g)), 'plaque photo',
     'Mesial triangular depression bounded by a ridge joining protoconid and metaconid: 1 faint groove → 4 large deep fovea.'),
    ('Groove pattern', 'groove_pattern', 'LM · occlusal view', ['X', 'Y', '+'], groove_pattern, 'figure',
     'Y cusps 2 and 3 touch · + cusps 1–4 meet at one point · X cusps 1 and 4 touch.'),
    ('Cusp number', 'cusp_number', 'LM · occlusal view', ['4', '5', '6'], cusp_number, 'figure',
     'Number of cusps: 4 (no hypoconulid) · 5 · 6 (with cusp 6).'),
    ('Deflecting wrinkle', 'deflecting_wrinkle', 'LM1 · occlusal view', ['0', '1', '2', '3'], lambda g: deflecting_wrinkle(int(g)), 'plaque photo + model',
     'Central ridge of the metaconid: 0 straight · 1 straight with a constriction · 2 bent distally · 3 L-shaped, touching the entoconid.'),
    ('Distal trigonid crest', 'distal_trigonid_crest', 'LM · occlusal view', ['0', '1'], lambda g: distal_trigonid_crest(int(g)), 'plaque photo',
     'Crest joining the distal ridges of protoconid and metaconid across the groove.'),
    ('Protostylid', 'protostylid', 'LM · buccal view', [str(i) for i in range(8)], lambda g: protostylid(int(g)), 'plaque + photo series',
     'Buccal surface of the protoconid: 1 pit in the buccal groove · 2 groove bends distally · 3–5 secondary groove growing · 6 small cusp · 7 large cusp with free apex.'),
    ('Cusp 5 (hypoconulid)', 'cusp5_lm', 'LM · occlusal view', [str(i) for i in range(6)], lambda g: cusp5_lm(int(g)), 'plaque photos',
     'Distal cusp (hypoconulid): 0 absent → 5 very large.'),
    ('Cusp 6', 'cusp6', 'LM · occlusal view', [str(i) for i in range(6)], lambda g: cusp6(int(g)), 'figure only (needs graded reference)',
     'Entoconulid, between entoconid and hypoconulid, graded by comparison with cusp 5 (blue, dashed): 1 much smaller · 2 smaller · 3 equal · 4 larger · 5 much larger.'),
    ('Cusp 7', 'cusp7', 'LM · occlusal view', ['0', '1', '1A', '2', '3', '4'], cusp7, 'plaque photo',
     'Metaconulid, on the lingual groove between metaconid and entoconid: 1 faint · 1A tipless cusp · 2–4 growing cusp.'),
    ('Mid-trigonid crest', 'mid_trigonid_crest', 'LM · occlusal view', ['0', '1A', '1B'], mid_trigonid_crest, 'plaque photo',
     'Crest joining the mesial cusps (protoconid–metaconid) across the mesial part of the groove. 1A and 1B: two forms of the crest. PROVISIONAL drawing.'),
]


