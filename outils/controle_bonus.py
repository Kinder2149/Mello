"""Contrôle des mots bonus : au plus 5 % sans définition, mots cités corrigés.

Relit les fichiers de l'application, sans se fier à la fabrication.
Usage : python -I outils/controle_bonus.py <dossier assets>
"""
import collections
import itertools
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import commun

SEUIL = 5.0
BIZARRE = {"âne": "ébéniste", "tire": "échiqueté", "béta": "quitter l’école", "int": "octets"}


def main(assets):
    lignes = commun.lire_tsv(os.path.join(assets, "definitions.tsv"))
    propres = {l[0]: l[1] for l in lignes if not l[1].startswith(">")}
    formes = {l[0]: l[1].lstrip(">!").split(",") for l in lignes if l[1].startswith(">")}
    ecritures = collections.defaultdict(set)
    for l in commun.lire_tsv(os.path.join(assets, "mots_acceptes.tsv")):
        ecritures[l[0]].update(l[1].split(",") if len(l) > 1 else l[:1])
    for c, mot, _ in commun.lire_tsv(os.path.join(assets, "mots_exiges.tsv")):
        ecritures[c].add(mot)

    def explique(mot):
        return mot in propres or any(b in propres for b in formes.get(mot, []))

    total = sans = 0
    anagrammes = collections.defaultdict(list)
    for k in ecritures:
        anagrammes["".join(sorted(k))].append(k)
    for g in commun.lire_tsv(os.path.join(assets, "grilles.tsv")):
        lettres = sorted(g[2])
        choix = {"".join(c) for n in range(2, len(lettres) + 1) for c in itertools.combinations(lettres, n)}
        places = {m.split(":")[0] for m in g[5].split(" ")}
        for k in (k for c in choix for k in anagrammes.get(c, ())):
            if k not in places:
                total += 1
                sans += not any(map(explique, ecritures[k]))
    part = 100 * sans / total

    erreurs = []
    if part > SEUIL:
        erreurs.append(f"{part:.1f} % des mots bonus sans définition (au plus {SEUIL} %)")
    if "tuer" not in formes.get("tua", []) or "tuer" not in propres:
        erreurs.append("« tua » ne renvoie pas à « tuer »")
    erreurs += [f"sens bizarre de « {m} » encore là" for m, t in BIZARRE.items() if t in propres.get(m, "")]
    erreurs += [f"base sans définition : {m}" for m, bases in formes.items() if not all(b in propres for b in bases)]
    erreurs += [f"texte injurieux : {m}" for m, t in propres.items() if commun.INJURE.search(t)]
    print(f"mots bonus, grille par grille : {total}, sans définition : {sans} ({part:.1f} %)")
    for e in erreurs[:10]:
        print("ÉCHEC", e)
    print("ÉCHEC" if erreurs else "OK : toutes les règles sont respectées")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(sys.argv[1]))
