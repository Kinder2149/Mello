"""Banc d'essai sur l'émulateur réservé au projet (N3).

    python -I outils/banc.py         lance le parcours complet, écrit docs/banc.md
    python -I outils/banc.py demo    ouvre l'application en mode démonstration

L'émulateur démarré ici pour le parcours est arrêté à la fin ; un émulateur
déjà ouvert, ou d'un autre projet, n'est jamais arrêté. En démonstration, il
reste ouvert.
"""

import datetime
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
AVD = "Mello_Test"
AVD_DOSSIER = Path(r"G:\DEV_RAPIDE\android-avd")
SDK = Path(os.environ.get("ANDROID_HOME")
           or Path(os.environ["LOCALAPPDATA"]) / "Android" / "Sdk")
IMAGE = "system-images\\android-36.1\\google_apis_playstore\\x86_64\\"
ADB = str(SDK / "platform-tools" / "adb.exe")
EMULATEUR = str(SDK / "emulator" / "emulator.exe")
FLUTTER = shutil.which("flutter")
PAQUET = "fr.motsdularge.jeu"
VERROU = AVD_DOSSIER / f"{AVD}.verrou"
PARCOURS = "integration_test/parcours_test.dart"


def lancer(commande, delai=900):
    return subprocess.run(commande, cwd=RACINE, capture_output=True, text=True,
                          encoding="utf-8", errors="replace", timeout=delai)


def creer_appareil():
    """Écrit l'appareil de test s'il manque, avec l'image déjà installée."""
    if not (SDK / IMAGE).is_dir():
        sys.exit(f"Image d'émulateur absente : {SDK / IMAGE}")
    dossier = AVD_DOSSIER / f"{AVD}.avd"
    if (dossier / "config.ini").exists():
        return
    dossier.mkdir(parents=True, exist_ok=True)
    reglages = {
        "AvdId": AVD, "avd.ini.displayname": "Mello - test",
        "avd.ini.encoding": "UTF-8", "PlayStore.enabled": "true",
        "abi.type": "x86_64", "hw.cpu.arch": "x86_64", "hw.cpu.ncore": "4",
        "hw.ramSize": "2048", "vm.heapSize": "336",
        "disk.dataPartition.size": "6G", "hw.gpu.enabled": "yes",
        "hw.gpu.mode": "auto", "hw.lcd.width": "1080",
        "hw.lcd.height": "2400", "hw.lcd.density": "420",
        "hw.keyboard": "yes", "hw.mainKeys": "no",
        "image.sysdir.1": IMAGE, "tag.id": "google_apis_playstore",
        "target": "android-36.1", "skin.name": "1080x2400",
        "skin.path": "1080x2400",
    }
    (dossier / "config.ini").write_text(
        "".join(f"{c}={v}\n" for c, v in reglages.items()), encoding="utf-8")
    (AVD_DOSSIER / f"{AVD}.ini").write_text(
        f"avd.ini.encoding=UTF-8\npath={dossier}\n"
        f"path.rel=avd\\{AVD}.avd\ntarget=android-36.1\n", encoding="utf-8")


def appareils():
    lignes = lancer([ADB, "devices"]).stdout.splitlines()[1:]
    return [l.split()[0] for l in lignes if l.startswith("emulator-")]


def appareil_du_projet():
    for serie in appareils():
        nom = lancer([ADB, "-s", serie, "emu", "avd", "name"]).stdout
        if nom.split("\n")[0].strip() == AVD:
            return serie
    return None


def adb(serie, *args):
    return lancer([ADB, "-s", serie, *args]).stdout.strip()


