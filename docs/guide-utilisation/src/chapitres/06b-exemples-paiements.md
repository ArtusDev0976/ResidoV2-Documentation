---
id: exemples-paiements
numero:
titre: Exemples pratiques : paiements, acomptes et factures
emplacement: Banque → Mouvements
groupe: Cycle financier
menu: Exemples de saisie et d’import
---

Ces exemples utilisent des **données fictives** pour le lotissement **Les Jardins du Lac**. Ils présentent deux chemins : **saisir un mouvement à la main** ou **importer la ligne du relevé bancaire**, puis l’affecter au bon dossier. Pour une même opération, choisissez un seul chemin. Les procédures concernent les comptes autorisés à tenir la trésorerie.

## Le dossier de démonstration

| Élément | Valeur de l’exemple |
|---|---|
| Compte sélectionné | Compte courant du lotissement Les Jardins du Lac |
| Solde d’ouverture au 01/01/2026 | 2 000,00 € |
| Propriétaire et lot | Sophie Martin, lot 24 |
| Cotisation annuelle déjà préparée | 450,00 €, dont 150,00 € d’acompte et 300,00 € de solde |
| Facture fournisseur | Jardin Exemple, FOUR-2026-041, entretien des espaces verts, 240,00 € |
| Opérations du relevé de démonstration | Acompte +150 €, solde +300 €, facture −240 €, frais bancaires −12 € |

Le budget, le lot, la propriété et la cotisation doivent déjà être correctement renseignés. L’appel demande une somme au propriétaire ; **l’encaissement enregistre l’argent réellement reçu**. Le paiement d’un acompte ne crée pas une deuxième cotisation annuelle.

Le fichier fourni contient uniquement les quatre opérations ci-dessus. Pour le contrôle de solde, on suppose qu’aucun autre mouvement n’existe sur ce compte pendant la période. Les cas « paiement partiel », « trop-perçu », « remise de chèques » et « transfert » sont des variantes indépendantes ; ils ne sont pas dans ce CSV.

## Le parcours manuel, du formulaire à l’enregistrement

1. **Choisir le compte.** Ouvrir **Banque → Mouvements** et vérifier le compte et le lotissement.
2. **Ouvrir Saisir un paiement.** Renseigner une date, un moyen de paiement, un montant positif et un libellé précis. Cocher **Sortie d’argent** pour une dépense ; laisser décoché pour une recette.
3. **Préciser la situation bancaire.** Cocher **Cette opération apparaît déjà sur le relevé bancaire** seulement lorsque l’opération est effectivement visible à la banque. Un chèque préparé reste en attente.
4. **Vérifier avant enregistrement.** Cliquer sur ce bouton. La saisie arrive dans un aperçu de contrôle, comme lors d’un import. À ce stade, le mouvement n’est pas encore définitivement enregistré.
5. **Traiter les correspondances.** Si une ligne similaire existe, vérifier le compte, le montant, la référence et la date. Choisir l’opération existante quand il s’agit du même paiement. Confirmer une nouvelle opération distincte uniquement si les deux paiements ont réellement eu lieu.
6. **Enregistrer les lignes cochées.** Vérifier les lignes à inclure puis utiliser ce bouton. Revenir aux mouvements, ouvrir la ligne enregistrée et effectuer l’affectation décrite dans le cas choisi ci-dessous.

:::capture captures/25-saisie-paiement.png | Repères du formulaire de saisie d’un paiement
**Repérer les champs.** La capture illustre le formulaire ; utilisez les dates et montants indiqués dans le tableau de chaque scénario.
:::

## Le parcours par importation d’un relevé

<a href="exemples/releve-demonstration.csv" download>Télécharger le relevé fictif de démonstration (CSV)</a>

Ce fichier est destiné à un environnement de démonstration. Un relevé réel doit provenir de la banque correspondant au compte sélectionné.

