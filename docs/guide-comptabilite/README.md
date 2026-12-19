# Guide comptabilité Resido

Ouvrir `Guide-comptabilite-Resido.html` dans un navigateur. Fichier autonome, images embarquées, recherche, sommaire, agrandissement et impression.

Périmètre : comptes, cotisations, appels, relances, factures et prestataires, mouvements, acomptes et avances, imports et doublons, transferts, rapprochement, budget, reporting, pièces et plan comptable. Fonctions indisponibles et limites actuelles indiquées.

Captures : écrans Avalonia actuels rendus hors connexion avec données fictives, à une résolution triple. Aucun appel aux bases. Toutes les images sont dans `captures/` et embarquées dans le HTML.

Mise à jour du 27 octobre 2026 : formulaires bancaires dédiés, ouverture des mouvements, création d'une facture depuis un débit importé, partenaire existant / manuel / automatique, catégorie proposée selon le partenaire, libellés lisibles et type/catégorie Banque. Le sommaire peut être réduit et son état est mémorisé lorsque le navigateur autorise le stockage local. Recherche, zoom et impression restent disponibles.

Sources conservées dans `src/`. Depuis la racine du projet :

```powershell
dotnet run --project docs/guide-comptabilite/src/capture-tool/guide.csproj -c Release
python docs/guide-comptabilite/src/build_html.py
```

Les captures illustrent la version compilée du projet, pas nécessairement une instance distante qui n'a pas encore été mise à jour.

Références fonctionnelles vérifiées : `BanqueViewModel` et son parcours Factures, `BanqueRepository`, `CotisationGenererViewModel`, `CotisationAppelViewModel`, `FacturesViewModel`, `BudgetsReportingViewModel`, `TresorerieAvanceeViewModel`, `MenuViewModel` et leurs vues. Date : 27 octobre 2026.
