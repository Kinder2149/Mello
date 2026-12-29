"""Fabrique les 500 grilles et la page de relecture docs/grilles.html.

Usage : python -I outils/grilles.py <racine du projet>
Même graine, mêmes listes de mots : mêmes grilles.
"""
import collections
import html
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import commun

GRAINE = 2026
NOMBRE = 500
MOTIF = "FMMCMFMCMM"             # une série de 10 : 2 faciles, 6 moyennes, 2 corsées
ROUE = {"F": 5, "M": 6, "C": 7}
MOTS = {"F": (5, 7), "M": (7, 10), "C": (9, 12)}
LARGEUR_MAX, HAUTEUR_MAX = 9, 10
ECART = 10                       # un mot ne revient pas dans les 10 grilles suivantes
RARETE = {"F": 0.14, "M": 0.24, "C": 0.62}   # 0 = le plus courant, 1 = le plus rare
MONTEE = 0.12                    # par centaine de grilles
ESSAIS = 30
COURANT_C = 0.3                  # dans une corsée, un mot plus courant que cela sert rarement


def lire_mots(assets):
    """{cle: [écritures]}, {cle: rareté entre 0 et 1}."""
    ecritures, freq = collections.defaultdict(list), {}
    for c, mot, f in commun.lire_tsv(os.path.join(assets, "mots_exiges.tsv")):
        ecritures[c].append(mot)
        freq[c] = max(float(f), freq.get(c, 0))
    ordre = sorted(freq, key=lambda c: (-freq[c], c))
    return ecritures, {c: i / len(ordre) for i, c in enumerate(ordre)}


def placer(cases, sens_des_cases, mot, x, y, dx, dy):
    """Nombre de croisements si le mot peut être posé là, sinon None."""
    if (x - dx, y - dy) in cases or (x + dx * len(mot), y + dy * len(mot)) in cases:
        return None
    croisements = 0
    for i, lettre in enumerate(mot):
        c = (x + dx * i, y + dy * i)
        if c in cases:
            if cases[c] != lettre or (dx, dy) in sens_des_cases[c]:
                return None
            croisements += 1
        elif (c[0] + dy, c[1] + dx) in cases or (c[0] - dy, c[1] - dx) in cases:
            return None
    return croisements


def monter(mots, maximum, hasard):
    """Grille croisée gloutonne : le premier mot d'abord, puis chacun à sa meilleure place."""
    cases, sens, poses = {}, collections.defaultdict(set), []
    boite = [0, 0, 0, 0]

    def poser(mot, x, y, dx, dy):
        for i, lettre in enumerate(mot):
            c = (x + dx * i, y + dy * i)
            cases[c] = lettre
            sens[c].add((dx, dy))
        poses.append((mot, x, y, dx, dy))
        boite[:] = (min(boite[0], x), min(boite[1], y),
                    max(boite[2], x + dx * (len(mot) - 1)), max(boite[3], y + dy * (len(mot) - 1)))

    dx = hasard.randrange(2)
    poser(mots[0], 0, 0, dx, 1 - dx)
    restants = mots[1:]
    avance = True
    while avance and len(poses) < maximum:
        avance = False
        for mot in list(restants):
            meilleur = None
            for (cx, cy), lettre in list(cases.items()):
                for i, l in enumerate(mot):
                    if l != lettre or len(sens[(cx, cy)]) > 1:
                        continue
                    ex, ey = next(iter(sens[(cx, cy)]))
                    ddx, ddy = ey, ex
                    x, y = cx - ddx * i, cy - ddy * i
                    fx, fy = x + ddx * (len(mot) - 1), y + ddy * (len(mot) - 1)
                    largeur = max(boite[2], fx) - min(boite[0], x) + 1
                    hauteur = max(boite[3], fy) - min(boite[1], y) + 1
                    if largeur > LARGEUR_MAX or hauteur > HAUTEUR_MAX:
                        continue
                    n = placer(cases, sens, mot, x, y, ddx, ddy)
                    if n is None:
                        continue
                    note = (n, -largeur * hauteur, hasard.random())
                    if meilleur is None or note > meilleur[0]:
                        meilleur = (note, x, y, ddx, ddy)
            if meilleur:
                poser(mot, *meilleur[1:])
                restants.remove(mot)
                avance = True
                if len(poses) == maximum:
                    break
    x0, y0 = boite[0], boite[1]
    mots_poses = [(m, x - x0, y - y0, "h" if dx else "v") for m, x, y, dx, dy in poses]
    return boite[2] - x0 + 1, boite[3] - y0 + 1, mots_poses


