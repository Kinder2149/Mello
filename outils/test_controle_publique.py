"""Le contrôle de la version publique refuse bien une photo."""

import io
import sys
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from controle_publique import EMBARQUES, defauts  # noqa: E402


def apk(*noms):
    memoire = io.BytesIO()
    with zipfile.ZipFile(memoire, "w") as archive:
        for nom in noms:
            archive.writestr(EMBARQUES + nom, "essai")
    return memoire


class Controle(unittest.TestCase):
    def test_sans_photo(self):
        self.assertEqual(defauts(apk("assets/grilles.tsv")), [])

    def test_une_photo(self):
        self.assertTrue(defauts(apk("assets/grilles.tsv", "assets/photos/01.jpg")))

    def test_autre_fichier(self):
        self.assertTrue(defauts(apk("rien.txt")))


if __name__ == "__main__":
    unittest.main()