1. **Choisir le compte puis Importer un relevé.** Sélectionner le CSV de démonstration, ou un relevé réel compatible. Resido lit les CSV et OFX ; le PDF pris en charge correspond au format CIC textuel reconnu par l’application.
2. **Choisir la source si nécessaire.** Pour un fichier contenant plusieurs comptes, choisir le bon compte source. Vérifier la concordance avec le compte de destination ; un numéro de compte incompatible est refusé.
3. **Contrôler l’aperçu.** Le CSV fourni doit proposer quatre lignes avec les signes **+150, +300, −240 et −12**. En import, le signe porte le sens de l’opération : les dépenses sont négatives. Dans le formulaire manuel, le montant est positif et c’est la case Sortie d’argent qui porte ce sens.
4. **Vérifier le compte destinataire.** Cocher la confirmation du compte après contrôle. Un CSV sans numéro de compte, comme celui fourni, exige toujours cette vérification manuelle.
5. **Examiner les correspondances.** Relier chaque paiement déjà saisi à sa ligne existante. Exclure ce qui ne doit pas être enregistré. Une ligne déjà importée peut être reconnue et ne plus être proposée.
6. **Enregistrer les lignes cochées.** Revenir à la liste puis ouvrir chaque mouvement pour le rattacher à sa cotisation, à sa facture ou à un classement. **Importer les lignes ne remplace pas leur affectation.**

| Date | Libellé du CSV | Montant importé | Traitement après import |
|---|---|---|---|
| 10/01/2026 | Acompte cotisation 2026 - lot 24 - Sophie Martin | +150,00 € | Affecter 150 € à l’acompte de Sophie Martin |
| 15/06/2026 | Solde cotisation 2026 - lot 24 - Sophie Martin | +300,00 € | Affecter 300 € au solde de la même cotisation |
| 20/06/2026 | Virement Jardin Exemple FOUR-2026-041 | −240,00 € | Régler la facture existante, ou la créer depuis ce débit si elle manque |
| 30/06/2026 | Frais de tenue de compte juin 2026 | −12,00 € | Classer en Frais bancaires |

## Exemple 1 : recevoir un acompte de 150 €

**Situation :** Sophie Martin doit 450 € sur la cotisation 2026 du lot 24. Elle verse 150 € le 10 janvier.

| Champ / étape | Saisie manuelle | Depuis le relevé |
|---|---|---|
| Mouvement à utiliser | Nouvelle saisie sur le compte courant | Ligne du 10/01/2026 déjà importée |
| Date et moyen | 10/01/2026 ; Virement | Vérifier la date et les informations du relevé |
| Montant | 150,00 €, Sortie d’argent décochée | +150,00 € |
| Libellé | Acompte cotisation 2026 - lot 24 - Sophie Martin | Conserver le libellé bancaire après vérification |
| Confirmation bancaire | Cocher si le virement figure réellement sur le relevé | Le relevé représente une opération confirmée en banque |

1. **Retrouver le mouvement.** Après enregistrement manuel ou import, utiliser **Ouvrir** sur l’entrée de 150 €.
2. **Choisir Facture / cotisation.** Sélectionner Sophie Martin, puis la cotisation 2026 du lot 24.
3. **Renseigner l’affectation.** Inscrire **150,00 €** sur la ligne de cotisation et cocher **Acompte**. Vérifier le propriétaire, le lot et l’exercice.
4. **Enregistrer l’affectation.** Contrôler ensuite le détail du mouvement et l’historique de la cotisation.

**Résultat attendu :** un seul encaissement de 150 €, 150 € perçus sur une cotisation de 450 € et **300 € restant à payer**. Le montant encore disponible sur ce mouvement est nul. S’il est confirmé, le solde bancaire passe de 2 000 € à **2 150 €**.

## Exemple 2 : recevoir le solde de 300 €

**Situation :** l’acompte de l’exemple 1 est déjà enregistré. Sophie verse les 300 € restants le 15 juin.