class Fabrique:
    def __init__(self, rarete):
        self.rarete = rarete
        compte = {c: collections.Counter(c) for c in rarete}
        self.roues = collections.defaultdict(dict)   # taille : {lettres triées : mots de cette taille}
        for c in sorted(rarete):
            for niveau, n in ROUE.items():
                if len(c) == n:
                    self.roues[niveau].setdefault("".join(sorted(c)), []).append(c)
        self.formables = {}
        for niveau, roues in self.roues.items():
            for lettres in list(roues):
                dispo = collections.Counter(lettres)
                mots = [m for m, k in compte.items() if all(dispo[l] >= v for l, v in k.items())]
                if len(mots) >= MOTS[niveau][0]:
                    self.formables[lettres] = mots
                else:
                    del roues[lettres]
        self.usages = collections.Counter()
        self.prises = set()

    def poids(self, mot, cible):
        ecart = (self.rarete[mot] - cible) / 0.2
        poids = (math.exp(-ecart * ecart) + 0.02) / (1 + self.usages[mot]) ** 2
        return poids * 0.05 if self.corsee and self.rarete[mot] < COURANT_C else poids

    def tirer(self, elements, poids, hasard):
        """Ordre aléatoire où les plus lourds sortent en général les premiers."""
        return sorted(elements, key=lambda e: math.log(1 - hasard.random()) / poids(e), reverse=True)

    def grille(self, niveau, cible, recents, hasard):
        self.corsee = niveau == "C"
        mini, maxi = MOTS[niveau]
        roues = self.roues[niveau]
        libres = [r for r in roues if r not in self.prises and any(m not in recents for m in roues[r])]
        def interet(r):
            """Une roue vaut par ses mots encore peu servis, et par son mot le plus long."""
            frais = [self.poids(m, cible) for m in self.formables[r] if m not in recents]
            return (sum(frais) / len(self.formables[r])) ** 3 * max(self.poids(m, cible) for m in roues[r])

        for lettres in self.tirer(libres, interet, hasard):
            mots = [m for m in self.formables[lettres] if m not in recents]
            longs = [m for m in roues[lettres] if m not in recents]
            if len(mots) < mini:
                continue
            meilleure = None
            for _ in range(ESSAIS):
                base = self.tirer(longs, lambda m: self.poids(m, cible), hasard)[0]
                autres = self.tirer([m for m in mots if m != base],
                                    lambda m: self.poids(m, cible) * (len(m) - 1), hasard)
                largeur, hauteur, poses = monter([base] + autres, maxi, hasard)
                if len(poses) < mini:
                    continue
                note = sum(self.poids(p[0], cible) for p in poses) / len(poses) * len(poses) ** 1.5
                if meilleure is None or note > meilleure[0]:
                    meilleure = (note, largeur, hauteur, poses)
            if meilleure:
                self.prises.add(lettres)
                self.usages.update(p[0] for p in meilleure[3])
                return lettres, meilleure[1], meilleure[2], meilleure[3]
        raise SystemExit(f"plus aucune roue possible au niveau {niveau}")


