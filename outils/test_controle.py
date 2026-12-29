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


if __name__ == "__main__":
    unittest.main()
