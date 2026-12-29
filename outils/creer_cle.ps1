# Crée la clé de signature de Mello, une seule fois.
# A lancer par Kinder dans son propre terminal :
#   powershell -ExecutionPolicy Bypass -File outils\creer_cle.ps1
# Ne remplace jamais une clé existante.

$ErrorActionPreference = 'Stop'

$racine = Split-Path -Parent $PSScriptRoot
$dossierCles = 'V:\DEV\keys'
$cle = Join-Path $dossierCles 'mello.jks'
$fichierCles = Join-Path $racine 'android\key.properties'

function Trouver-Keytool {
    $commande = Get-Command keytool -ErrorAction SilentlyContinue
    if ($commande) { return $commande.Source }
    $candidats = @()
    if ($env:JAVA_HOME) { $candidats += (Join-Path $env:JAVA_HOME 'bin\keytool.exe') }
    foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if ($base) {
            $candidats += (Join-Path $base 'Android\Android Studio\jbr\bin\keytool.exe')
            $trouves = Get-ChildItem -Path (Join-Path $base 'Java\*\bin\keytool.exe') -ErrorAction SilentlyContinue
            foreach ($t in $trouves) { $candidats += $t.FullName }
        }
    }
    foreach ($c in $candidats) {
        if ($c -and (Test-Path -LiteralPath $c)) { return $c }
    }
    return $null
}

function Convertir-Texte([System.Security.SecureString]$secret) {
    $pointeur = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
    try {
        return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointeur)
    }
    finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointeur)
    }
}

function Lire-MotDePasse {
    while ($true) {
        $p1 = Convertir-Texte (Read-Host -AsSecureString 'Choisis un mot de passe (6 caractères minimum)')
        $p2 = Convertir-Texte (Read-Host -AsSecureString 'Retape-le pour vérifier')
        if ($p1 -cne $p2) {
            Write-Host 'Les deux mots de passe ne sont pas identiques. On recommence.'
            continue
        }
        if ($p1.Length -lt 6) {
            Write-Host 'Il faut au moins 6 caractères. On recommence.'
            continue
        }
        if ($p1 -match '[^\x21-\x7E]' -or $p1 -match '[\\:=#!]') {
            Write-Host 'Caractères non permis : pas d''espace, pas d''accent, et pas les signes \ : = # !. On recommence.'
            continue
        }
        return $p1
    }
}

Write-Host ''
Write-Host 'Création de la clé de signature de Mello.'
Write-Host ''

if (Test-Path -LiteralPath $cle) {
    Write-Host "Une clé existe déjà : $cle. Rien n'a été changé."
    exit 1
}
if (Test-Path -LiteralPath $fichierCles) {
    Write-Host "Le fichier android\key.properties existe déjà. Rien n'a été changé."
    exit 1
}

$keytool = Trouver-Keytool
if (-not $keytool) {
    Write-Host 'keytool est introuvable. Installer Android Studio (ou un JDK), puis relancer ce script.'
    exit 1
}

$motDePasse = Lire-MotDePasse

New-Item -ItemType Directory -Path $dossierCles -Force | Out-Null

$arguments = @(
    '-genkeypair',
    '-keystore', $cle,
    '-storetype', 'PKCS12',
    '-alias', 'mello',
    '-keyalg', 'RSA',
    '-keysize', '2048',
    '-validity', '10000',
    '-storepass', $motDePasse,
    '-keypass', $motDePasse,
    '-dname', 'CN=Mello, C=FR'
)
& $keytool @arguments
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $cle)) {
    Write-Host "La clé n'a pas pu être créée. Rien d'autre n'a été changé."
    exit 1
}

$cheminCle = $cle -replace '\\', '/'
$contenu = "storePassword=$motDePasse`r`nkeyPassword=$motDePasse`r`nkeyAlias=mello`r`nstoreFile=$cheminCle`r`n"
[System.IO.File]::WriteAllText($fichierCles, $contenu, (New-Object System.Text.UTF8Encoding $false))
$motDePasse = $null

Write-Host ''
Write-Host "C'est fait."
Write-Host "La clé est dans : $cle"
Write-Host "Le mot de passe est dans : $fichierCles (ce fichier n'est jamais envoyé sur git)."
Write-Host "Garde une copie de la clé (mello.jks) et du mot de passe, à un endroit sûr et à part."
Write-Host "Sans eux, il ne sera plus possible de mettre l'application à jour. Ne les donne à personne."
Write-Host ''
Read-Host 'Appuie sur Entrée pour fermer'
