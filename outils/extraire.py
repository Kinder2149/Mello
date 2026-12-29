"""Réduit le Wiktionnaire (kaikki.org) aux entrées utiles, une fois pour toutes.

Usage : python -I outils/extraire.py <raw-wiktextract-data.jsonl.gz> <extrait.jsonl.gz>
"""
import gzip
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun


def main(source, sortie):
    n = 0
    with gzip.open(sortie, "wt", encoding="utf-8") as out:
        for e in commun.lire_wiktionnaire(source):
            if not commun.jouable(e.get("word", "")):
                continue
            garde = {k: e[k] for k in ("word", "lang_code", "pos", "categories") if k in e}
            garde["senses"] = [
                {k: s[k] for k in ("glosses", "tags", "raw_tags", "topics", "categories", "form_of", "alt_of") if k in s}
                for s in e.get("senses", [])
            ]
            out.write(json.dumps(garde, ensure_ascii=False) + "\n")
            n += 1
    print(f"{n} entrées écrites")


if __name__ == "__main__":
    main(*sys.argv[1:3])
