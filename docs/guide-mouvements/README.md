# Saisie des mouvements bancaires - guide illustré

Version du 19 octobre 2026. Captures de la véritable interface rendues avec des données fictives ; aucune écriture enregistrée dans les bases.

[Télécharger le guide PDF](Guide-saisie-mouvements-bancaires.pdf)

## 01 - Saisir le paiement

Exemple : acompte reçu de 150 €

1. Ouvrir **Mouvements**, choisir le compte concerné, puis **Saisir un paiement**.
2. Indiquer la date bancaire, **150 €**, le moyen de paiement et un libellé précis.
3. Laisser **Sortie d’argent** décoché : c’est une entrée.
4. Cocher la présence sur le relevé uniquement si les 150 € apparaissent réellement à la banque.
5. Cliquer sur **Vérifier avant enregistrement**.

À préparer : la cotisation 2026 de 450 € doit déjà exister pour le propriétaire. Les noms, montants et références de ce guide sont fictifs.

![Saisir le paiement](captures/saisie.png)

## 02 - Vérifier avant d’enregistrer

Le contrôle des doublons est commun à tous les cas

1. L’aperçu compare la ligne aux mouvements du compte : même montant signé et date compatible.
2. Si c’est la **même opération**, sélectionner l’écriture proposée. Elle sera conservée sans créer un doublon.
3. Si c’est réellement une autre opération, cocher **Nouvelle opération distincte**. Décocher **Inclure** pour écarter une ligne.
4. Cliquer sur **Enregistrer les lignes cochées**.
5. Dans le tableau principal, sélectionner le mouvement puis **descendre sous le tableau** pour l’affecter.

Alternative : « Saisir un relevé manuellement » permet d’ajouter plusieurs lignes à cet aperçu. Une écriture reconnue ne doit jamais être saisie une seconde fois.

![Vérifier avant d’enregistrer](captures/controle.png)

## 03 - Acompte reçu

150 € reçus sur une cotisation annuelle de 450 €

1. Saisir l’entrée de **150 €** et passer le contrôle des doublons (pages 1 et 2).
2. Sélectionner le mouvement, descendre sous le tableau et choisir **Facture / cotisation**.
3. Choisir **Camille Martin**, propriétaire du lot 12.
4. Sur sa cotisation 2026, saisir **150 €** dans **Montant à affecter** et cocher **Acompte**.
5. Cliquer sur **Enregistrer l’affectation**.

Résultat attendu : 150 € réglés et 300 € restant à payer. La case « Conserver le reste comme avance » n’a pas d’effet ici : toute la somme reçue est affectée.

![Acompte reçu](captures/acompte.png)

## 04 - Cotisation : règlement du solde

300 € reçus après l’acompte de 150 €

1. Saisir une nouvelle entrée de **300 €**, libellée « Solde cotisation 2026 - lot 12 - Martin ».
2. Vérifier les correspondances, puis enregistrer la ligne.
3. Sélectionner le mouvement puis choisir **Facture / cotisation** et le propriétaire.
4. Affecter **300 €** à la cotisation 2026. Laisser **Acompte décoché** : il s’agit du solde.
5. Cliquer sur **Enregistrer l’affectation**.

Résultat attendu : la cotisation de 450 € est entièrement réglée. Pour un paiement partiel, affecter uniquement le montant reçu ; le reste demeure dû.

![Cotisation : règlement du solde](captures/cotisation.png)

## 05 - Facture payée : paysagiste

Facture PAY-2026-041 réglée par virement : 480 €

1. Créer d’abord la facture de **480 €** dans **Factures**, au nom du prestataire Jardin Exemple.
2. Dans Mouvements, saisir **480 €** en positif et cocher **Sortie d’argent**. Choisir Virement.
3. Confirmer sa présence en banque seulement si le débit apparaît sur le compte. Vérifier puis enregistrer.
4. Sélectionner le mouvement et choisir **Facture / cotisation**.
5. Affecter **480 €** à PAY-2026-041, puis cliquer sur **Enregistrer l’affectation**.

Résultat attendu : mouvement de -480 € et facture soldée. Resido enregistre le paiement ; il ne déclenche pas de virement auprès de la banque.

![Facture payée : paysagiste](captures/paysagiste.png)

## 06 - Frais bancaires

Frais de tenue de compte prélevés : 12 €

1. Saisir **12 €** et cocher **Sortie d’argent**.
2. Choisir **Prélèvement** si c’est le mode utilisé par la banque.
3. Libellé : « Frais de tenue de compte - octobre 2026 ». Cocher la présence sur le relevé si le débit y figure.
4. Vérifier les correspondances et enregistrer la ligne.
5. Sélectionner le mouvement, choisir **Frais bancaires**, puis **Enregistrer l’affectation**.

Résultat attendu : sortie bancaire de 12 €, classée en frais bancaires. Aucun propriétaire ni aucune cotisation ne doit être sélectionné.

![Frais bancaires](captures/frais-saisie.png)

![Frais bancaires](captures/frais.png)

## 07 - Don reçu

Don de 100 € pour les espaces communs

1. Saisir une entrée de **100 €** : laisser **Sortie d’argent décoché**.
2. Choisir le moyen de paiement réellement utilisé (virement, chèque ou autre).
3. Libellé conseillé : « Don reçu - nom du donateur - espaces communs ». Confirmer la présence en banque si elle est effective.
4. Vérifier les correspondances et enregistrer la ligne.
5. Sélectionner le mouvement, choisir **Autre recette**, puis **Enregistrer l’affectation**.

Résultat attendu : entrée bancaire de 100 €, classée en autre recette. Le formulaire actuel n’a pas de catégorie « Don » distincte et ne produit pas de reçu fiscal.

![Don reçu](captures/don-saisie.png)

![Don reçu](captures/don.png)

## Les bons réflexes

### Avant la première saisie

Après la remise à zéro des données, définir le solde d’ouverture du compte et sa date de départ. Ne pas ressaisir les opérations déjà comprises dans ce solde.

### Montant différent du montant dû

Toujours saisir le montant réellement reçu. Pour 100 € reçus sur 150 € dus, affecter 100 €. Pour 500 € reçus sur 450 € dus, affecter 450 € et conserver les 50 € restants comme avance du bon propriétaire.

### Chèque ou virement en attente

Laisser la confirmation bancaire décochée. Lorsque l’opération apparaît sur le compte, sélectionner le mouvement existant, cliquer sur « Confirmer sur le relevé » et indiquer sa date bancaire.

### Après la saisie

L’affectation explique ce que règle le mouvement. Elle ne remplace pas la confirmation bancaire. « Vérifier un relevé » compare le solde reconstitué au solde de la banque ; valider uniquement avec un écart nul.

### Corriger ou supprimer

Une saisie libre en attente peut être modifiée. « Supprimer le mouvement » retire aussi les règlements associés et recalcule les restes dus. Les factures et cotisations restent présentes. Les mouvements rapprochés et les transferts restent protégés.

### Si le propriétaire ou la facture n’apparaît pas

Vérifier l’ASL et le compte sélectionnés, puis l’existence d’une cotisation ou facture encore à régler. Pour un don ou des frais, utiliser directement « Autre recette » ou « Frais bancaires ».
