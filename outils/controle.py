"""Contrôle des règles de la section 5 sur les fichiers de mots.

Relit les sources d'origine, sans se fier à la fabrication.
Usage : python -I outils/controle.py <Lexique4.tsv> <wiktionnaire.jsonl.gz> <dossier assets>
Code de sortie : 0 si tout est respecté, 1 sinon.
"""
import collections
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import commun


def controler(lexique, wiktionnaire, assets, exclus):
    lignes = commun.lire_tsv(os.path.join(assets, "mots_exiges.tsv"))
    exiges = {l[1] for l in lignes}
    acceptes = commun.lire_acceptes(os.path.join(assets, "mots_acceptes.tsv"))
    defs = {l[0]: l[1].split("|") for l in commun.lire_tsv(os.path.join(assets, "definitions.tsv"))}
    erreurs = collections.defaultdict(list)

    natures = collections.defaultdict(set)
    for l in commun.lire_lexique(lexique):
        if l["Mot"] in exiges and commun.forme_de_base(l):
            natures[l["Mot"]].add(commun.POS_WIKT[l["Cgram"]])

    entrees = collections.defaultdict(list)
    sigles = set()
    for e in commun.lire_wiktionnaire(wiktionnaire, exiges):
        if commun.est_sigle(e) and e.get("pos") != "name":
            sigles.add(e["word"])
        elif e.get("pos") in natures.get(e["word"], ()):
            entrees[e["word"]].append(e)

    for cle, mot, freq in lignes:
        regles = {
            "longueur ou lettres interdites": not commun.jouable(mot),
            "forme sans accent fausse": cle != commun.cle(mot),
            "fréquence absente": not float(freq) > 0,
            "sans définition": not all(defs.get(mot, [""])),
            "définition contenant le mot": any(commun.contient_le_mot(d, mot) for d in defs.get(mot, [])),
            "absent des mots acceptés": mot not in acceptes,
            "dans la liste des mots exclus": mot in exclus,
            "verbe conjugué ou forme qui n'est pas de base": mot not in natures,
            "nom propre ou sigle": mot in sigles or not entrees.get(mot),
            "grossier ou injurieux": commun.mot_marque(entrees.get(mot, [])),
        }
        for regle, violee in regles.items():
            if violee:
                erreurs[regle].append(mot)
    if not lignes:
        erreurs["aucun mot exigé"].append("-")
    return len(lignes), len(acceptes), erreurs


def main(lexique, wiktionnaire, assets):
    exclus = commun.lire_exclus(os.path.join(ICI, "exclus.txt"))
    n, m, erreurs = controler(lexique, wiktionnaire, assets, exclus)
    print(f"{n} mots exigés, {m} mots acceptés contrôlés")
    for regle, mots in erreurs.items():
        print(f"ÉCHEC {regle} : {len(mots)} (ex. {', '.join(mots[:5])})")
    print("ÉCHEC" if erreurs else "OK : toutes les règles sont respectées")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(*sys.argv[1:4]))
