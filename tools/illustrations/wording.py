# Grade definitions, breakpoints and notes shown in the app.
# They paraphrase the published scoring standards (Turner et al. 1991; Scott & Irish 2017
# and the other sources named in each trait); they are not quotations. Keep them short,
# written for someone holding the tooth, and keep the source of each trait in build.py.

W = {
    'winging': dict(g={
        '1A': 'Both central incisors turn mesiolingually and the angle between them is more than 20°.',
        '1B': 'Both central incisors turn mesiolingually, but the angle between them is under 20°.',
        '2': 'Only one of the two central incisors is turned.',
        '3': 'Both incisors sit flat along the line of the arch.',
        '4': 'One or both incisors turn the other way, distolingually (counter-winging).'},
        bp='Bilateral winging (1A and 1B together).',
        note='Scott & Irish (2017) also describe a scale based on the angle between the two incisors '
             '(0 at 180° or more, 1 at 160–180°, 2 at 135–159°, 3 under 135°). The app keeps the Turner scale, '
             'which is the one used in published frequency tables.'),
    'labial_convexity': dict(g={
        '0': 'The labial face is flat when seen from the incisal edge.',
        '1': 'The labial face has a faint curve.',
        '2': 'The labial face has a weak curve.',
        '3': 'The labial face has a moderate curve.',
        '4': 'The labial face has a strong curve.',
        '5': 'A very strong curve, as seen in early hominins. This grade is not on the plaque.'},
        bp='Not given in the book.'),
    'shoveling': dict(g={
        '0': 'The lingual face is more or less flat. The plaque still shows very faint ridges.',
        '1': 'You can see the mesial and distal marginal ridges, but they are faint.',
        '2': 'The ridges stand out more and run further down toward the cingulum.',
        '3': 'The ridges nearly meet at the cingulum.',
        '4': 'Well developed ridges that come together at the cingulum.',
        '5': 'Stronger ridges that meet at the cingulum.',
        '6': 'Strong ridges that meet at the cingulum and almost fold over the lingual fossa.',
        '7': 'More than grade 6. On UI2 the crown looks like a barrel, with the ridges meeting near the incisal edge.'},
        bp='2+ or 3+. Leave it unscored once a quarter to a third of the crown has worn away.'),
    'double_shoveling': dict(g={
        '0': 'The labial face is smooth.',
        '1': 'Very faint ridging, usually easier to see on the mesial side.',
        '2': 'Faint ridges, a little clearer than in grade 1.',
        '3': 'You can feel the ridges with a fingertip.',
        '4': 'The ridges cover at least half the height of the crown.',
        '5': 'The ridges run all the way from the incisal edge to the cervical line.',
        '6': 'Very strong mesial and distal ridges on the labial face.'},
        bp='2+.'),
    'interruption_groove': dict(g={
        '0': 'No groove cuts the marginal ridges or the cingulum.',
        'M': 'A groove cuts across the mesial marginal ridge.',
        'D': 'A groove cuts across the distal marginal ridge.',
        'MD': 'Both marginal ridges are cut by a groove.',
        'Med': 'The groove crosses the middle of the cingulum and may carry on down the root.'},
        bp='Any groove counts as present.'),
    'tuberculum_dentale': dict(g={
        '0': 'The cingulum is smooth, with no ridges.',
        '1': 'A single faint ridge.',
        '2': 'Two faint ridges, or one moderate one.',
        '3': 'One moderate ridge with a faint one, or a single strong ridge.',
        '4': 'Two moderate ridges, or one faint and one strong.',
        '5': 'One moderate ridge and one strong ridge.',
        '6': 'Two strong ridges, or three faint or moderate ones.'},
        bp='2+.', note='The same scale is used on UI1 and UI2.'),
    'ui2_variants': dict(g={
        '0': 'UI2 has its usual shape and size.',
        '1': 'Usual shape, but small: less than half as wide as UI1.',
        '2': 'UI2 never formed (congenital absence).',
        '3': 'A peg: a small cone, usually with nothing else on it.',
        '4': 'A talon cusp, built like a tuberculum dentale but much bigger.',
        '5': 'Triform: a large lingual structure that reaches from the cingulum up to the incisal edge.',
        '6': 'Some other odd shape not covered above.'},
        bp='These forms are not a ranked scale. Report them together or one by one.'),
    'midline_diastema': dict(g={
        '0': 'The gap between the two UI1s is under 0.5 mm.',
        '1': 'The gap is 0.5 mm or wider.'},
        bp='Presence. Measure with needle-point calipers halfway between the neck and the incisal edge.'),
    'mesial_canine_ridge': dict(g={
        '0': 'The mesial and distal lingual ridges are the same size, and neither is joined to the tuberculum dentale.',
        '1': 'The mesial ridge is bigger than the distal one and only loosely joined to the tuberculum dentale.',
        '2': 'The mesial ridge is bigger and moderately joined to the tuberculum dentale.',
        '3': 'The mesial ridge is much bigger and fully merges with the tuberculum dentale.'},
        bp='1+.'),
    'distal_accessory_ridge': dict(g={
        '0': 'No ridge between the distal marginal ridge and the central ridge.',
        '1': 'A very faint ridge. You will only see it on unworn teeth, and the upper canine plaque has no example.',
        '2': 'A slight ridge.',
        '3': 'A moderate ridge.',
        '4': 'A strong ridge.',
        '5': 'A very strong ridge.'},
        bp='2+.'),
    'lc_root_number': dict(g={
        '1': 'A single root. It may carry grooves between its buccal and lingual halves.',
        '2': 'Two roots: the buccal and lingual parts are separate for at least a quarter to a third of the root length.'},
        bp='Any two separate roots.'),
    'premolar_ridge_mesial': dict(g={
        '0': 'No accessory ridge on the mesial slope of the buccal cusp.',
        'T': 'A short ridge that stops before it reaches the sagittal sulcus.',
        '1': 'A faint ridge that runs unbroken down to the sagittal sulcus.',
        '2': 'A thin, unbroken ridge.',
        '3': 'A fairly thick, unbroken ridge.',
        '4': 'A thick, unbroken ridge.'},
        bp='2+.'),
    'premolar_ridge_distal': dict(g={
        '0': 'No accessory ridge on the distal slope of the buccal cusp.',
        'T': 'A short ridge that stops before it reaches the sagittal sulcus.',
        '1': 'A faint ridge that runs unbroken down to the sagittal sulcus.',
        '2': 'A thin, unbroken ridge.',
        '3': 'A fairly thick, unbroken ridge.',
        '4': 'A thick, unbroken ridge.'},
        bp='2+.'),
    'premolar_accessory_cusps': dict(g={
        '0': 'No extra cusp.',
        '1': 'A clear mesial accessory cusp, with a tip you can feel.',
        '2': 'A clear distal accessory cusp.',
        '3': 'Both a mesial and a distal accessory cusp.'},
        bp='Any accessory cusp, as long as grooves set it apart from both main cusps.'),
    'distosagittal_ridge': dict(g={
        '0': 'Not present.',
        '1': 'The buccal cusp is twisted strongly toward distal. A ridge runs from it to the distal margin, with a pit or sulcus next to the ridge.'},
        bp='Presence.'),
    'odontome': dict(g={
        '0': 'Not present.',
        '1': 'A small spike of enamel stands in the central sulcus.'},
        bp='Presence.'),
    'up_root_number': dict(g={
        '1': 'One root. Grooves may mark the root cones, but they never separate.',
        '2': 'Two roots, buccal and lingual, apart for a quarter to a third of the root length.',
        '3': 'Three roots: the buccal root is split in two and there is one lingual root.'},
        bp='Two or three roots.'),
    'lingual_cusp_variation': dict(g={
        '0': 'One lingual cusp (plaque grade 0).',
        '1': 'One lingual cusp (plaque grade 1).',
        '2': 'Two lingual cusps; the mesial one is much the bigger (plaque grade 2).',
        '3': 'Two lingual cusps (plaque grade 3).',
        '4': 'Two lingual cusps (plaque grade 4).',
        '5': 'Two lingual cusps of about the same size (plaque grade 5).',
        '6': 'Two lingual cusps (plaque grade 6).',
        '7': 'Two lingual cusps; the distal one is bigger (plaque grade 7).',
        '8': 'Three lingual cusps (plaque grade 8).',
        '9': 'Three lingual cusps (plaque grade 9).'},
        bp='Plaque grades 2–9, that is, two or three lingual cusps.',
        note='The book also gives a short count: 1 cusp for plaque grades 0–1, 2 cusps for 2–7, 3 cusps for 8–9. '
             'The app stores the plaque grade and the Excel file works out the count.'),
    'tomes_root': dict(g={
        '0': 'The mesial face of the root has a shallow groove or none.',
        '1': 'A shallow V-shaped groove between the root cones.',
        '2': 'A deeper V-shaped groove.',
        '3': 'A deep groove that runs along at least a third of the root.',
        '4': 'Deep grooves on both the mesial and the distal faces of the root.',
        '5': 'The root has split: a large buccal root and a smaller mesiolingual one.'},
        bp='Only grade 5 is a real second root. Grades 1–3 are grooves.'),
    'metacone': dict(g={
        '0': 'No metacone.',
        '1': 'Only a ridge where the metacone would sit, with no free tip.',
        '2': 'A faint cuspule with its own free tip.',
        '3': 'A weak cusp.',
        '3.5': 'Halfway between grades 3 and 4.',
        '4': 'A large cusp.',
        '5': 'A very large cusp, the size of a big UM1 hypocone.'},
        bp='Not given in the book.'),
    'hypocone': dict(g={
        '0': 'No hypocone: the tooth has three cusps.',
        '1': 'Just a faint outline on the distolingual side of the trigon.',
        '2': 'A small cone-shaped cuspule with a free tip.',
        '3': 'Smaller than usual but with its normal oval shape and a free tip.',
        '3.5': 'Still reduced, but moderate rather than slight.',
        '4': 'A well formed hypocone.',
        '5': 'A very large hypocone, as big as the trigon cusps or bigger.'},
        bp='Scott & Turner (1997) count grades 0–1 (a three-cusped UM2) so that their figures can be compared with '
           "studies that use Dahlberg's standard. To estimate how often upper molars have four cusps, use grades 2–6 instead.",
        note='The book numbers the plaque grades 0–6 (3.5 becomes 4, 4 becomes 5, 5 becomes 6). Those are the codes the app '
             'stores, and it shows the plaque grade next to each one.'),
    'bifurcated_hypocone': dict(g={
        '0': 'The hypocone is in one piece.',
        '1': 'A clear groove splits the hypocone into two parts of roughly the same size.'},
        bp='Grade 1.'),
    'cusp5_um': dict(g={
        '0': 'Not present. A single vertical groove runs down the distal face between the hypocone and the metacone.',
        '1': 'A slight conule.',
        '2': 'A trace conule.',
        '3': 'A small cuspule.',
        '4': 'A small cusp.',
        '5': 'A medium-sized cusp.'},
        bp='1+. Leave worn teeth unscored.',
        note='The book lists grade 1 as "slight" and grade 2 as "trace". The app keeps that order.'),
    'protoconule': dict(g={
        '0': 'Not present.',
        '1': 'A tubercle on the mesial marginal ridge, joined to the protocone.'},
        bp='Presence.'),
    'mesial_accessory_tubercle': dict(g={
        '0': 'Not present.',
        '1': 'A tubercle on the mesial marginal ridge, sitting between the protoconule and the mesial paracone tubercle.'},
        bp='Presence.'),
    'mesial_paracone_tubercle': dict(g={
        '0': 'Not present.',
        '1': 'A tubercle on the mesial marginal ridge, joined to the paracone.'},
        bp='Presence.'),
    'carabelli': dict(g={
        '0': 'The lingual face of the protocone is smooth, with no groove or pit.',
        '1': 'A vertical groove with a slight bulge on its distal side.',
        '2': 'A pit.',
        '3': 'A small Y-shaped hollow, clearer than grades 1 and 2.',
        '4': 'The biggest form that still has no free tip: a large Y, sometimes called a "bird wing".',
        '5': 'A small tubercle with a free tip.',
        '6': 'A medium tubercle with a free tip.',
        '7': 'A large tubercle with a free tip.'},
        bp='Some authors count 2+. Scott & Turner (1997) count 5–7.'),
    'parastyle': dict(g={
        '0': 'The buccal faces of the paracone and metacone are smooth.',
        '1': 'A small pit close to the buccal groove.',
        '2': 'A small cusp with no free tip.',
        '3': 'A medium cusp with a free tip.',
        '4': 'A large cusp with a free tip.',
        '5': 'A very large cusp that may spread over both buccal cusps.',
        '6': 'A small peg-shaped crown fused to the root of UM2 or UM3 (paramolar tubercle).'},
        bp='2+.'),
    'enamel_extension': dict(g={
        '0': 'The enamel border at the neck runs straight.',
        '1': 'The enamel dips about 1 mm toward the root fork.',
        '2': 'The enamel dips about 2 mm toward the root fork.',
        '3': 'The enamel dips 4 mm or more toward the root fork.'},
        bp='2+. Enamel pearls are a different trait and do not count here.'),
    'um_root_number': dict(g={
        '1': 'One root. Only grooves mark the root cones.',
        '2': 'Two roots: one stands free and the other two are fused.',
        '3': 'Three roots, each free for at least a quarter to a third of the root length.'},
        bp='A three-rooted UM2. You can score it from the sockets when thin bone clearly separates three roots.'),
    'prm_m3': dict(g={
        '0': 'The third molar is there and looks normal.',
        '1': 'Reduced: about half the usual size, still with two or more cusps.',
        '2': 'A peg with a single cusp.',
        '3': 'The third molar never formed (congenital absence).'},
        bp='Record each form. Comparisons often lump them together. Score absence only in adults, 20 years or older.'),
    'anterior_fovea': dict(g={
        '0': 'Not present.',
        '1': 'A faint hollow, with a weak mesial marginal ridge.',
        '2': 'The trigonid ridges and the marginal ridge are more developed.',
        '3': 'Strong trigonid ridges and a well formed marginal ridge enclose a clear fovea.',
        '4': 'Strong ridges around a sharply defined fovea.'},
        bp='3–4.'),
    'groove_pattern': dict(g={
        'X': 'Cusps 1 and 4 touch.',
        'Y': 'Cusps 2 and 3 touch.',
        '+': 'Cusps 1, 2, 3 and 4 all meet at a single point.'},
        bp='How often LM2 shows the Y pattern.'),
    'cusp_number': dict(g={
        '4': 'Four cusps, with no hypoconulid.',
        '5': 'Five cusps.',
        '6': 'Six cusps: cusp 6 is present.'},
        bp='Six cusps on LM1; five or more on LM2.'),
    'cusp5_lm': dict(g={
        '0': 'No hypoconulid: the tooth has four cusps.',
        '1': 'A trace of a hypoconulid.',
        '2': 'A slight hypoconulid.',
        '3': 'A moderate hypoconulid.',
        '4': 'A strong hypoconulid.',
        '5': 'A very large hypoconulid.'},
        bp='1+: a hypoconulid of any size makes the tooth five-cusped. Scott & Turner (1997) look at the other side and '
           'report how often LM1 and LM2 have four cusps, which shows how far a group has moved from the five-cusped '
           'lower molar of hominoids and early hominins.',
        note='Also called cusp 5 (Gregory & Hellman) or hypoconulid (Osborn).'),
    'cusp6': dict(g={
        '0': 'Not present.',
        '1': 'Cusp 6 is less than half the size of cusp 5.',
        '2': 'Cusp 6 is about half the size of cusp 5.',
        '3': 'Cusps 5 and 6 are about the same size.',
        '4': 'Cusp 6 is a little bigger than cusp 5.',
        '5': 'Cusp 6 is much bigger than cusp 5.'},
        bp='1+. Score it only when cusp 5 is present.'),
    'cusp7': dict(g={
        '0': 'No extra cusp between cusps 2 and 4.',
        '1': 'A small wedge-shaped cusp between cusps 2 and 4.',
        '1A': 'No wedge, but a groove on the lingual face of cusp 2.',
        '2': 'A clear but small cusp.',
        '3': 'A medium cusp.',
        '4': 'A large cusp.'},
        bp='1+, leaving out 1A.'),
    'deflecting_wrinkle': dict(g={
        '0': 'The central ridge of the metaconid runs straight to the central fossa.',
        '1': 'The ridge is straight but pinched in at its middle.',
        '2': 'The ridge bends at its middle toward the central fossa, but does not reach the hypoconid.',
        '3': 'The ridge bends sharply at its middle and reaches the hypoconid.'},
        bp='2+.'),
    'distal_trigonid_crest': dict(g={
        '0': 'Not present.',
        '1': 'The distal ridges of the protoconid and the metaconid join up across the groove between them.'},
        bp='Presence.'),
    'mid_trigonid_crest': dict(g={
        '0': 'Not present.',
        '1A': 'A crest links the tips of the protoconid and metaconid, as in the first form on the plaque.',
        '1B': 'A crest links the tips of the protoconid and metaconid, as in the second form on the plaque.'},
        bp='Presence.',
        note='The book does not say in words how 1A differs from 1B. Compare the tooth with the plaque.'),
    'protostylid': dict(g={
        '0': 'The buccal face has no pit and nothing raised on it.',
        '1': 'A pit, small or large, in the buccal groove at about mid-crown, between the protoconid and the hypoconid.',
        '2': 'A very slight bulge, with a groove that leaves the buccal groove and runs toward mesial.',
        '3': 'A slight raised form on the mesiobuccal cusp.',
        '4': 'A moderate raised form on the mesiobuccal cusp.',
        '5': 'A strong raised form on the mesiobuccal cusp.',
        '6': 'A very strong raised form on the mesiobuccal cusp.',
        '7': 'The fullest form: a tubercle.'},
        bp='Not given in the book.'),
    'lm_root_number': dict(g={
        '1': 'One root: the mesial and distal roots are fused on the buccal side, the lingual side or both (C-shaped).',
        '2': 'Two roots, free for at least a quarter to a third of the root length.'},
        bp='Roots fused all the way to the tip count as one root.'),
    'three_rooted_lm': dict(g={
        '1': 'A single root.',
        '2': 'Two roots, mesial and distal.',
        '3': 'Three roots: there is an extra, smaller root on the distolingual side.'},
        bp='A distolingual root is present. A distal root that is only split halfway does not count.'),
    'torsomolar_angle': dict(g={
        '0': 'LM3 lines up with LM1 and LM2, turned less than 10°.',
        '1': 'LM3 is turned 10° or more, toward buccal or toward lingual.'},
        bp='Presence. Score only fully erupted LM3s with finished roots, and not when crowding or drift explains the turn.'),
    'palatine_torus': dict(g={
        '0': 'Not present.',
        '1': 'Small: raised 1–2 mm.',
        '2': 'Medium: raised 2–5 mm.',
        '3': 'Marked: raised 5–10 mm and covering more of the palate.',
        '4': 'Very marked: more than 10 mm high and wide.'},
        bp='Not given in the book.'),
    'mandibular_torus': dict(g={
        '0': 'Not present. Check by running a finger along the bone.',
        '1': 'Small: a slight swelling below LC and LP1.',
        '2': 'Medium: bigger, sometimes split into two small lobes.',
        '3': 'Marked: it runs from LC to LM1.',
        '4': 'Very marked: it runs from LC to LM2, and the lobes almost meet.'},
        bp='2+. Do not mistake pleated thickening of the alveolar bone for a torus.'),
    'rocker_jaw': dict(g={
        '0': 'The mandible sits steady on a flat table.',
        '1': 'Almost a rocker: it rocks for about a second after a push.',
        '2': 'A rocker: the lower border is curved enough that it keeps rocking for more than a second.'},
        bp='1+. Score adults only.'),
}


def apply(traits):
    """Replace the working texts in build.TRAITS with the wording above."""
    for t in traits:
        w = W.get(t['id'])
        if not w:
            raise KeyError(f'no wording for {t["id"]}')
        grades = []
        for grade, _ in t['grades']:
            if grade not in w['g']:
                raise KeyError(f'{t["id"]}: no wording for grade {grade}')
            grades.append((grade, w['g'][grade]))
        if set(w['g']) != {g for g, _ in t['grades']}:
            raise KeyError(f'{t["id"]}: wording has grades the scale does not')
        t['grades'] = grades
        t['book_breakpoint'] = w['bp']
        t['note'] = w.get('note')
