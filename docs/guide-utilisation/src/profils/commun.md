---
id: demarrage
numero:
titre: Se connecter et se repérer
groupe: Prise en main
menu: Connexion et navigation
---

Ce guide décrit la version de bureau Windows de **Resido**. L’aide HTML fonctionne sans Internet ; l’application a besoin de joindre son serveur pour consulter et enregistrer les données. Les exemples « Les Jardins du Lac », les personnes, les lots et les montants des captures sont fictifs.

## Première connexion

1. **Ouvrir Resido.** Lancez l’application installée sur votre poste.
2. **Choisir le serveur.** Si plusieurs profils sont proposés, sélectionnez celui indiqué par votre administrateur. Les comptes et les données de Localhost et de Raspberry sont indépendants. Changer de serveur efface les identifiants saisis et la session en cours.
3. **Saisir vos identifiants.** Utilisez votre compte personnel Resido, puis lancez la connexion. Un mot de passe provisoire peut imposer le choix d’un nouveau mot de passe.
4. **Choisir l’association.** Utilisez le sélecteur de lotissement. Vérifiez le nom affiché avant chaque saisie : les listes et les droits dépendent du lotissement actif.
5. **Ouvrir une rubrique.** Dépliez le groupe du menu latéral, puis choisissez la page. Une rubrique inaccessible peut être désactivée selon vos droits.

La configuration de l’adresse API est une opération d’installation. Demandez l’URL à l’administrateur si aucun profil n’est disponible. Sur un autre PC, `localhost` désigne ce PC et ne permet pas de joindre le serveur d’un collègue.

## Lire une liste et ouvrir une fiche

| Contrôle | Utilisation | Résultat attendu |
|---|---|---|
| Loupe / zone de recherche | Afficher la recherche, saisir un nom, une référence ou un libellé | La liste est limitée aux lignes correspondantes |
| Filtres de statut | Choisir le statut recherché ; revenir à Tous pour élargir | Les lignes et les compteurs suivent les filtres de la page |
| En-tête de colonne | Cliquer si le tri est proposé | L’ordre de la liste change |
| Pagination | Choisir le nombre de lignes puis la page | Les autres résultats deviennent accessibles |
| **F5** | Mettre le focus dans la grille puis appuyer sur F5 | Les données de cette grille sont rechargées |
| **Double-clic** | Double-cliquer sur une ligne | La fiche s’ouvre en édition ou en lecture seule selon vos droits |
| Clic droit | Ouvrir le menu de la ligne | Les actions autorisées sur cette ligne sont proposées |
| Bouton ou case dans une ligne | Cliquer directement sur ce contrôle | Sa propre action est exécutée |

Avant de conclure qu’un élément manque, vérifiez **le serveur, le lotissement, l’exercice, les filtres et la pagination**. Une recherche ne donne pas accès à des données hors de vos droits.

## Utiliser un formulaire

1. **Ouvrir la fiche.** Utilisez le bouton de création, l’action Modifier ou le double-clic selon les droits.
2. **Renseigner les champs.** Vérifiez les données obligatoires et les dates. Choisissez les objets liés dans les listes : lotissement, lot, propriétaire, compte ou prestataire selon le formulaire.
3. **Lire les contrôles.** Un message de validation explique ce qui manque. Corrigez la donnée plutôt que de relancer plusieurs fois l’enregistrement.
4. **Enregistrer une seule fois.** Attendez la confirmation. Si un dialogue de confirmation décrit une conséquence, relisez l’objet et la date concernés avant de valider.
5. **Vérifier le résultat.** Retrouvez la ligne dans la liste. Si nécessaire, utilisez F5. Annuler ou fermer avant enregistrement abandonne la saisie non enregistrée.

## Mon profil, affichage et notifications

Ouvrez le menu du compte en bas du menu latéral, puis **Mon profil** pour consulter vos informations. L’édition d’un autre compte est réservée à l’administration. Les options de mot de passe peuvent demander de confirmer votre identité.

