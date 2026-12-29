"""Contrôle des grilles, à partir des seuls fichiers, sans le code de fabrication.

Usage : python -I outils/controle_grilles.py <dossier assets>
Code de sortie : 0 si tout est respecté, 1 sinon.
"""
import collections
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import commun

NOMBRE = 500
ROUE = {"F": 5, "M": 6, "C": 7}
MOTS = {"F": (5, 7), "M": (7, 10), "C": (9, 12)}
LARGEUR_MAX, HAUTEUR_MAX = 9, 10
ECART = 10
PAR_SERIE = {"F": 2, "M": 6, "C": 2}


def analyser(ligne):
    """Champs d'une ligne de grilles.tsv ; ValueError si elle est mal formée."""
    numero, niveau, roue, largeur, hauteur, mots = ligne
    poses = []
    for bloc in mots.split(" "):
        mot, x, y, sens = bloc.split(":")
        if sens not in ("h", "v") or not mot:
            raise ValueError(bloc)
        poses.append((mot, int(x), int(y), sens))
    if niveau not in ROUE:
        raise ValueError(niveau)
    return {"numero": int(numero), "niveau": niveau, "roue": roue,
            "largeur": int(largeur), "hauteur": int(hauteur), "mots": poses}


def fautes_grille(g, exiges):
    """Règles d'une grille prise seule."""
    fautes = set()
    mots = [p[0] for p in g["mots"]]
    roue = collections.Counter(g["roue"])
    if len(g["roue"]) != ROUE[g["niveau"]]:
        fautes.add("roue de mauvaise taille pour le niveau")
    if any(collections.Counter(m) - roue for m in mots):
        fautes.add("mot impossible avec la roue")
    if any(m not in exiges for m in mots):
        fautes.add("mot hors de la liste exigée")
    if len(set(mots)) != len(mots):
        fautes.add("mot répété dans la grille")
    if not MOTS[g["niveau"]][0] <= len(mots) <= MOTS[g["niveau"]][1]:
        fautes.add("nombre de mots hors limites")

    cases, prevus = {}, []
    for mot, x, y, sens in g["mots"]:
        places = [(x + i, y) if sens == "h" else (x, y + i) for i in range(len(mot))]
        for c, lettre in zip(places, mot):
            if cases.setdefault(c, lettre) != lettre:
                fautes.add("deux lettres dans la même case")
        prevus.append((places[0], sens, mot))
    xs, ys = [c[0] for c in cases], [c[1] for c in cases]
    if min(xs) != 0 or min(ys) != 0 or max(xs) + 1 != g["largeur"] or max(ys) + 1 != g["hauteur"]:
        fautes.add("dimensions annoncées fausses")
    if max(xs) - min(xs) >= LARGEUR_MAX or max(ys) - min(ys) >= HAUTEUR_MAX:
        fautes.add("grille trop grande pour un téléphone")

    # Toute suite maximale de 2 cases ou plus doit être exactement un mot prévu, et inversement.
    lus = []
    for sens, (dx, dy) in (("h", (1, 0)), ("v", (0, 1))):
        for x, y in cases:
            if (x - dx, y - dy) in cases:
                continue
            suite, i = "", 0
            while (x + dx * i, y + dy * i) in cases:
                suite += cases[(x + dx * i, y + dy * i)]
                i += 1
            if i >= 2:
                lus.append(((x, y), sens, suite))
    if sorted(lus) != sorted(prevus):
        fautes.add("suite de lettres qui n'est pas un mot prévu")

    vues, pile = set(), [next(iter(cases))]
    while pile:
        x, y = pile.pop()
        if (x, y) in cases and (x, y) not in vues:
            vues.add((x, y))
            pile += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    if len(vues) != len(cases):
        fautes.add("grille en plusieurs morceaux")
    return fautes


def controler(grilles, exiges, nombre=NOMBRE):
    """`exiges` : {cle: fréquence}. Renvoie {règle: [numéros de grille]}."""
    erreurs = collections.defaultdict(list)
    if len(grilles) != nombre or [g["numero"] for g in grilles] != list(range(1, len(grilles) + 1)):
        erreurs["nombre ou numérotation des grilles"].append(len(grilles))
    contenus, roues, dernier = set(), set(), {}
    for i, g in enumerate(grilles):
        n = g["numero"]
        for faute in fautes_grille(g, exiges):
            erreurs[faute].append(n)
        contenu = frozenset(p[0] for p in g["mots"])
        lettres = "".join(sorted(g["roue"]))
        if contenu in contenus:
            erreurs["grille en double"].append(n)
        if lettres in roues:
            erreurs["roue en double"].append(n)
        contenus.add(contenu)
        roues.add(lettres)
        if any(i - dernier.get(m, -ECART - 1) <= ECART for m in contenu):
            erreurs["mot revenu dans les 10 grilles suivantes"].append(n)
        dernier.update((m, i) for m in contenu)

    niveaux = "".join(g["niveau"] for g in grilles)
    if not niveaux.startswith("F"):
        erreurs["la première grille n'est pas facile"].append(1)
    for debut in range(0, len(niveaux), 10):
        if collections.Counter(niveaux[debut:debut + 10]) != PAR_SERIE:
            erreurs["série de 10 mal composée"].append(debut + 1)
    for i in range(1, len(niveaux)):
        if niveaux[i - 1:i + 1] == "CC":
            erreurs["deux corsées à la suite"].append(i + 1)

    # Rareté : rang de fréquence, 0 = le plus courant.
    rang = {m: i / len(exiges) for i, m in enumerate(sorted(exiges, key=lambda m: (-exiges[m], m)))}
    moyenne = lambda liste: sum(liste) / len(liste) if liste else 0
    avant = -1
    for debut in range(0, len(grilles), 100):
        par_niveau = collections.defaultdict(list)
        for g in grilles[debut:debut + 100]:
            par_niveau[g["niveau"]] += [rang[p[0]] for p in g["mots"] if p[0] in rang]
        toute = moyenne([r for liste in par_niveau.values() for r in liste])
        if toute <= avant:
            erreurs["la rareté ne monte pas d'une centaine à l'autre"].append(debut + 1)
        avant = toute
        if par_niveau["C"] and moyenne(par_niveau["C"]) <= max(moyenne(par_niveau["F"]), moyenne(par_niveau["M"])):
            erreurs["corsées pas plus rares que les autres"].append(debut + 1)
    return erreurs


def lire_exiges(assets, exclus):
    exiges = {}
    for c, mot, freq in commun.lire_tsv(os.path.join(assets, "mots_exiges.tsv")):
        if mot not in exclus:
            exiges[c] = max(float(freq), exiges.get(c, 0))
    return exiges


def main(assets):
    exiges = lire_exiges(assets, commun.lire_exclus(os.path.join(ICI, "exclus.txt")))
    grilles, erreurs = [], collections.defaultdict(list)
    for champs in commun.lire_tsv(os.path.join(assets, "grilles.tsv")):
        try:
            grilles.append(analyser(champs))
        except ValueError:
            erreurs["ligne mal formée"].append(champs[0])
    erreurs.update(controler(grilles, exiges))
    print(f"{len(grilles)} grilles contrôlées")
    for regle, numeros in erreurs.items():
        print(f"ÉCHEC {regle} : {len(numeros)} (ex. {', '.join(map(str, numeros[:5]))})")
    print("ÉCHEC" if erreurs else "OK : toutes les règles sont respectées")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(sys.argv[1]))
