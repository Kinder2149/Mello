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

# Sens hors d'usage, argotiques ou péjoratifs : jamais pour un mot exigé.
SENS_ECARTES = {"vulgar", "offensive", "slang", "obsolete", "archaic", "dated", "rare", "pejorative",
                "very-familiar", "poetic"}
CATEGORIES_ECARTEES = ("vulgaires", "argotiques", "argot", "Insultes", "vieillis", "désuets",
                       "archaïques", "rares", "péjoratifs", "Sexualité", "Régionalismes", "Français d",
                       "Français en usage", "injurieux")
# Mentions entre parenthèses du Wiktionnaire : régions et usages passés.
MENTIONS_ECARTEES = re.compile(
    r"Québec|Suisse|Canada|Belgique|Régional|Lorraine|Normandie|Occitanie|Provence|Lyonnais|Réunion|Savoie|"
    r"Ivoire|Acadie|Louisiane|Bourgogne|Bretagne|Calédonie|Afrique|Poitou|Comté|Auvergne|Ardennes|gaga|"
    r"Picardie|Antilles|Vosges|Aoste|Congo|Champagne|Nord|Centre|Dauphiné|Vendée|Cameroun|Guyane|Guadeloupe|"
    r"Haïti|Sénégal|Anjou|Alsace|Marseille|Languedoc|Berry|Wallonie|Jura|Touraine|Missouri|Terre-Neuve|"
    r"Maurice|Martinique|Bourbonnais|Aunis|Maroc|Algérie|Tunisie|Maghreb|Mali|Aquitaine|Rhône|Amérique|TAAF|"
    r"rare|Archaïque|Vieux|Vieilli|Désuet|Autrefois|Ancien|Histoire|Droit féodal|Peu usité|avant 1835|"
    r"plaisanterie|Quelquefois|Parfois|LGBTQ|Drogue|Prison|verlan|Mythologie")
# Mentions qui ne signalent pas un vocabulaire de spécialiste.
MENTIONS_ORDINAIRES = {"Absolument", "Au masculin", "Au féminin", "Surtout au pluriel", "Au pluriel",
                       "Affectueux", "Aujourd’hui", "Antéposé", "Postposé", "Mélioratif", "Avec le",
                       "Familier", "Plus courant", "Puériculture"}
TRADUCTIONS_SPECIALITE = 8   # un sens de spécialité reste courant s'il est autant traduit
# Sens jamais affichés, même si aucun autre n'existe.
INCONVENANT = re.compile(
    r"\b(sexe|sexuel\w*|pénis|vulve|vagin\w*|testicules?|coït|copuler|prostitu\w*|masturb\w*|"
    r"fellation|sodom\w*|menstru\w*|excréments?|caca|derrière humain)\b", re.IGNORECASE)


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
    """1 : usuel ; 2 : familier ou de spécialité ; 3 : hors d'usage ou régional ; None : jamais."""
    if commun.est_renvoi(sens) or commun.sens_grossier(sens) or not sens.get("glosses"):
        return None
    tags = set(sens.get("tags", []))
    mentions = sens.get("raw_tags", [])
    cats = commun.categories_sens(sens)
    if (tags & SENS_ECARTES or any(c in cats for c in CATEGORIES_ECARTEES)
            or "France" not in mentions and any(MENTIONS_ECARTEES.search(m) for m in mentions)):
        # Faute de mieux seulement, et jamais un sens péjoratif ou injurieux.
        return None if commun.sens_injurieux(sens) else 3
    if ("familiar" in tags or sens.get("topics") or set(mentions) - MENTIONS_ORDINAIRES
            or SECONDAIRE.search(sens["glosses"][-1])):
        return 2
    return 1


def texte_sens(mot, sens):
    texte = nettoyer(sens["glosses"][-1])
    # Une parenthèse qui répète le mot (« vaccin préventif ») est retirée plutôt que le sens.
    texte = re.sub(r"\s*\([^()]*\)", lambda m: "" if commun.contient_le_mot(m[0], mot) else m[0], texte)
    if (len(texte) < 4 or texte.endswith(":") or INCONVENANT.search(texte)
            or re.search(r"Définition manquante|Étymologie manquante|cliquant ici", texte)
            or commun.contient_le_mot(texte, mot)
            or re.match(r"(Pluriel|Féminin|Variante|Ancienne orthographe|Orthographe|Synonyme|"
                        r"Antonyme|Diminutif|Abréviation)\b", texte)):
        return None
    return raccourcir(texte)


def poids(sens, ordre):
    """Signes qu'un sens est courant : traductions, exemples, place dans la page."""
    return sens.get("traductions", 0) + 2 * sens.get("exemples", 0) + max(0, 4 - ordre)


def candidats(mot, entrees):
    liste = []
    for paquet, e in enumerate(entrees):
        for ordre, s in enumerate(e.get("senses", [])):
            rang = rang_sens(s)
            texte = rang and texte_sens(mot, s)
            if texte:
                liste.append({"rang": rang, "poids": poids(s, ordre), "place": (paquet, ordre),
                              "nature": e["pos"], "familier": "familiar" in s.get("tags", []), "texte": texte, "traductions": s.get("traductions", 0)})
    meilleur = max((c["poids"] for c in liste if c["rang"] < 3), default=0)
    for c in liste:
        # En tête de page, familier ou spécialisé (papa, l'ours) : c'est le sens principal.
        # Spécialité très traduite (la souris de l'ordinateur) : devenue courante.
        if c["rang"] == 2 and not SECONDAIRE.search(c["texte"]) and (
                c["place"][1] == 0
                or not c["familier"] and c["traductions"] >= TRADUCTIONS_SPECIALITE and c["poids"] >= meilleur / 4):
            c["rang"] = 1
    return liste