| Champ / étape | Saisie manuelle | Depuis le relevé |
|---|---|---|
| Mouvement | Saisir une entrée de 300 € au 15/06/2026 | Ouvrir la ligne importée de +300 € |
| Moyen et sens | Virement ; Sortie d’argent décochée | Vérifier qu’il s’agit bien d’un crédit |
| Libellé | Solde cotisation 2026 - lot 24 - Sophie Martin | Vérifier la référence du lot et du propriétaire |
| Affectation | Même cotisation ; montant 300 € ; Acompte décoché | Même sélection et même affectation de 300 € |

Enregistrer le mouvement selon le parcours choisi, puis ouvrir sa fiche. Choisir **Facture / cotisation**, Sophie Martin et la cotisation concernée. Affecter **300 € sans cocher Acompte**, puis enregistrer.

**Résultat attendu :** 150 € d’acompte + 300 € de solde = **450 € encaissés**, reste dû **0 €**. Le compte courant atteint **2 450 €** si ces deux entrées sont confirmées et qu’aucun autre mouvement n’est présent. Ne ressaisissez pas les 150 € déjà encaissés.

## Exemple 3 : paiement partiel ou trop-perçu

Ces variantes partent toutes les deux d’une cotisation à laquelle il reste **300 €** à payer. Elles remplacent le règlement du solde de l’exemple 2.

| Situation | Saisie manuelle | Import du relevé | Affectation et résultat |
|---|---|---|---|
| Le propriétaire ne verse que 100 € | Saisir une entrée de 100 €, avec une référence explicite | Retrouver la ligne de +100 € | Affecter 100 € au solde, Acompte décoché. Il reste 200 € dus |
| Le propriétaire verse 350 € | Saisir une entrée de 350 € | Retrouver la ligne de +350 € | Affecter 300 € au solde et conserver les 50 € excédentaires comme avance du même propriétaire |
| Le propriétaire n’est pas identifié | Saisir la référence bancaire réelle | Conserver le libellé importé | Laisser le mouvement à traiter jusqu’à identification ; ne pas choisir un propriétaire au hasard |

Pour le trop-perçu, laisser **Conserver le reste comme avance de ce propriétaire** coché et vérifier le propriétaire avant validation. Retrouver plus tard ce **mouvement d’origine** dans le suivi des opérations à traiter ou avances, puis affecter sa part disponible à la nouvelle cotisation. L’utilisation des 50 € déjà reçus ne crée pas de nouvel encaissement bancaire.

## Exemple 4 : régler une facture existante de 240 €

**Situation :** une facture de Jardin Exemple a été reçue pour l’entretien des espaces verts.

| Champ de la facture | Valeur à saisir |
|---|---|
| Lotissement | Les Jardins du Lac |
| Prestataire | Jardin Exemple ; créer sa fiche avant la facture si elle manque |
| Référence / numéro | FOUR-2026-041 |
| Libellé | Entretien des espaces verts - juin 2026 |
| Date de facture / échéance | 12/06/2026 / 20/06/2026 |
| Montant | 240,00 € |
| Catégorie et budget | Espaces verts ; ligne de budget de l’exercice appropriée |

1. **Enregistrer la facture.** Ouvrir **Dépenses → Factures**, vérifier qu’elle n’existe pas déjà, puis renseigner les champs ci-dessus. La facture reste à payer tant qu’aucun règlement n’est lié.
2. **Retrouver le débit.** Pour une saisie manuelle, entrer **240 €**, cocher **Sortie d’argent**, indiquer le 20/06/2026 et la référence FOUR-2026-041, puis passer par le contrôle avant enregistrement. Pour l’import, utiliser directement la ligne **−240 €** du relevé.
3. **Ouvrir et affecter.** Dans le mouvement, choisir **Facture / cotisation** puis la facture Jardin Exemple / FOUR-2026-041. Inscrire 240 € et **Enregistrer l’affectation**. L’action de paiement depuis un mouvement proposée sur la facture permet également de relier ce débit existant.
4. **Contrôler.** Vérifier le détail du mouvement et le dossier de facture : le reste à payer doit être nul.

