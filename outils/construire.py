"""Fabrique les fichiers de mots, de définitions et la page de relecture.

Usage : python -I outils/construire.py <Lexique4.tsv> <extrait.jsonl.gz> <racine du projet>
"""
import collections
import html
import os
import random
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun
from commun import cle

FREQ_MIN = 1.0              # occurrences par million (lemme)
PREVALENCE_MIN = 90         # % de personnes qui connaissent le mot
FREQ_SANS_PREVALENCE = 10.0  # mot non mesuré : seulement s'il est très courant
LONGUEUR_DEF = 150
SECONDAIRE = re.compile(r"^(De la couleur|Couleur|Ancien|Autrefois)|ancienne Grèce|\bautrefois\b|selon les chrétiens|\bX(V|VI|VII|VIII|IX)\b")

SENS_ECARTES = {"vulgar", "offensive", "slang", "obsolete", "archaic", "dated", "rare", "pejorative", "familiar"}
CATEGORIES_ECARTEES = ("vulgaires", "argotiques", "argot", "Insultes", "vieillis", "désuets",
                       "archaïques", "rares", "péjoratifs", "familiers", "Sexualité")
# Sens jamais affichés, même si aucun autre n'existe.
INCONVENANT = re.compile(
    r"\b(sexe|sexuel\w*|pénis|vulve|vagin\w*|testicules?|coït|copuler|prostitu\w*|masturb\w*|"
    r"fellation|sodom\w*|menstru\w*|excréments?|caca|derrière humain|fesses)\b", re.IGNORECASE)


def nettoyer(texte):
    texte = re.sub(r"\s*#[0-9A-Fa-f]{6}\b", "", texte)
    texte = re.sub(r"\s*—?\s*Note d’usage.*$", "", texte)
    texte = re.sub(r"\s*(→|⇒).*$", "", texte)
    texte = re.sub(r"\s*\((?:voir|Voir|→)[^)]*\)", "", texte)
    texte = re.sub(r"\s*\[\d+\]", "", texte)
    texte = re.sub(r"\^\(([^)]*)\)", r"\1", texte)
    texte = re.sub(r"\(\s*(surtout|Note)?\s*\)", "", texte)
    texte = re.sub(r"\s+", " ", texte.replace("|", " ")).strip()
    texte = re.sub(r"^(ou|et|,|;)\s+", "", texte)
    return texte[:1].upper() + texte[1:]


def raccourcir(texte):
    if len(texte) <= LONGUEUR_DEF:
        return texte
    for separateur in (". ", " ; ", " : ", ", "):
        coupe = texte[:LONGUEUR_DEF].rfind(separateur)
        if coupe >= 40:
            return texte[:coupe] + ("." if separateur != ", " else "…")
    return texte[:LONGUEUR_DEF].rsplit(" ", 1)[0] + "…"


def rang_sens(sens):
    """1 : sens courant ; 3 : repli (vieilli, argotique…) ; None : jamais."""
    if commun.est_renvoi(sens) or commun.sens_grossier(sens) or not sens.get("glosses"):
        return None
    cats = commun.categories_sens(sens)
    if set(sens.get("tags", [])) & SENS_ECARTES or any(c in cats for c in CATEGORIES_ECARTEES):
        return 3
    return 1


def definitions(mot, entrees):
    """1 à 3 sens usuels, en alternant les entrées (pêche : le fruit, la pêche)."""
    choix = []
    for paquet, e in enumerate(entrees):
        tour = 0
        for ordre, s in enumerate(e.get("senses", [])):
            rang = rang_sens(s)
            if rang is None:
                continue
            texte = nettoyer(s["glosses"][-1])
            if (len(texte) < 4 or texte.endswith(":") or INCONVENANT.search(texte)
                    or commun.contient_le_mot(texte, mot)
                    or re.match(r"(Pluriel|Féminin|Variante|Ancienne orthographe|Orthographe|Synonyme|"
                                r"Antonyme|Diminutif|Abréviation)\b", texte)):
                continue
            # Sens spécialisé, historique ou simple couleur : après les sens courants.
            principal = paquet == 0 and ordre == 0
            if rang == 1 and (SECONDAIRE.search(texte) or not principal and (s.get("topics") or s.get("raw_tags"))):
                rang = 2
            choix.append((rang, tour, paquet, raccourcir(texte)))
            tour += 1
    if any(c[0] < 3 for c in choix):
        choix = [c for c in choix if c[0] < 3]
    resultat = []
    for *_, texte in sorted(choix):
        if texte not in resultat:
            resultat.append(texte)
    return resultat[:3]


def ecrire(chemin, entete, lignes):
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("".join(f"# {l}\n" for l in entete))
        f.write("".join(l + "\n" for l in lignes))


