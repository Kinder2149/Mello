"""Prouve que le contrôle des grilles refuse chaque faute, et que la fabrication est reproductible.

Usage : python -I outils/test_grilles.py
"""
import os
import sys
import unittest

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import controle_grilles as c
import grilles as fab

# CHIEN en travers, quatre mots accrochés : une grille facile juste.
JUSTE = "chien:0:0:h cie:0:0:v ice:2:0:v nie:4:0:v en:4:2:h"
EXIGES = {m: 10.0 for m in ("chien", "cie", "ice", "nie", "en", "ci", "hi", "che", "ne", "nez")}


def grille(mots=JUSTE, niveau="F", roue="neihc", largeur=None, hauteur=None, numero=1):
    g = c.analyser([str(numero), niveau, roue, "0", "0", mots])
    g["largeur"] = largeur or max(x + (len(m) if s == "h" else 1) for m, x, y, s in g["mots"])
    g["hauteur"] = hauteur or max(y + (len(m) if s == "v" else 1) for m, x, y, s in g["mots"])
    return g


class Controle(unittest.TestCase):
    def refuse(self, regle, g):
        self.assertIn(regle, c.fautes_grille(g, EXIGES))

    def test_grille_juste(self):
        self.assertEqual(c.fautes_grille(grille(JUSTE.replace("en:4:2:h", "en:4:2:h")), EXIGES), set())

    def test_roue(self):
        self.refuse("roue de mauvaise taille pour le niveau", grille(roue="neihcz"))
        self.refuse("mot impossible avec la roue", grille(roue="neihz"))

    def test_mots(self):
        self.refuse("mot hors de la liste exigée", grille(JUSTE.replace("cie:0", "cin:0")))
        self.refuse("mot répété dans la grille", grille(JUSTE + " cie:0:0:v"))
        self.refuse("nombre de mots hors limites", grille("chien:0:0:h cie:0:0:v"))

    def test_cases(self):
        self.refuse("deux lettres dans la même case", grille(JUSTE.replace("ice:2", "nie:2")))
        self.refuse("dimensions annoncées fausses", grille(largeur=9))
        self.refuse("grille trop grande pour un téléphone", grille(JUSTE + " en:12:0:h"))

    def test_suites(self):
        # Deux mots côte à côte forment des suites verticales imprévues.
        self.refuse("suite de lettres qui n'est pas un mot prévu", grille("chien:0:0:h cie:0:1:h"))
        # Deux mots bout à bout se lisent comme un seul.
        self.refuse("suite de lettres qui n'est pas un mot prévu", grille("chien:0:0:h en:5:0:h"))
        # Un mot annoncé mais avalé par un plus long.
        self.refuse("suite de lettres qui n'est pas un mot prévu", grille("chien:0:0:h hi:1:0:h"))

    def test_morceaux(self):
        self.refuse("grille en plusieurs morceaux", grille("chien:0:0:h cie:0:4:h"))

    def test_ligne_mal_formee(self):
        with self.assertRaises(ValueError):
            c.analyser(["1", "F", "neihc", "5", "5", "chien:0:0:d"])

    def test_suite_de_grilles(self):
        un, deux = grille(), grille(numero=2)
        e = c.controler([un, deux], EXIGES, nombre=2)
        for regle in ("grille en double", "roue en double", "mot revenu dans les 10 grilles suivantes"):
            self.assertIn(regle, e)
        self.assertIn("nombre ou numérotation des grilles", c.controler([un], EXIGES))

    def test_vagues(self):
        corsees = [grille(niveau="C", numero=1), grille(niveau="C", numero=2)]
        e = c.controler(corsees, EXIGES, nombre=2)
        for regle in ("la première grille n'est pas facile", "série de 10 mal composée", "deux corsées à la suite"):
            self.assertIn(regle, e)

    def test_rarete(self):
        suite = [grille(numero=i + 1, niveau="F" if i != 1 else "C") for i in range(101)]
        e = c.controler(suite, EXIGES, nombre=101)
        self.assertIn("la rareté ne monte pas d'une centaine à l'autre", e)
        self.assertIn("corsées pas plus rares que les autres", e)

    def test_dix_grilles_plus_tard_refuse_onze_accepte(self):
        vide = lambda n: grille("ne:0:0:h", numero=n)
        regle = "mot revenu dans les 10 grilles suivantes"
        for ecart, refuse in ((10, True), (11, False)):
            autres = [grille(f"{'abcdefghij'[i]}z:0:0:h", numero=i + 2) for i in range(ecart - 1)]
            e = c.controler([vide(1), *autres, vide(ecart + 1)], EXIGES, nombre=ecart + 1)
            self.assertEqual(ecart + 1 in e.get(regle, []), refuse)


class Fabrication(unittest.TestCase):
    def test_reproductible_et_juste(self):
        _, rarete = fab.lire_mots(os.path.join(ICI, "..", "assets"))
        a, b = fab.fabriquer(rarete, 20), fab.fabriquer(rarete, 20)
        self.assertEqual(a, b)
        for g in a:
            self.assertEqual(c.fautes_grille(c.analyser(fab.ligne(g).split("\t")), rarete), set())

    def test_mot_retire_disparait(self):
        _, rarete = fab.lire_mots(os.path.join(ICI, "..", "assets"))
        retire = fab.fabriquer(rarete, 1)[0]["mots"][0][0]
        del rarete[retire]
        self.assertNotIn(retire, {p[0] for g in fab.fabriquer(rarete, 20) for p in g["mots"]})


if __name__ == "__main__":
    unittest.main()