**Résultat attendu :** une facture de 240 € réglée par **un seul débit de 240 €**. Après les deux encaissements précédents, le solde confirmé passe de 2 450 € à **2 210 €**. Un paiement partiel de 100 € laisserait, lui, 140 € à régler ; ne pas enregistrer un débit confirmé de 240 € si seuls 100 € ont été payés.

## Exemple 5 : créer une facture à partir d’un débit importé

**Autre parcours pour le même débit de 240 € :** la banque contient le paiement, mais la facture n’a pas encore été saisie. Ne pas suivre ce parcours si la facture existe déjà : utiliser alors l’exemple 4.

1. **Ouvrir le débit importé de −240 €.** Choisir **Créer une facture**. Cette action est disponible sur un débit importé éligible : non rapproché, sans affectation ni classement et hors transfert interne.
2. **Vérifier le partenaire.** Choisir **Partenaire existant** pour Jardin Exemple. Si sa fiche manque, **Créer manuellement** permet de saisir son nom et son service ; **Créer automatiquement** propose un nom d’après le libellé bancaire, à vérifier. Cette proposition n’effectue aucune recherche d’entreprise sur Internet.
3. **Compléter le justificatif.** Saisir FOUR-2026-041, le libellé et la catégorie Espaces verts. Le montant reprend **tout le débit, soit 240 €**. Remplacer la date bancaire proposée par le **12/06/2026**, date réelle de facture, si nécessaire.
4. **Créer la facture et lier le règlement.** Contrôler ensuite la facture payée et l’affectation sur le mouvement d’origine.

**Résultat attendu :** la facture et son règlement sont liés au débit importé, sans nouvelle sortie de 240 €. Pour une saisie exclusivement manuelle, suivre le parcours classique **facture puis mouvement** de l’exemple 4. Pour un débit couvrant plusieurs factures, employer les affectations classiques.

## Exemple 6 : saisir et classer 12 € de frais bancaires

| Champ / étape | Saisie manuelle | Depuis le relevé |
|---|---|---|
| Date | 30/06/2026 | Ligne correspondante du relevé |
| Montant et sens | 12,00 € ; Sortie d’argent cochée | −12,00 € |
| Moyen / libellé | Prélèvement si applicable ; Frais de tenue de compte juin 2026 | Vérifier le libellé importé |
| Affectation | Ouvrir puis choisir Frais bancaires | Même classement Frais bancaires |

Enregistrer le mouvement si nécessaire, puis son classement avec **Enregistrer l’affectation**. Le solde confirmé diminue de 12 €. Dans le dossier de démonstration, il passe de 2 210 € à **2 198 €**.

Si ces frais doivent être suivis comme une facture fournisseur avec justificatif, utiliser un partenaire de type Banque et le parcours de facture. Un même débit ne doit pas être traité à la fois comme frais classés et comme règlement d’une facture.

## Exemple 7 : une remise de chèques pour plusieurs propriétaires

**Cas indépendant :** une seule ligne bancaire de **450 €** regroupe un chèque de Martin de **150 €** et un chèque de Durand de **300 €**.

1. **Créer ou importer une seule entrée de 450 €.** En saisie manuelle, utiliser un libellé « Remise de chèques Martin 150 + Durand 300 » et confirmer seulement lorsque la remise figure à la banque. Par import, réutiliser la ligne de +450 €.
2. **Affecter la part de Martin.** Sélectionner son dossier, saisir 150 € sur la bonne cotisation et choisir Acompte selon la nature de son règlement. **Décocher Conserver le reste comme avance de ce propriétaire** : les 300 € restants appartiennent à Durand.
3. **Rouvrir le même mouvement.** Sélectionner Durand, affecter ses 300 € à son dossier puis enregistrer.
4. **Vérifier les deux affectations.** Le total affecté est 150 € + 300 € = **450 €**, et le montant disponible est **0 €**.