def main(lexique, extrait, racine):
    exclus = commun.lire_exclus(os.path.join(os.path.dirname(os.path.abspath(__file__)), "exclus.txt"))
    formes, natures, bases = set(), collections.defaultdict(dict), collections.defaultdict(dict)
    for l in commun.lire_lexique(lexique):
        mot = l["Mot"]
        if not commun.jouable(mot):
            continue
        formes.add(mot)
        freq = float(l["FreqLemme"] or 0)
        if commun.forme_de_base(l):
            nature = commun.POS_WIKT[l["Cgram"]]
            bases[mot][nature] = max(freq, bases[mot].get(nature, 0))
            prevalence = float(l["Preval"]) if l["Preval"] else None
            connu = (freq >= FREQ_SANS_PREVALENCE if prevalence is None
                     else freq >= FREQ_MIN and prevalence >= PREVALENCE_MIN)
            if connu:
                natures[mot][nature] = bases[mot][nature]

    wikt = collections.defaultdict(list)
    sigles = set()
    for e in commun.lire_wiktionnaire(extrait):
        mot = e["word"]
        if not commun.jouable(mot) or e.get("pos") == "name":
            continue
        if commun.est_sigle(e):
            sigles.add(mot)
            continue
        formes.add(mot)
        wikt[mot].append(e)

    defs = {}
    for mot, lex in bases.items():
        entrees = [e for e in wikt.get(mot, []) if e.get("pos") in lex]
        entrees.sort(key=lambda e: -lex[e["pos"]])
        d = definitions(mot, entrees)
        if d:
            defs[mot] = d

    exiges = {}
    for mot, lex in natures.items():
        principales = [e for e in wikt.get(mot, []) if e.get("pos") in bases[mot]]
        if (mot in exclus or mot in sigles or mot not in defs or not re.search("[aeiouy]", cle(mot))
                or commun.mot_marque(principales)):
            continue
        exiges[mot] = max(lex.values())

    assets = os.path.join(racine, "assets")
    os.makedirs(assets, exist_ok=True)
    ecrire(os.path.join(assets, "mots_exiges.tsv"),
           ["cle\tmot\tfrequence par million", "Sources : Lexique 4 (lexique.org) et Wiktionnaire, CC BY-SA 4.0"],
           (f"{cle(m)}\t{m}\t{exiges[m]:.2f}" for m in sorted(exiges, key=lambda m: (cle(m), m))))
    groupes = collections.defaultdict(list)
    for mot in sorted(formes):
        groupes[cle(mot)].append(mot)
    ecrire(os.path.join(assets, "mots_acceptes.tsv"),
           ["cle, puis les écritures accentuées si elles diffèrent de la cle",
            "Sources : Lexique 4 (lexique.org) et Wiktionnaire (kaikki.org), CC BY-SA 4.0"],
           (k if v == [k] else f"{k}\t{','.join(v)}" for k, v in sorted(groupes.items())))
    ecrire(os.path.join(assets, "definitions.tsv"),
           ["mot\tdefinitions séparées par |",
            "Source : Wiktionnaire en français (fr.wiktionary.org), via kaikki.org, CC BY-SA 4.0"],
           (f"{m}\t{'|'.join(defs[m])}" for m in sorted(defs)))
    page(os.path.join(racine, "docs"), exiges, formes, defs)
    print(f"exigés : {len(exiges)} ; acceptés : {len(formes)} ; définitions : {len(defs)}")


def page(docs, exiges, formes, defs):
    hasard = random.Random(2026)
    tous = sorted(exiges)
    cent = sorted(hasard.sample(tous, min(100, len(tous))), key=cle)
    vingt = sorted(hasard.sample(tous, min(20, len(tous))), key=cle)
    nombre = lambda n: f"{n:,}".replace(",", " ")
    liste = "".join(f"<li>{html.escape(m)}</li>" for m in cent)
    blocs = "".join(
        f"<h3>{html.escape(m)}</h3><ol>" + "".join(f"<li>{html.escape(d)}</li>" for d in defs[m]) + "</ol>"
        for m in vingt)
    os.makedirs(docs, exist_ok=True)
    with open(os.path.join(docs, "mots.html"), "w", encoding="utf-8", newline="\n") as f:
        f.write(f"""<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mots du Large : les mots du jeu</title>
<style>
body {{ font: 18px/1.5 sans-serif; max-width: 46rem; margin: 2rem auto; padding: 0 1rem; color: #12303f; background: #fdfaf2; }}
ul {{ columns: 4 8rem; }}
.chiffres {{ font-size: 1.3rem; }}
h3 {{ margin-bottom: 0; }}
</style>
</head>
<body>
<h1>Les mots du jeu</h1>
<p class="chiffres"><strong>{nombre(len(exiges))}</strong> mots peuvent être demandés dans les grilles.<br>
<strong>{nombre(len(formes))}</strong> mots sont acceptés (conjugaisons, féminins et pluriels compris).</p>
<h2>100 mots demandés, tirés au hasard</h2>
<ul>{liste}</ul>
<h2>20 définitions</h2>
{blocs}
<p><small>Sources : Lexique 4 (lexique.org) et Wiktionnaire en français (préparé par kaikki.org), licence CC BY-SA 4.0.</small></p>
</body>
</html>
""")


if __name__ == "__main__":
    main(*sys.argv[1:4])