def fabriquer(rarete, nombre=NOMBRE):
    hasard = random.Random(GRAINE)
    fabrique = Fabrique(rarete)
    grilles = [None] * nombre
    # De la dernière à la première : les roues et les mots rares servent d'abord à la fin,
    # ce qui fait monter la rareté. La règle des 10 grilles joue dans les deux sens.
    for i in reversed(range(nombre)):
        niveau = MOTIF[i % 10]
        recents = {p[0] for g in grilles[i + 1:i + 1 + ECART] for p in g["mots"]}
        lettres, largeur, hauteur, poses = fabrique.grille(
            niveau, RARETE[niveau] + MONTEE * (i // 100), recents, hasard)
        roue = list(lettres)
        while True:
            hasard.shuffle(roue)
            if "".join(roue) not in rarete:
                break
        grilles[i] = ({"numero": i + 1, "niveau": niveau, "roue": "".join(roue),
                        "largeur": largeur, "hauteur": hauteur,
                      "mots": sorted(poses, key=lambda p: (p[2], p[1], p[3]))})
    return grilles


def ligne(g):
    mots = " ".join(f"{m}:{x}:{y}:{s}" for m, x, y, s in g["mots"])
    return f"{g['numero']}\t{g['niveau']}\t{g['roue']}\t{g['largeur']}\t{g['hauteur']}\t{mots}"


def a_relire(grilles):
    """10 grilles de chaque niveau, réparties de la première à la dernière."""
    choix = []
    for niveau in "FMC":
        liste = [g for g in grilles if g["niveau"] == niveau]
        choix += [liste[round(i * (len(liste) - 1) / 9)] for i in range(10)]
    return choix


def bloc(g, ecritures, defs):
    cases, numeros = {}, {}
    for m, x, y, s in g["mots"]:
        for i, lettre in enumerate(m):
            cases[(x + i, y) if s == "h" else (x, y + i)] = lettre.upper()
    table = "".join(
        "<tr>" + "".join(f'<td class="c">{cases[(x, y)]}</td>' if (x, y) in cases else "<td></td>"
                         for x in range(g["largeur"])) + "</tr>"
        for y in range(g["hauteur"]))
    liste = ""
    for m in sorted((p[0] for p in g["mots"]), key=lambda m: (-len(m), m)):
        for mot in ecritures[m]:
            sens = "".join(f"<li>{html.escape(d)}</li>" for d in defs[mot])
            liste += f"<dt>{html.escape(mot)}</dt><dd><ul>{sens}</ul></dd>"
    return (f'<section><h3>Grille {g["numero"]}</h3><p>Lettres de la roue : '
            f'<strong>{" ".join(g["roue"].upper())}</strong></p><table>{table}</table><dl>{liste}</dl></section>')


def page(chemin, grilles, ecritures, defs):
    choix = a_relire(grilles)
    corps = ""
    for niveau, titre in (("F", "Faciles"), ("M", "Moyennes"), ("C", "Corsées")):
        corps += f"<h2>{titre}</h2>" + "".join(bloc(g, ecritures, defs) for g in choix if g["niveau"] == niveau)
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write(f"""<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mots du Large : 30 grilles à relire</title>
<style>
body {{ font: 18px/1.5 sans-serif; max-width: 46rem; margin: 2rem auto; padding: 0 1rem; color: #12303f; background: #fdfaf2; }}
section {{ border-top: 2px solid #9cc3d1; padding: .5rem 0 1.5rem; }}
h3 {{ font-size: 1.4rem; margin: .5rem 0; }}
table {{ border-collapse: collapse; }}
td {{ width: 2rem; height: 2rem; text-align: center; font-weight: bold; }}
td.c {{ border: 2px solid #12303f; background: #fff; }}
dt {{ font-weight: bold; margin-top: .6rem; }}
dd {{ margin: 0; }}
ul {{ margin: 0; padding-left: 1.2rem; }}
</style>
</head>
<body>
<h1>30 grilles à relire</h1>
<p>Voici 10 grilles faciles, 10 moyennes et 10 corsées, déjà résolues. Sous chaque grille : ses mots et leur définition.</p>
<p>Un mot vous paraît douteux, trop rare ou déplaisant ? Notez le numéro de la grille et le mot, par exemple
« grille 12 : tel mot ». Pour une définition fausse ou obscure, notez « grille 12 : définition de tel mot ».</p>
<p>Les accents n'apparaissent pas dans les cases ; ils sont écrits dans la liste des mots.</p>
{corps}
<p><small>Sources : Lexique 4 (lexique.org) et Wiktionnaire en français (préparé par kaikki.org), licence CC BY-SA 4.0.</small></p>
</body>
</html>
""")


def main(racine):
    assets = os.path.join(racine, "assets")
    ecritures, rarete = lire_mots(assets)
    defs = {l[0]: l[1].split("|") for l in commun.lire_tsv(os.path.join(assets, "definitions.tsv"))}
    grilles = fabriquer(rarete)
    with open(os.path.join(assets, "grilles.tsv"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# numero\tniveau\troue\tlargeur\thauteur\tmots (cle:colonne:ligne:sens)\n")
        f.write("".join(ligne(g) + "\n" for g in grilles))
    page(os.path.join(racine, "docs", "grilles.html"), grilles, ecritures, defs)
    distincts = {p[0] for g in grilles for p in g["mots"]}
    print(f"{len(grilles)} grilles fabriquées, {len(distincts)} mots différents")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(sys.argv[1])
