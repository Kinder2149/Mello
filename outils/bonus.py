"""Explique les mots bonus possibles des grilles : complète assets/definitions.tsv et écrit docs/bonus.html.

À lancer après construire.py et grilles.py ; les grilles ne sont que lues.
Usage : python -I outils/bonus.py <Lexique4.tsv> <extrait.jsonl.gz> <wiktionnaire.jsonl.gz> <racine du projet>

Une ligne « mot <tab> >base » (ou « >!base », à montrer en premier) dit que le mot est une forme de « base ».
Le Wiktionnaire réduit ne garde que les mots de 3 à 7 lettres : les mots de base plus longs sont lus une
fois dans le fichier complet et mis de côté dans bases.jsonl.gz, à côté de l'extrait.
"""
import collections
import gzip
import html
import itertools
import json
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import commun
import construire
from commun import cle

MARQUE = "# Mots bonus et formes (outils/bonus.py)"
BASES_MAX = 2
PAGE = 60
# Mots-outils (pronoms, prépositions...) : nature Lexique vers nature Wiktionnaire.
OUTILS = {"PRO": "pron", "ART": "article", "PRE": "prep", "ADV": "adv", "CON": "conj", "ONO": "intj"}


def bonus_par_grille(assets):
    """Pour chaque grille, les mots bonus que sa roue permet (formes sans accent)."""
    anagrammes = collections.defaultdict(list)
    for l in commun.lire_tsv(os.path.join(assets, "mots_acceptes.tsv")):
        anagrammes["".join(sorted(l[0]))].append(l[0])
    resultat = []
    for g in commun.lire_tsv(os.path.join(assets, "grilles.tsv")):
        lettres = sorted(g[2])
        choix = {"".join(c) for n in range(2, len(lettres) + 1) for c in itertools.combinations(lettres, n)}
        places = {m.split(":")[0] for m in g[5].split(" ")}
        resultat.append([k for c in choix for k in anagrammes.get(c, ()) if k not in places])
    return resultat


def renvois(entrees):
    return [r["word"] for e in entrees for s in e.get("senses", [])
            if not commun.sens_grossier(s) and not commun.sens_injurieux(s)
            for r in s.get("form_of", []) + s.get("alt_of", []) if r.get("word")]


def secours(entrees):
    """Faute de tout autre sens : la première ligne décente du Wiktionnaire, même si elle
    cite le mot ou renvoie à un synonyme (« Variante de ... »)."""
    sens = [s for e in entrees for s in e.get("senses", [])]
    for s in sorted(sens, key=commun.est_renvoi):
        if not s.get("glosses") or commun.sens_grossier(s) or commun.sens_injurieux(s):
            continue
        texte = construire.nettoyer(s["glosses"][-1])
        if (len(texte) >= 4 and not texte.endswith(":") and not construire.INCONVENANT.search(texte)
                and "manquante" not in texte and "cliquant ici" not in texte):
            return [construire.raccourcir(texte)]
    return []


def lire_bases(extrait, brut, mots):
    chemin = os.path.join(os.path.dirname(extrait), "bases.jsonl.gz")
    deja = set()
    if os.path.exists(chemin + ".mots"):
        with open(chemin + ".mots", encoding="utf-8") as f:
            deja = set(f.read().split("\n"))
    if not mots <= deja:
        import extraire
        print(f"lecture du Wiktionnaire complet pour {len(mots)} mots de base", flush=True)
        extraire.main(brut, chemin, mots)
        with open(chemin + ".mots", "w", encoding="utf-8") as f:
            f.write("\n".join(sorted(mots)))
    return commun.lire_wiktionnaire(chemin, mots)


