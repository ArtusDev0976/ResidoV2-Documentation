---
id: parcours-admin
numero:
titre: Parcours de l’administrateur
groupe: Administration
menu: Mise en service et comptes
---

Le guide administrateur réunit l’exploitation technique, les comptes et les procédures métier. Le rôle **Admin global** donne accès à tous les lotissements. Ce guide n’ajoute aucun droit à un compte.

## Mettre une installation en service

1. **Préparer le serveur.** Installer la base, appliquer le schéma et configurer l’API selon le chapitre Installation. Distinguer environnement de test et environnement utilisé pour la gestion réelle.
2. **Créer le premier administrateur.** Depuis le serveur API, utiliser la commande d’initialisation décrite dans Exploitation technique. Un administrateur global actif existant empêche l’initialisation d’un second par cette commande.
3. **Configurer les clients.** Distribuer l’adresse API adaptée au poste ; ne jamais distribuer les secrets du serveur. Vérifier la connexion avec un compte personnel.
4. **Créer le référentiel.** Créer le lotissement et ses paramètres, les lots et les propriétaires. Associer les propriétaires aux lots avec leurs dates de détention, puis définir les comptes bancaires.
5. **Affecter les rôles.** Donner à chaque intervenant le rôle et le périmètre nécessaires, avec les dates de mandat. Tester avec le compte concerné.
6. **Préparer le cycle financier.** Saisir le budget et les modèles documentaires avant les cotisations. Contrôler une génération sur l’environnement de test avant l’émission réelle.

## Créer ou activer un compte

1. **Ouvrir Paramètres → Utilisateurs.** Rechercher d’abord la personne pour éviter un doublon.
2. **Choisir la personne.** Le compte est lié à une fiche personne. Si elle n’existe pas, créer sa fiche puis revenir à l’administration des utilisateurs.
3. **Renseigner le compte.** Choisir le login et l’état actif. En mode API, le compte est propre à Resido ; ce n’est pas un nouveau compte PostgreSQL nominatif.
4. **Définir les affectations.** Choisir le rôle, le lotissement et les dates. Owner est dérivé de la propriété des lots : il ne s’attribue pas manuellement. Admin global relève d’une procédure d’administration distincte.
5. **Confirmer l’acte sensible.** Les opérations de compte et de rôle peuvent demander une nouvelle vérification du mot de passe.
6. **Contrôler la connexion.** Faire changer le mot de passe provisoire si demandé et vérifier les rubriques disponibles sur le bon serveur.

:::capture captures/18-utilisateurs.png | Administration des comptes avec uniquement des personnes fictives
**Les utilisateurs.** Vérifier l’identité de la personne avant toute modification d’un compte ou de ses rôles.
:::

## Modifier les droits ou désactiver un compte

Ouvrir la personne concernée, modifier les affectations et leurs dates, puis enregistrer. Distinguer **désactivation du compte**, **fin d’un mandat** et **fin de propriété d’un lot** : ces trois changements n’ont pas le même effet. Après modification, faire actualiser la session du client ; le serveur contrôle les droits à chaque opération. Les mandats du comité et les affectations de sécurité des utilisateurs sont deux sujets à vérifier séparément.

## Contrôler une mise en service

| Contrôle | Résultat attendu |
|---|---|
| Compte administrateur | Accès aux quatre guides et aux fonctions d’administration |
| Compte trésorier | Guide comptable et fonctions financières autorisées |
| Compte propriétaire | Guide propriétaire, données limitées à ses lots et périodes |
| Compte métier | Guide utilisateur, rubriques conformes au rôle et au mode de gestion |
| Serveur Localhost / Raspberry | Profil conservé, bonne base et API correspondante |
| Aide sans réseau | HTML et captures chargés depuis les fichiers livrés |

## Audit et accompagnement

Utilisez la page d’audit pour examiner les événements proposés par l’application. Relevez l’auteur, la date, l’objet et l’action ; ne corrigez pas directement une donnée financière en SQL pour contourner une règle métier. Les procédures détaillées de gestion se trouvent ensuite dans ce guide, dans l’ordre du référentiel puis du cycle annuel.
