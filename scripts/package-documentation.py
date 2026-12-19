"""Package the offline role guides with their screenshots and worked examples."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
source = root / 'docs' / 'guide-utilisation'
destination = root / 'artifacts' / 'documentation-resido.zip'
guides = [source / f'guide-{profile}.html' for profile in (
    'administrateur', 'comptable', 'proprietaire', 'utilisateur')]
assets = sorted(path for directory in ('captures/documentation', 'exemples')
                for path in (source / directory).rglob('*') if path.is_file())
for path in guides + assets:
    if not path.is_file():
        raise FileNotFoundError(path)
destination.parent.mkdir(exist_ok=True)
with ZipFile(destination, 'w', compression=ZIP_DEFLATED) as archive:
    for path in guides + assets:
        archive.write(path, path.relative_to(source).as_posix())
    archive.writestr('LIRE-MOI.txt', '''DOCUMENTATION RESIDO

Extraire toute cette archive dans un même dossier.
Ouvrir le guide HTML correspondant au profil dans le navigateur.
Conserver les dossiers captures et exemples à côté des guides.
Le guide fonctionne hors connexion.

L'interrupteur du menu gauche change le thème de la page et des captures.
Un clic sur une capture ouvre une fenêtre dans la page : Taille réelle permet
de lire les détails ; Fermer, Échap ou le fond ferme cet aperçu.

Le chapitre Exemples de saisie et d'import contient les parcours manuels
et par relevé pour les acomptes, soldes, factures et autres opérations.
Le fichier exemples/releve-demonstration.csv contient quatre opérations fictives.
Son importation est destinée à un environnement de démonstration.
''')
with ZipFile(destination) as archive:
    assert archive.testzip() is None
    assert 'exemples/releve-demonstration.csv' in archive.namelist()
print(f'{destination}: {len(guides)} guides, {len(assets)} fichiers associes, {destination.stat().st_size} octets')
