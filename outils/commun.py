"""Règles partagées entre la fabrication des mots et le contrôle."""
import gzip
import json
import re
import unicodedata

LETTRES = re.compile(r"^[a-zàâäéèêëîïôöùûüçœæÿ]+$")
LONGUEUR_MIN, LONGUEUR_MAX = 3, 7
INJURE = re.compile(r"\b(nègres?|négresse|pédéraste|putain|salope|connard)\b", re.IGNORECASE)
POS_WIKT = {"NOM": "noun", "ADJ": "adj", "VER": "verb"}


def cle(mot):
    """Forme de la roue : minuscules, sans accent, ligatures développées."""
    mot = mot.lower().replace("œ", "oe").replace("æ", "ae")
    return "".join(c for c in unicodedata.normalize("NFD", mot) if not unicodedata.combining(c))


def jouable(mot):
    return bool(LETTRES.match(mot)) and LONGUEUR_MIN <= len(cle(mot)) <= LONGUEUR_MAX


def lire_lexique(chemin):
    with open(chemin, encoding="utf-8") as f:
        noms = [n.split("_", 1)[1] for n in f.readline().rstrip("\n").split("\t")]
        for ligne in f:
            yield dict(zip(noms, ligne.rstrip("\n").split("\t")))


def forme_de_base(ligne):
    """Nom au singulier, adjectif au masculin singulier, verbe à l'infinitif."""
    nature = ligne["Cgram"]
    if nature not in POS_WIKT or ligne["IsLem"] != "1" or ligne["Mot"] != ligne["Lemme"]:
        return False
    if nature == "VER":
        return "inf" in ligne["InfoVER"]
    if ligne["Nombre"] == "p":
        # Seuls restent les noms qui n'existent qu'au pluriel (leur propre lemme).
        return nature == "NOM"
    return nature == "NOM" or ligne["Genre"] != "f"


def lire_wiktionnaire(chemin, mots=None):
    """Entrées françaises, lues en flux ; `mots` limite aux mots demandés."""
    with gzip.open(chemin, "rt", encoding="utf-8") as f:
        for ligne in f:
            if '"lang_code": "fr"' not in ligne and '"lang_code":"fr"' not in ligne:
                continue
            e = json.loads(ligne)
            if e.get("lang_code") == "fr" and (mots is None or e.get("word") in mots):
                yield e


def est_sigle(entree):
    return any(c.startswith(("Sigles", "Acronymes", "Abréviations", "Symboles"))
               for c in entree.get("categories", []))


def categories_sens(sens):
    return " ".join(sens.get("categories", []))


def sens_grossier(sens):
    tags = set(sens.get("tags", []))
    cats = categories_sens(sens)
    return bool(tags & {"vulgar", "offensive"}) or "vulgaires" in cats or "Insultes" in cats


def sens_injurieux(sens):
    """Injurieux, raciste, ou péjoratif et familier : jamais affiché, même faute de mieux."""
    tags = set(sens.get("tags", []))
    if "offensive" in tags or INJURE.search(" ".join(sens.get("glosses", [])[-1:])):
        return True
    if "pejorative" in tags and tags & {"slang", "familiar", "very-familiar"}:
        return True
    cats = categories_sens(sens) + " " + " ".join(sens.get("raw_tags", []))
    return any(c in cats for c in ("injurieux", "Injurieux", "Insulte", "Raciste"))


def est_renvoi(sens):
    return bool(set(sens.get("tags", [])) & {"form-of", "alt-of"}) or "form_of" in sens or "alt_of" in sens


def mot_marque(entrees):
    """Un mot est « marqué grossier ou injurieux » si, pour l'une de ses entrées
    (nom, adjectif, verbe), le premier sens l'est ou au moins la moitié des sens.
    Un sens injurieux secondaire (« vache », « âne ») ne suffit pas."""
    for e in entrees:
        sens = [s for s in e.get("senses", []) if not est_renvoi(s)]
        if sens and (sens_grossier(sens[0]) or 2 * sum(map(sens_grossier, sens)) >= len(sens)):
            return True
    return False


def lire_exclus(chemin):
    with open(chemin, encoding="utf-8") as f:
        return {m for ligne in f for m in ligne.split("#")[0].split()}


def contient_le_mot(texte, mot):
    return re.search(rf"(?<![\w]){re.escape(mot)}(s|es|x)?(?![\w])", texte, re.IGNORECASE) is not None


def lire_tsv(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [l.rstrip("\n").split("\t") for l in f if l.strip() and not l.startswith("#")]


def lire_acceptes(chemin):
    """Renvoie l'ensemble des écritures accentuées acceptées."""
    mots = set()
    for champs in lire_tsv(chemin):
        mots.update(champs[1].split(",") if len(champs) > 1 else champs[:1])
    return mots
