"""Le contrôle passe sur un petit jeu sain et échoue sur chaque cas fautif.

Usage : python -I outils/test_controle.py
"""
import gzip
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import construire
import controle

COLONNES = ["Mot", "Lemme", "Cgram", "Genre", "Nombre", "InfoVER", "IsLem"]
LEXIQUE = [
    ["pêche", "pêche", "NOM", "f", "s", "", "1"],
    ["mange", "manger", "VER", "", "s", "ind:pre:3", "0"],
    ["putain", "putain", "NOM", "f", "s", "", "1"],
    ["sncf", "sncf", "NOM", "f", "s", "", "1"],
]


def entree(mot, pos, tags=(), categories=()):
    return {"word": mot, "lang_code": "fr", "pos": pos, "categories": list(categories),
            "senses": [{"glosses": ["x"], "tags": list(tags)}]}


class Controle(unittest.TestCase):
    def lancer(self, mot, definition="Un sens.", acceptes=None):
        with tempfile.TemporaryDirectory() as d:
            def ecrire(nom, lignes):
                with open(os.path.join(d, nom), "w", encoding="utf-8") as f:
                    f.write("".join("\t".join(l) + "\n" for l in lignes))
            ecrire("lexique.tsv", [[f"{i}_{c}" for i, c in enumerate(COLONNES)]] + LEXIQUE)
            ecrire("mots_exiges.tsv", [[controle.commun.cle(mot), mot, "2.0"]])
            ecrire("mots_acceptes.tsv", [[controle.commun.cle(mot), acceptes or mot]])
            ecrire("definitions.tsv", [[mot, definition]] if definition else [])
            wikt = os.path.join(d, "w.jsonl.gz")
            with gzip.open(wikt, "wt", encoding="utf-8") as f:
                for e in (entree("pêche", "noun"), entree("mange", "verb"),
                          entree("putain", "noun", tags=["vulgar"]),
                          entree("sncf", "noun", categories=["Sigles en français"])):
                    f.write(json.dumps(e) + "\n")
            return set(controle.controler(os.path.join(d, "lexique.tsv"), wikt, d, {"interdit"})[2])

    def test_mot_sain(self):
        self.assertEqual(self.lancer("pêche"), set())

    def test_sans_definition(self):
        self.assertIn("sans définition", self.lancer("pêche", definition=None))

    def test_absent_des_acceptes(self):
        self.assertIn("absent des mots acceptés", self.lancer("pêche", acceptes="autre"))

    def test_verbe_conjugue(self):
        self.assertIn("verbe conjugué ou forme qui n'est pas de base", self.lancer("mange"))

    def test_grossier(self):
        self.assertIn("grossier ou injurieux", self.lancer("putain"))

    def test_sigle(self):
        self.assertIn("nom propre ou sigle", self.lancer("sncf"))


def sens(texte, exemples=0, traductions=0, **marques):
    return {"glosses": [texte], "exemples": exemples, "traductions": traductions, **marques}


class Selection(unittest.TestCase):
    def definir(self, mot, *natures, freq=None):
        entrees = [{"word": mot, "pos": pos, "senses": list(s)} for pos, *s in natures]
        return construire.definitions(mot, entrees, freq or {pos: 1 for pos, *_ in natures})

    def test_specialite_tres_traduite(self):
        d, _ = self.definir("souris", ("noun", sens("Petit rongeur.", 4, 139),
                                       sens("Commande d’ordinateur.", 1, 38, topics=["computing"]),
                                       sens("Cartilage du naseau.", 1, raw_tags=["Vétérinaire"])))
        self.assertEqual(d, ["Petit rongeur.", "Commande d’ordinateur."])

    def test_sens_vieilli_et_regional_ecartes(self):
        d, _ = self.definir("rôle", ("noun", sens("Rouleau de papier.", 0, 17, raw_tags=["Autrefois"]),
                                     sens("Sens local.", 9, raw_tags=["Québec"]),
                                     sens("Personnage joué.", 3, 10)))
        self.assertEqual(d, ["Personnage joué."])

    def test_nature_rare_apres(self):
        d, _ = self.definir("mignon", ("adj", sens("Gracieux.", 4)), ("noun", sens("Race de canard.", 3)),
                            freq={"adj": 50, "noun": 2})
        self.assertEqual(d, ["Gracieux."])

    def test_seulement_hors_d_usage(self):
        _, actuel = self.definir("lice", ("noun", sens("Vieux sens.", tags=["obsolete"])))
        self.assertFalse(actuel)

    def test_injure_nette_et_ses_formes(self):
        wikt = {"putain": [{"senses": [sens("x", tags=["vulgar"])]}],
                "vache": [{"senses": [sens("Animal."), sens("x", tags=["offensive"])]}]}
        formes = {"putain", "putains", "vache"}
        self.assertEqual(construire.mots_crus(wikt, formes, {"putains": {"putain"}}), {"putain", "putains"})


if __name__ == "__main__":
    unittest.main()
