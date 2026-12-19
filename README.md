# Documentation Resido

Projet indépendant de documentation HTML de Resido.

Site prévu : https://artusdev0976.github.io/ResidoV2-Documentation/

Les quatre guides sont accessibles depuis `docs/index.html` : administrateur,
comptable (trésorier), propriétaire et utilisateur. Le thème clair/sombre et la
visionneuse de captures fonctionnent dans la page. Les exemples expliquent la
saisie manuelle et l'importation d'un relevé, avec un CSV fictif téléchargeable.

## Construire et vérifier

Depuis ce dépôt, avec PowerShell, Python 3 et Node.js :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-guide.ps1
python scripts/verify-documentation.py
node scripts/verify-documentation-behavior.cjs
python scripts/package-documentation.py
```

Le projet `Resido.Documentation.csproj` peut aussi être ouvert dans Visual Studio.
`dotnet build` régénère les guides ; `dotnet msbuild -t:VerifyDocumentation`
exécute les contrôles. Avec Linux/macOS, utiliser `pwsh` à la place de `powershell`.

Modifier les fichiers de `docs/guide-utilisation/src/`, puis régénérer les HTML.
Les captures clair/sombre dans `captures/documentation/` utilisent des données
fictives. Leur outil de génération reste dans le projet applicatif ControlsGallery.
Les anciens guides de comptabilité et de mouvements sont conservés comme références.

## Publier sur GitHub Pages

Le workflow `.github/workflows/documentation.yml` reconstruit, vérifie et déploie
uniquement le dossier `docs/` à chaque push sur `main`.

La publication depuis le poste nécessite PowerShell, Python, Git et GitHub CLI.
Node.js est facultatif sur le poste : s'il est présent, le script vérifie aussi
les interactions localement. Ces tests restent obligatoires sur GitHub, où Node.js
est installé automatiquement avant le déploiement.

Pour la première publication, depuis ce répertoire avec GitHub CLI connecté
(le droit `workflow` permet de publier le déploiement automatique) :

```powershell
gh auth login -h github.com -p https -w --scopes workflow
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/publish-github.ps1
```

Ce script crée le dépôt public `ArtusDev0976/ResidoV2-Documentation` s'il n'existe
pas, pousse la branche `main` et configure Pages pour GitHub Actions. Il ne publie
aucun fichier de l'application, de configuration locale ou de base de données.