Conserver le détail de remise comme justificatif. Ne pas ajouter deux nouvelles entrées de 150 € et 300 € en plus de la ligne bancaire globale déjà traitée.

## Exemple 8 : un chèque préparé puis retrouvé à l’import

**Cas indépendant :** un chèque de 150 € est reçu le 10 janvier et apparaît sur le compte le 14 janvier.

1. **Saisir le chèque le 10/01.** Moyen Chèque, montant 150 €, Sortie d’argent décochée, **confirmation bancaire décochée**. Passer par le contrôle puis enregistrer la ligne et l’affectation au bon dossier.
2. **Vérifier les indicateurs.** Avec un solde d’ouverture de 2 000 € et ce seul mouvement, le solde confirmé reste **2 000 €**, les paiements en attente représentent **+150 €** et le solde prévu atteint **2 150 €**.
3. **Importer le relevé du 14/01.** Sur la ligne de +150 €, choisir le chèque déjà enregistré parmi les correspondances après contrôle du montant, du compte et de la référence. Puis enregistrer les lignes cochées.
4. **Contrôler la confirmation.** Le même mouvement est confirmé à sa date bancaire. Les affectations restent attachées à ce paiement ; ne pas les ressaisir une seconde fois.

**Résultat attendu :** un seul encaissement de 150 €, aucun doublon. Le solde confirmé atteint **2 150 €** et le paiement ne figure plus dans les opérations en attente. Si la correspondance est ambiguë, vérifier les justificatifs avant de valider.

## Autres cas : recettes et transferts

| Cas indépendant | Saisie manuelle | À partir d’un relevé | Contrôle final |
|---|---|---|---|
| Don reçu de 100 € | Entrée de 100 €, référence du don | Utiliser le crédit +100 € | Classer en Autre recette ; ne pas l’affecter à une cotisation sans rapport |
| Intérêts reçus de 8 € | Entrée de 8 €, période des intérêts | Utiliser le crédit +8 € | Classer en Autre recette, garder le justificatif bancaire |
| Virement de 500 € du courant vers l’épargne | Utiliser Transfert entre comptes et choisir les deux comptes de la même ASL | Relier le débit −500 € et le crédit +500 € déjà présents lorsque le formulaire le propose | Deux côtés liés ; aucune recette ni dépense supplémentaire pour l’ASL |

Les classements sont des outils de suivi ; un don enregistré ne produit pas automatiquement un reçu fiscal. Pour un transfert, ne pas cumuler la création d’une nouvelle paire de mouvements avec les deux lignes déjà importées.

## Vérifier le résultat du relevé de démonstration

1. **Contrôler la liste.** Quatre mouvements bancaires : deux entrées (+150 €, +300 €) et deux sorties (−240 €, −12 €). Une affectation ne doit pas ajouter un cinquième mouvement.
2. **Contrôler les dossiers.** Sophie Martin : cotisation de 450 € couverte par 150 € d’acompte et 300 € de solde. Jardin Exemple : facture de 240 € réglée. Frais : 12 € classés.
3. **Vérifier le relevé au 30/06/2026.** Renseigner le solde bancaire réel de l’exemple, **2 198 €**. Le calcul est **2 000 + 150 + 300 − 240 − 12 = 2 198 €** ; l’écart attendu est **0 €**.
4. **Expliquer un écart avant validation.** Vérifier dates, compte, sens des montants, confirmation et doublons. Ne pas ajouter une opération fictive pour forcer le résultat.

Les **affectations** expliquent les mouvements ; le **rapprochement** compare leur effet au relevé bancaire. Un import correctement enregistré peut encore contenir des mouvements à affecter.
