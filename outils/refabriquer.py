"""Après un ajout dans exclus.txt ou corrections.tsv : refait les listes, les grilles,
les pages de relecture, puis contrôle tout.

Usage : python -I outils/refabriquer.py <dossier des sources>
"""
import os
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)


def main(sources):
    lexique = os.path.join(sources, "lexique", "Lexique4.tsv")
    extrait = os.path.join(sources, "kaikki", "extrait.jsonl.gz")
    brut = os.path.join(sources, "kaikki", "raw-wiktextract-data.jsonl.gz")
    assets = os.path.join(RACINE, "assets")
    for script, *arguments in (("construire.py", lexique, extrait, RACINE), ("grilles.py", RACINE),
                               ("bonus.py", lexique, extrait, brut, RACINE),
                               ("controle.py", lexique, brut, assets), ("controle_grilles.py", assets),
                               ("controle_bonus.py", assets)):
        print(f"--- {script}", flush=True)
        code = subprocess.call([sys.executable, "-I", os.path.join(ICI, script), *arguments])
        if code:
            return code
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
