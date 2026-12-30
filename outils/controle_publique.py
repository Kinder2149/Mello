"""Vérifie qu'un fichier d'installation de la version publique n'a aucune photo.

    python -I outils/controle_publique.py [fichier.apk]
"""

import sys
import zipfile
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
APK = RACINE / "build/app/outputs/flutter-apk/app-publique-release.apk"
EMBARQUES = "assets/flutter_assets/"


def defauts(apk):
    """Les raisons de refuser ce fichier ; liste vide s'il est bon."""
    with zipfile.ZipFile(apk) as archive:
        noms = archive.namelist()
    # Sans les grilles, ce n'est pas le jeu : ne rien y trouver ne prouve rien.
    if EMBARQUES + "assets/grilles.tsv" not in noms:
        return ["ce fichier n'est pas une installation du jeu"]
    photos = sum(n.startswith(EMBARQUES + "assets/photos/") for n in noms)
    # Le nombre seul : les noms des photos de famille ne sont pas affichés.
    return [f"{photos} fichier(s) de assets/photos/ embarqué(s)"] if photos else []


def main():
    apk = Path(sys.argv[1]) if len(sys.argv) > 1 else APK
    if not apk.is_file():
        sys.exit(f"Fichier introuvable : {apk}")
    trouves = defauts(apk)
    if trouves:
        sys.exit("REFUSÉ : " + " ; ".join(trouves))
    print(f"OK : aucune photo dans {apk.name}")


if __name__ == "__main__":
    main()
