---
id: modele
numero: 
titre: Annexe : le modèle de données
emplacement: 
groupe: Annexe
menu: Modèle de données
---

Comprendre comment les tables s'articulent aide à saisir pourquoi certaines
opérations sont bloquées et d'autres automatiques. Voici les entités
principales et leurs cardinalités.

:::diagramme modele-donnees.svg | Modèle de données : un lotissement porte des lots, des comptes bancaires et des budgets. Un lot est relié à une personne par la table propriété, et porte des cotisations. Une cotisation porte des appels, des paiements et des relances. Un mouvement bancaire se répartit en affectations vers les cotisations et génère une pièce comptable.
**Les entités principales.** Trois tables charnières (en indigo) portent
l'essentiel de la logique : `propriete` qui date la détention d'un lot,
`cotisation` qui agrège appels, paiements et relances, et
`mouvement_cotisation_affectation` qui permet qu'un virement couvre plusieurs
cotisations.
:::

:::pieddepage
Resido — Guide d'utilisation. Captures réalisées sur le jeu de données ASL
Villa Park (11 lots, exercice 2026).
:::