def main(lexique, extrait, brut, racine):
    assets = os.path.join(racine, "assets")
    grilles = bonus_par_grille(assets)
    cles = {k for g in grilles for k in g}
    exiges = collections.defaultdict(list)
    for c, mot, _ in sorted(commun.lire_tsv(os.path.join(assets, "mots_exiges.tsv")), key=lambda l: -float(l[2])):
        exiges[c].append(mot)
    requis = {m for v in exiges.values() for m in v}
    ecritures = {}
    for l in commun.lire_tsv(os.path.join(assets, "mots_acceptes.tsv")):
        if l[0] in cles:
            toutes = exiges.get(l[0], []) + (l[1].split(",") if len(l) > 1 else l[:1])
            ecritures[l[0]] = list(dict.fromkeys(toutes))
    voulus = {m for v in ecritures.values() for m in v}

    # Fréquences Lexique : par forme de base, par nature, et de chaque écriture.
    lemmes = collections.defaultdict(collections.Counter)
    natures = collections.defaultdict(dict)
    usage = collections.Counter()
    emplois = collections.defaultdict(collections.Counter)
    for l in commun.lire_lexique(lexique):
        mot, freq = l["Mot"], float(l["FreqMot"] or 0)
        usage[mot] = max(usage[mot], float(l["FreqOrtho"] or 0))
        lemmes[mot][l["Lemme"]] += freq
        emplois[mot][l["Cgram"].split(":")[0]] += freq
        nature = commun.POS_WIKT.get(l["Cgram"])
        if nature:
            natures[l["Lemme"]][nature] = max(float(l["FreqLemme"] or 0), natures[l["Lemme"]].get(nature, 0))

    wikt = collections.defaultdict(list)
    for e in commun.lire_wiktionnaire(extrait):
        if e.get("pos") != "name" and not commun.est_sigle(e):
            wikt[e["word"]].append(e)

    chemin = os.path.join(assets, "definitions.tsv")
    with open(chemin, encoding="utf-8") as f:
        lignes = f.read().split(f"{MARQUE}\n")[0].splitlines()
    propres = {l.split("\t")[0]: l for l in lignes if not l.startswith("#")}
    corrections = {c[0]: c[1:] for c in commun.lire_tsv(os.path.join(ICI, "corrections.tsv"))}

    def bases_de(mot):
        du_lexique = [(b, f) for b, f in lemmes.get(mot, collections.Counter()).most_common() if b != mot]
        if du_lexique:  # une seconde base n'est gardée que si l'usage l'atteste
            return [b for b, f in du_lexique if f >= du_lexique[0][1] / 100]
        if mot in propres:
            return []
        return [b for b in dict.fromkeys(renvois(wikt.get(mot, []))) if b != mot]

    a_definir = voulus | {b for m in voulus for b in bases_de(m)}
    longs = {m for m in a_definir if not commun.jouable(m) and m not in propres}
    for e in lire_bases(extrait, brut, longs):
        if e.get("pos") != "name" and not commun.est_sigle(e):
            wikt[e["word"]].append(e)

    ajouts = {}
    # Un mot-outil (« elle », « par ») a pour premier sens celui-là, pas la lettre ou le terme de golf.
    for mot in sorted(voulus - requis):
        outil = emplois[mot].most_common(1)
        entrees = [e for e in wikt.get(mot, []) if outil and e.get("pos") == OUTILS.get(outil[0][0])]
        d = construire.definitions(mot, entrees, {e["pos"]: 1 for e in entrees})[0] if entrees else []
        if d and mot not in corrections:
            propres.pop(mot, None)
            ajouts[mot] = f"{mot}\t{'|'.join(d)}"
    lignes = [l for l in lignes if l.split("\t")[0] not in ajouts]
    for mot in sorted(a_definir - set(propres) - set(ajouts)):
        if corrections.get(mot, [""])[0] == "-":
            continue
        if mot in corrections:
            ajouts[mot] = "\t".join([mot] + corrections[mot])
            continue
        frequences = natures.get(mot) or {e["pos"]: 1 for e in wikt.get(mot, [])}
        entrees = sorted(wikt.get(mot, []), key=lambda e: -frequences.get(e["pos"], 0))
        d = construire.definitions(mot, entrees, frequences)[0] if entrees else []
        d = [t for t in d if not commun.INJURE.search(t)]
        if not d and not bases_de(mot):
            d = [t for t in secours(entrees) if not commun.INJURE.search(t)]
        if d:
            ajouts[mot] = f"{mot}\t{'|'.join(d)}"

    for mot in sorted(voulus - set(propres) - set(ajouts)):
        if corrections.get(mot, [""])[0] == "-" or any(b in propres or b in ajouts for b in bases_de(mot)):
            continue
        d = [t for t in secours(wikt.get(mot, [])) if not commun.INJURE.search(t)]
        if d:
            ajouts[mot] = f"{mot}\t{'|'.join(d)}"
    definis = set(propres) | set(ajouts)
    formes = {}
    for mot in sorted(voulus):
        bases = [b for b in bases_de(mot) if b in definis][:BASES_MAX]
        if not bases:
            continue
        # La forme passe devant le sens propre si elle est plus courante (« est » : être).
        devant = "!" if lemmes[mot][bases[0]] > lemmes[mot][mot] else ""
        if mot in requis and not devant or corrections.get(mot, ["-"])[0] != "-":
            continue
        formes[mot] = f"{mot}\t>{devant}{','.join(bases)}"

    # Ne restent ajoutés que les mots montrés : mots bonus et leurs bases.
    utiles = voulus | {b for l in formes.values() for b in l.split("\t")[1].lstrip(">!").split(",")}
    nouveaux = [l for m, l in sorted(ajouts.items()) if m in utiles] + [formes[m] for m in sorted(formes)]
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("".join(l + "\n" for l in lignes + [MARQUE] + nouveaux))

    definitions = {**propres, **ajouts}
    page(os.path.join(racine, "docs", "bonus.html"), grilles, ecritures, definitions, formes, usage)
    total = sum(map(len, grilles))
    sans = sum(1 for g in grilles for k in g
               if not any(m in definitions or m in formes for m in ecritures[k]))
    print(f"mots bonus, grille par grille : {total}, sans définition : {sans} ({100 * sans / total:.1f} %)")