Dans la carte **Identité**, modifier les champs **Prénom**, **Nom** et **Adresse e-mail**, puis cliquer **Enregistrer** lorsque ces champs sont accessibles. **Changer l’avatar** ouvre le choix d’une image ; **Retirer** supprime l’avatar après confirmation. La carte **Accès et rôles** permet de vérifier les affectations affichées. Pour un propriétaire, la partie **Propriétés** rassemble aussi les lots actuels, les cotisations récentes et les derniers procès-verbaux disponibles.

Le menu du compte donne accès à l’affichage et aux paramètres. Le thème et les formats sont des préférences du poste : ils ne modifient pas les montants de la base. La cloche affiche les notifications ; un clic sur une notification ouvre sa destination lorsqu’elle est disponible. La déconnexion se fait depuis le menu du compte.

:::capture captures/17-reglages.png | Paramètres d’affichage de Resido avec sélection du thème
**Les réglages d’affichage.** Les captures suivent automatiquement le thème de la documentation : l’interrupteur clair/sombre du menu gauche change à la fois la page et les captures.
:::

## Ouvrir et personnaliser cette aide

1. **Ouvrir le menu du compte.** Cliquez sur **Aide — Documentation** pour ouvrir le sous-menu des guides.
2. **Choisir votre guide.** Les liens correspondent aux rôles de votre compte. L’administrateur voit les quatre ; plusieurs rôles peuvent donner plusieurs guides.
3. **Changer le thème.** En bas du menu gauche de la page HTML, utilisez l’**interrupteur Clair / Sombre**. Il reste accessible lorsque le sommaire est réduit. Les couleurs de la documentation et les captures changent ensemble. Le bouton fonctionne aussi au clavier avec Entrée ou Espace. Le navigateur mémorise ce choix lorsqu’il autorise le stockage local des fichiers.
4. **Rechercher.** Tapez un ou plusieurs mots dans Rechercher dans ce guide : seuls les chapitres contenant ces mots restent affichés. Effacer la recherche restaure le guide complet.
5. **Agrandir une capture.** Cliquez sur l’image : une fenêtre s’ouvre au-dessus du guide, dans le même onglet. **Taille réelle** permet d’alterner entre l’image adaptée à la fenêtre et ses dimensions d’origine ; utilisez les barres de défilement pour lire les détails. Fermez avec **Fermer**, **Échap** ou un clic à l’extérieur de l’image. Vous retrouvez votre position dans le guide.

Au premier affichage, le guide reprend le thème transmis par Resido, ou celui du système si le fichier est ouvert directement. Un choix clair ou sombre mémorisé par le navigateur est conservé aux ouvertures suivantes. Changer le thème du guide ne change pas celui de l’application. Le guide n’exécute aucune action sur la base de données.

## Résoudre les incidents courants

| Symptôme | Vérification | Suite à donner |
|---|---|---|
| Connexion refusée | Bon serveur, bon compte, saisie du mot de passe | Contacter l’administrateur pour un compte bloqué ou un mot de passe oublié |
| Liste vide | Lotissement, année, recherche, statut et page | Effacer les filtres puis F5 ; demander le contrôle des droits si nécessaire |
| Bouton absent ou désactivé | Rôle, périmètre et état du dossier | Demander à la personne habilitée d’effectuer l’action |
| Enregistrement refusé | Champs obligatoires, dates, doublon ou données liées | Corriger selon le message ; transmettre le texte exact si le refus persiste |
| Document inaccessible | Droit sur le document et disponibilité du fichier | Contacter l’administrateur avec la référence du document |
| Serveur indisponible | Connexion réseau et profil sélectionné | Faire vérifier l’API ; F5 ne redémarre pas un serveur distant |

Pour signaler un problème, indiquez la page, le serveur, le lotissement, l’heure, l’action et le message exact. Ne transmettez jamais votre mot de passe. Une capture destinée au support doit masquer les données personnelles réelles.
