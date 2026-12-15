"""Checks the catalogue that build.py writes for the app (run: python -m unittest test_catalogue)."""
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SLOT = re.compile(r'^[UL](I1|I2|C|P3|P4|M1|M2|M3)$')
INDIVIDUAL = {'palatine_torus', 'mandibular_torus', 'rocker_jaw'}


class CatalogueTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        assets = os.path.join(cls.tmp.name, 'traits')
        subprocess.run([sys.executable, 'build.py', assets, os.path.join(cls.tmp.name, 'review.html')],
                       cwd=HERE, check=True, capture_output=True)
        cls.assets = assets
        with open(os.path.join(assets, 'traits.json'), encoding='utf-8') as f:
            cls.traits = json.load(f)
        cls.by_id = {t['id']: t for t in cls.traits}

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_count_and_svgs(self):
        self.assertEqual(len(self.traits), 47)
        for t in self.traits:
            for g in t['grades']:
                self.assertIsInstance(g['code'], int, (t['id'], g))
                self.assertEqual(g['svg'], f'assets/traits/svg/{t["id"]}__{g["code"]}.svg')
                path = os.path.join(self.assets, 'svg', f'{t["id"]}__{g["code"]}.svg')
                self.assertTrue(os.path.exists(path), path)

    def test_applies_and_level(self):
        for t in self.traits:
            for slot in t['applies']:
                self.assertRegex(slot, SLOT)
            if t['id'] in INDIVIDUAL:
                self.assertEqual(t['level'], 'individual')
                self.assertEqual(t['applies'], [])
            else:
                self.assertEqual(t['level'], 'tooth')
                self.assertTrue(t['applies'], t['id'])
                for k in t['key_teeth']:
                    self.assertIn(k, t['applies'], t['id'])
        self.assertEqual(self.by_id['up_root_number']['applies'], ['UP3', 'UP4'])
        self.assertEqual(self.by_id['enamel_extension']['applies'], ['UM1', 'UM2', 'UM3', 'LM1', 'LM2', 'LM3'])

    def test_irish_codes(self):
        for t in self.traits:
            codes = {g['code'] for g in t['grades']}
            for key, present in t['irish2020_codes'].items():
                self.assertTrue(set(present) <= codes, (t['id'], present))
        self.assertEqual(self.by_id['hypocone']['irish2020_codes'], {'UM2': [3, 4, 5, 6]})
        self.assertEqual(self.by_id['ui2_variants']['irish2020_codes'], {'UI2': [1, 3]})
        self.assertEqual(self.by_id['cusp_number']['irish2020_codes'], {'LM1': [6], 'LM2': [5, 6]})
        self.assertEqual(self.by_id['metacone']['irish2020_codes'], {})

    def test_renumbered(self):
        yes = {'winging', 'metacone', 'hypocone', 'cusp7', 'mid_trigonid_crest', 'premolar_ridge_mesial',
               'premolar_ridge_distal', 'interruption_groove', 'groove_pattern', 'ui2_variants'}
        for t in self.traits:
            self.assertEqual(t['renumbered'], t['id'] in yes, t['id'])
        self.assertEqual({t['id'] for t in self.traits if t['nominal']},
                         {'interruption_groove', 'groove_pattern', 'ui2_variants'})


if __name__ == '__main__':
    unittest.main()
