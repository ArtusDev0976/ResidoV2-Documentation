# Sources du guide d'utilisation

## Guides par profil (30 novembre 2026)

Les quatre sorties `guide-administrateur.html`, `guide-comptable.html`,
`guide-proprietaire.html` et `guide-utilisateur.html` sont générées depuis
`profils/guides.json`. Le manifeste sélectionne des chapitres partagés et des
chapitres propres au profil dans `profils/`. Le guide historique complet reste
généré sous `guide-resido.html`.

```powershell
# Régénérer les captures fictives, dans les deux thèmes, sans connexion métier
# Depuis le dépôt applicatif ResidoV2 :
dotnet run --project ControlsGallery -- --design-preview --export-documentation
# Générer les cinq pages HTML puis contrôler les liens et les images
powershell -File scripts/build-guide.ps1
python scripts/verify-documentation.py
```

`-Profile administrateur`, `comptable`, `proprietaire`, `utilisateur` ou `complete`
permet de ne produire qu’une page. Les fichiers sont publiés sur GitHub Pages dans le dépôt
`ArtusDev0976/ResidoV2-Documentation`. Le menu ouvre les pages en HTTPS. Le menu du compte filtre les guides selon les
rôles actuels ; la propriété dérivée des lots ouvre le guide propriétaire.

Les captures référencées sont exclusivement celles de `captures/documentation/`.
Le générateur associe automatiquement les suffixes `-clair.png` et `-sombre.png`
au nom de la directive de capture. Les anciennes captures ne sont pas modifiées
et ne sont plus copiées dans le paquet. Chaque paire doit exister avant génération.
La provenance et la commande de reproduction sont dans `captures/documentation/provenance.txt`.

Le gabarit embarque styles et scripts sans dépendance distante. Il propose un
interrupteur clair/sombre accessible en bas du menu gauche et une recherche par
chapitre qui occupe la largeur disponible de la page. Les captures
suivent exclusivement le thème courant via les classes CSS `capture-light` et
`capture-dark`. `appTheme=light` ou `appTheme=dark` transmet le thème initial de
Resido ; le choix de l’interrupteur peut ensuite être mémorisé par le navigateur.
Il n’existe pas de liaison permanente avec le processus Resido.

Ne pas ajouter de secret, de configuration réelle de serveur, ni de capture avec
des personnes ou des données financières réelles dans ces guides.

Le chapitre partagé `chapitres/06b-exemples-paiements.md` fournit des scénarios
chiffrés pour les guides administrateur, comptable et utilisateur. Le relevé
`../exemples/releve-demonstration.csv` est téléchargeable dans le guide et livré
avec l’application. Les variantes indépendantes sont identifiées pour éviter
de les additionner au scénario de rapprochement à 2 198 €.

Les images s’ouvrent dans un dialogue natif HTML, comme dans le guide de référence
`docs/guide-comptabilite/Guide-comptabilite-Resido.html` : aperçu adapté à la largeur,
bouton Taille réelle, défilement, fermeture par bouton, fond ou Échap. La visionneuse
garde le thème choisi et rend le focus à la capture après fermeture.

Pour produire une archive des quatre guides, images et exemples :

```powershell
python scripts/package-documentation.py
```

Le fichier `../guide-resido.html` est **généré**. Ne le modifiez pas à la main :
la prochaine génération écraserait vos changements. Tout se passe ici.

```bash
powershell -File scripts/build-guide.ps1
```

Ajoutez `-Inline` pour produire en plus une version autonome, captures
intégrées au fichier, adaptée à un envoi ou à une publication.

## Organisation

| Chemin | Rôle |
|--------|------|
| `chapitres/*.md` | Le contenu, un fichier par chapitre. C'est la seule source. |
| `diagrammes/*.svg` | Les diagrammes, insérés tels quels dans la page. |
| `gabarit.html` | La coque : styles, sommaire latéral, script. Un seul exemplaire. |

L'ordre des chapitres suit l'ordre alphabétique des fichiers — d'où le
préfixe numérique. Pour insérer un chapitre entre deux existants, renumérotez.

## Ce que le générateur fabrique tout seul

Rien de ceci n'est à écrire ni à tenir à jour :

- la numérotation des chapitres et leurs ancres ;
- les ancres des sous-sections (`## Titre` → `#ch6-affecter-un-encaissement`) ;
- le sommaire latéral, ses groupes et ses sous-menus ;
La navigation entre chapitres passe uniquement par le sommaire latéral, qui
suit la lecture : il n'y a pas de liens de pagination en bas de chapitre.

## En-tête de chapitre

Chaque fichier commence par un bloc entre `---` :

```yaml
---
id: ch6                             # identifiant d'ancre, unique
numero: 06                          # vide pour un chapitre non numéroté
titre: Trésorerie                   # titre affiché en tête de chapitre
emplacement: Cycle financier → Trésorerie   # chemin de menu, à droite du titre
groupe: Cycle financier             # regroupement dans le sommaire
menu: Trésorerie                    # intitulé dans le sommaire
---
```

## Écriture du contenu

Markdown habituel : `##` pour une sous-section, `###` pour un intertitre,
`**gras**`, `` `code` ``, `[lien](url)`, listes à puces, tableaux.

Les **listes numérotées** deviennent des séquences d'étapes. Un premier
paragraphe en gras seul sur sa ligne devient le titre de l'étape :

```markdown
1. **Créer le budget de l'année**
   Un seul budget par lotissement et par année.
```

Le **HTML brut passe tel quel**. C'est ainsi qu'on place une pastille de
statut dans un tableau :

```markdown
| <span class="chip a">Impayée</span> | Échéance dépassée |
```

Pastilles disponibles : `n` neutre, `o` vert, `w` ambre, `a` rouge.

### Blocs spéciaux

```markdown
:::note tip | Titre de l'encart
Le corps de l'encart.
:::
```

Variantes : `:::note` (neutre), `:::note tip` (conseil, liseré indigo),
`:::note blocking` (avertissement, liseré rouge). Le titre après `|` est
facultatif.

```markdown
:::capture captures/06-cotisations.png | Texte alternatif décrivant l'image
**La page Cotisations.** La légende, qui explique ce qu'il faut y voir.
:::
```

```markdown
:::diagramme affectation.svg | Description longue pour les lecteurs d'écran
**L'affectation d'un encaissement.** La légende du schéma.
:::
```

Le fichier est cherché dans `diagrammes/`. Le texte après `|` remplace
l'attribut `aria-label` du SVG : c'est lui qui décrit le schéma à qui ne le
voit pas, il doit donc énoncer ce que la figure montre, pas seulement la nommer.

## Ajouter une capture d'écran

Déposez le PNG dans `../captures/` et référencez-le par
`captures/nom-du-fichier.png`. Les captures livrées sont rendues depuis les vues
de production sur le jeu de données fictives Les Jardins du Lac, dans les deux thèmes.

## Alignement des colonnes chiffrées

Une cellule de tableau entièrement numérique — ou réduite à un `code` court —
reçoit automatiquement des chiffres à chasse fixe et reste sur une ligne.
Aucune syntaxe à écrire.