def demarrer(visible):
    """Rend (numéro de série, processus démarré ici ou None)."""
    creer_appareil()
    serie = appareil_du_projet()
    processus = None
    if serie is None:
        pris = appareils()
        port = next(p for p in range(5580, 5600, 2)
                    if f"emulator-{p}" not in pris)
        serie = f"emulator-{port}"
        options = ["-avd", AVD, "-port", str(port), "-no-snapshot",
                   "-no-boot-anim", "-no-audio"]
        if not visible:
            options.append("-no-window")
        processus = subprocess.Popen(
            [EMULATEUR, *options],
            env={**os.environ, "ANDROID_AVD_HOME": str(AVD_DOSSIER)},
            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP)
    fin = time.time() + 300
    while time.time() < fin:
        if (adb(serie, "shell", "getprop", "sys.boot_completed") == "1"
                and "package:" in adb(serie, "shell", "pm", "path", "android")):
            return serie, processus
        if processus and processus.poll() is not None:
            break
        time.sleep(3)
    arreter(serie, processus)
    sys.exit("L'émulateur du projet n'a pas démarré.")


def arreter(serie, processus):
    if processus is None:
        return
    adb(serie, "emu", "kill")
    try:
        processus.wait(60)
    except subprocess.TimeoutExpired:
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(processus.pid)],
                       capture_output=True)


def version():
    commit = lancer(["git", "log", "-1", "--format=%h"]).stdout.strip()
    modifie = lancer(["git", "status", "--porcelain", "--", "lib", "android",
                      "assets", "integration_test", "pubspec.yaml"]).stdout
    return commit + (" + changements non enregistrés" if modifie else "")


def parcours():
    debut = time.time()
    code = version()
    serie, processus = demarrer(visible=False)
    try:
        resultat = lancer([FLUTTER, "test", PARCOURS, "-d", serie], delai=1500)
    finally:
        arreter(serie, processus)
    vert = resultat.returncode == 0
    duree = int(time.time() - debut)
    page = (
        "# Banc d'essai : dernier passage\n\n"
        f"- Date : {datetime.datetime.now():%Y-%m-%d %H:%M}\n"
        f"- Version du code : {code}\n"
        f"- Niveau : N3, émulateur {AVD}\n"
        f"- Parcours complet ({PARCOURS}) : {'VERT' if vert else 'ROUGE'}\n"
        f"- Durée : {duree} s (préparation et compilation comprises)\n")
    if not vert:
        fin = (resultat.stdout + resultat.stderr).strip().splitlines()[-30:]
        page += "\n## Cause\n\n```\n" + "\n".join(fin) + "\n```\n"
    (RACINE / "docs" / "banc.md").write_text(page, encoding="utf-8")
    # La console de Windows ne sait pas tout écrire : la page, elle, est complète.
    sortie = sys.stdout.encoding or "utf-8"
    print(page.encode(sortie, "replace").decode(sortie))
    return 0 if vert else 1


def demonstration():
    serie, _ = demarrer(visible=True)
    construit = lancer([FLUTTER, "build", "apk", "--debug", "-t",
                        "integration_test/demonstration.dart"])
    if construit.returncode:
        sys.exit(construit.stdout[-2000:] + construit.stderr[-2000:])
    # L'appareil de test seulement : une version signée autrement gênerait.
    adb(serie, "uninstall", PAQUET)
    adb(serie, "install",
        str(RACINE / "build/app/outputs/flutter-apk/app-famille-debug.apk"))
    adb(serie, "shell", "am", "start", "-n", f"{PAQUET}/.MainActivity")
    print(f"Mello est ouvert en démonstration sur {serie}. "
          "Fermer la fenêtre de l'émulateur pour l'arrêter.")
    return 0


def principal():
    if not FLUTTER:
        sys.exit("flutter introuvable.")
    try:
        verrou = os.open(VERROU, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
    except FileExistsError:
        sys.exit(f"Le banc tourne déjà (ou s'est mal fermé) : {VERROU}")
    try:
        os.close(verrou)
        return demonstration() if sys.argv[1:] == ["demo"] else parcours()
    finally:
        VERROU.unlink()


if __name__ == "__main__":
    sys.exit(principal())