def fiches(mots, definitions, formes):
    """Ce que montre l'écran pour un mot bonus (même règle que lib/donnees/dictionnaire.dart)."""
    resultat = []
    for mot in mots:
        siennes = []
        if mot in definitions:
            siennes.append((mot, None, definitions[mot].split("\t")[1].split("|")))
        if mot in formes:
            suite = formes[mot].split("\t")[1]
            de = [(mot, b, definitions[b].split("\t")[1].split("|")) for b in suite.lstrip(">!").split(",")]
            siennes = de + siennes if suite.startswith(">!") else siennes + de
        resultat += siennes
    return resultat


def page(chemin, grilles, ecritures, definitions, formes, usage):
    presence = collections.Counter(k for g in grilles for k in g)
    ordre = sorted(presence, key=lambda k: (-max(usage[m] for m in ecritures[k]), k))[:PAGE]
    corps = ""
    for i, k in enumerate(ordre, 1):
        corps += f"<section><h2>{i}. {html.escape(k.upper())}</h2>"
        for mot, base, sens in fiches(ecritures[k], definitions, formes) or [(", ".join(ecritures[k]), None, [])]:
            corps += f"<h3>{html.escape(mot.upper())}</h3>"
            if base:
                corps += f"<p><em>forme {'d’' if cle(base)[0] in 'aeiouh' else 'de '}{html.escape(base)}</em></p>"
            corps += ("<ol>" + "".join(f"<li>{html.escape(d)}</li>" for d in sens) + "</ol>" if sens
                      else "<p>Mot rare, pas de définition.</p>")
        corps += "</section>"
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"""<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mello : {PAGE} mots bonus à relire</title>
<style>
body {{ font: 18px/1.5 sans-serif; max-width: 40rem; margin: 2rem auto; padding: 0 1rem; color: #12303f; background: #fdfaf2; }}
section {{ border-top: 2px solid #9cc3d1; padding-bottom: .5rem; }}
h2 {{ margin: .6rem 0 0; }}
h3 {{ margin: .6rem 0 0; color: #1d6f8c; }}
p, ol {{ margin: .2rem 0; }}
</style>
</head>
<body>
<h1>{PAGE} mots bonus à relire</h1>
<p>Les mots bonus les plus courants d'abord, expliqués comme à l'écran. Une définition vous paraît bizarre ?
Notez simplement le mot (et ce qui gêne).</p>
{corps}
<p><small>Sources : Lexique 4 (lexique.org) et Wiktionnaire en français (préparé par kaikki.org), licence CC BY-SA 4.0.</small></p>
</body>
</html>
""")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(*sys.argv[1:5])
