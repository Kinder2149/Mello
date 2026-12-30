"""Réduit le Wiktionnaire (kaikki.org) aux entrées utiles, une fois pour toutes.

Usage : python -I outils/extraire.py <raw-wiktextract-data.jsonl.gz> <extrait.jsonl.gz>
"""
import gzip
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun


def mots_utiles(texte):
    return {m[:6] for m in re.findall(r"\w{3,}", texte.lower())}


def traductions_par_sens(e):
    """Nombre de traductions rattachées à chaque sens : signe qu'un sens est courant.
    Le rattachement se fait par numéro de sens, sinon par ressemblance de libellé."""
    sens = [mots_utiles(" ".join(s.get("glosses", [])[-1:])) for s in e.get("senses", [])]
    compte = [0] * len(sens)
    for t in e.get("translations", []):
        i = t.get("sense_index")
        if i is None:
            libelle = mots_utiles(t.get("sense", ""))
            parts = [len(libelle & s) / len(libelle) for s in sens] if libelle else []
            if parts and max(parts) >= 0.6:
                i = parts.index(max(parts)) + 1
        if isinstance(i, int) and 0 < i <= len(sens):
            compte[i - 1] += 1
    return compte


def main(source, sortie, mots=None):
    n = 0
    with gzip.open(sortie, "wt", encoding="utf-8") as out:
        for e in commun.lire_wiktionnaire(source, mots):
            if mots is None and not commun.jouable(e.get("word", "")):
                continue
            garde = {k: e[k] for k in ("word", "lang_code", "pos", "categories") if k in e}
            garde["senses"] = [
                {k: s[k] for k in ("glosses", "tags", "raw_tags", "topics", "categories", "form_of", "alt_of") if k in s}
                for s in e.get("senses", [])
            ]
            for s, complet, n_trad in zip(garde["senses"], e.get("senses", []), traductions_par_sens(e)):
                s["exemples"] = len(complet.get("examples", []))
                s["traductions"] = n_trad
            out.write(json.dumps(garde, ensure_ascii=False) + "\n")
            n += 1
    print(f"{n} entrées écrites")


if __name__ == "__main__":
    main(*sys.argv[1:3])