def definitions(mot, entrees, frequences):
    """Renvoie (1 à 3 définitions, vrai si elles sont d'un usage actuel).

    Natures : de la plus fréquente à la moins fréquente, les rares (moins du cinquième
    de la principale) seulement faute de mieux. Dans une nature : le premier sens
    du Wiktionnaire, puis les mieux attestés (traductions, exemples)."""
    tous = candidats(mot, entrees)
    if not tous:
        return [], False
    plafond = max(frequences.values())
    courantes = [c for c in tous if frequences.get(c["nature"], 0) >= plafond / 5] or tous
    niveau = min(c["rang"] for c in courantes)
    if niveau == 3:
        courantes, niveau = tous, min(c["rang"] for c in tous)
    utiles = [c for c in courantes if c["rang"] == niveau]
    natures = sorted({c["nature"] for c in utiles}, key=lambda n: (-frequences.get(n, 0), n))[:3]
    groupes = []
    for nature in natures:
        sens = sorted((c for c in utiles if c["nature"] == nature), key=lambda c: (-c["poids"], c["place"]))
        seuil = max(6, sens[0]["poids"] / 5)
        # Le premier sens d'une page passe devant, sauf s'il est bien moins attesté (« train »).
        tete = [c for c in sens if c["place"][1] == 0 and c["poids"] >= sens[0]["poids"] / 4]
        principal = min(tete, key=lambda c: c["place"]) if tete else sens[0]
        groupes.append([principal] + [c for c in sens if c is not principal and c["poids"] >= seuil])
    places = [1] * len(groupes)
    for i, g in enumerate(groupes):
        places[i] += min(len(g) - 1, 3 - sum(places))
    resultat = []
    for g, n in zip(groupes, places):
        for c in g[:1] + sorted(g[1:n], key=lambda c: c["place"]):
            if c["texte"] not in resultat:
                resultat.append(c["texte"])
    return resultat, niveau < 3


def mots_crus(wikt, formes, lemmes):
    """Injures et mots crus les plus nets : aucun sens qui ne soit marqué grossier ou
    injurieux, puis leurs formes (pluriels, conjugaisons) qui ne renvoient qu'à eux."""
    def propres(mot):
        return [s for e in wikt.get(mot, []) for s in e.get("senses", []) if not commun.est_renvoi(s)]

    def renvois(mot):
        vises = {r["word"] for e in wikt.get(mot, []) for s in e.get("senses", [])
                 for r in s.get("form_of", []) + s.get("alt_of", []) if r.get("word")}
        return vises | lemmes.get(mot, set())

    # Un mot qui renvoie aussi à un mot ordinaire (« bridée », « faciale ») reste accepté.
    autres = {m: renvois(m) - {m} for m in formes}
    crus = {m for m in formes if propres(m) and all(map(commun.sens_grossier, propres(m)))}
    crus = {m for m in crus if autres[m] <= crus}
    return crus | {m for m in formes if not propres(m) and autres[m] and autres[m] <= crus}


def ecrire(chemin, entete, lignes):
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("".join(f"# {l}\n" for l in entete))
        f.write("".join(l + "\n" for l in lignes))


def main(lexique, extrait, racine):
    exclus = commun.lire_exclus(os.path.join(os.path.dirname(os.path.abspath(__file__)), "exclus.txt"))
    formes, natures, bases = set(), collections.defaultdict(dict), collections.defaultdict(dict)
    lemmes = collections.defaultdict(set)
    for l in commun.lire_lexique(lexique):
        mot = l["Mot"]
        if not commun.jouable(mot):
            continue
        formes.add(mot)
        lemmes[mot].add(l["Lemme"])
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

    corrections, ecrites = {}, set()
    for champs in commun.lire_tsv(os.path.join(os.path.dirname(os.path.abspath(__file__)), "corrections.tsv")):
        corrections[champs[0]] = champs[1]
        if champs[2:] == ["écrit"]:
            ecrites.add(champs[0])
    defs, actuels = {}, set()
    for mot, lex in bases.items():
        entrees = [e for e in wikt.get(mot, []) if e.get("pos") in lex]
        entrees.sort(key=lambda e: -lex[e["pos"]])
        d, actuel = definitions(mot, entrees, lex)
        if corrections.get(mot) == "-":  # définition retirée à la main
            d = []
        elif mot in corrections:
            d, actuel = corrections[mot].split("|"), True
        if d:
            defs[mot] = d
        if actuel:
            actuels.add(mot)

    crus = mots_crus(wikt, formes, lemmes)
    formes -= crus
    defs = {m: d for m, d in defs.items() if m not in crus}

    exiges = {}
    for mot, lex in natures.items():
        principales = [e for e in wikt.get(mot, []) if e.get("pos") in bases[mot]]
        if (mot in exclus or mot in sigles or mot not in actuels or mot in crus or not re.search("[aeiouy]", cle(mot))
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
           ["mot\tdefinitions séparées par |, puis « écrit » si le texte n'est pas celui du Wiktionnaire",
            "Source : Wiktionnaire en français (fr.wiktionary.org), via kaikki.org, CC BY-SA 4.0"],
           (f"{m}\t{'|'.join(defs[m])}" + ("\técrit" if m in ecrites else "") for m in sorted(defs)))
    page(os.path.join(racine, "docs"), exiges, formes, defs)
    print(f"mots crus retirés ({len(crus)}) : {', '.join(sorted(crus))}")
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
<title>Mello : les mots du jeu</title>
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
