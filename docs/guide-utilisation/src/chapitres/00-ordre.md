---
id: ordre
numero: 
titre: Par quoi commencer&nbsp;?
emplacement: 
groupe: Prise en main
menu: Par quoi commencer
---

Resido s'organise autour d'une règle simple : **chaque élément s'appuie sur le
précédent**. On ne peut pas créer un lot sans lotissement, ni émettre une
cotisation sans propriétaire rattaché au lot, ni générer les cotisations d'une
année sans budget. La mise en place suit donc une chaîne de dépendances
stricte.

:::diagramme dependances.svg | Chaîne de dépendances de la mise en place : le lotissement conditionne les lots et les paramètres, les lots et les propriétaires se rejoignent dans l'association lot-propriétaire, à laquelle s'ajoute le compte bancaire avant de pouvoir facturer.
**La chaîne de dépendances de la mise en place.** L'association lot ↔
propriétaire est le point de convergence : sans elle, aucune cotisation ne
peut être adressée. Les paramètres du lotissement (en pointillés) doivent être
réglés avant la première génération de cotisations, car ils déterminent le
mode de répartition.
:::

## Le cycle de gestion annuel

Une fois le référentiel en place, la gestion devient une boucle que vous
répéterez chaque année. Le budget en est le point de départ obligatoire :
c'est lui qui fournit le montant à répartir entre les lots.

:::diagramme cycle-annuel.svg | Boucle annuelle : le budget alimente la génération des cotisations, qui donne lieu aux appels, puis aux encaissements affectés. Les cotisations soldées et les impayés relancés convergent vers l'assemblée générale, qui vote le budget suivant.
**La boucle annuelle.** Deux issues seulement pour une cotisation : soldée
(vert) ou impayée (rouge), cette dernière alimentant les relances. L'assemblée
générale referme la boucle en votant le budget de l'exercice suivant.
:::

## Les trois étapes, dans l'ordre

| Étape | Ce que vous faites | Chapitre |
|---|---|---|
| **0** <span style="color:var(--ink-faint)">une fois</span> | Installer PostgreSQL, initialiser la base, configurer la connexion. | [01 — Installation](#ch1) |
| **1** <span style="color:var(--ink-faint)">mise en place</span> | Créer le lotissement et ses paramètres, les lots, les propriétaires, les associations, puis le compte bancaire. Facultatif : prestataires, contrats, modèles de documents. | [02](#ch2) → [04](#ch4), [06](#ch6) |
| **2** <span style="color:var(--ink-faint)">chaque année</span> | Budget, génération des cotisations, appels, encaissements et rapprochement, relances, factures fournisseurs, assemblée générale. | [05](#ch5) → [10](#ch10) |

## Repères dans l'interface

:::capture captures/01-dashboard.png | Tableau de bord de Resido : menu latéral organisé en sections à gauche, sélecteur de lotissement en haut à droite, indicateurs et graphiques de l'exercice au centre.
**Le tableau de bord**, première page à l'ouverture. Le **sélecteur de
lotissement** en haut à droite détermine sur quelles données travaillent
toutes les autres pages. Le menu latéral suit les sections du cycle de gestion
; des **badges chiffrés** y signalent ce qui est en attente (impayés, appels à
émettre, mouvements non rapprochés).
:::

:::note tip | Dans toutes les grilles
**F5** recharge la liste. Un **double-clic** sur une ligne ouvre sa fiche — en
édition si vos droits le permettent, en lecture seule sinon. Un **clic droit**
ouvre un menu reprenant les actions disponibles sur la ligne.
:::

:::note | À savoir
Le menu s'adapte à vos droits et au mode de gestion de l'ASL : une entrée que
votre rôle n'autorise pas n'apparaît pas (voir [chapitre 13](#ch13)). Quelques
modules restent par ailleurs en préparation et s'affichent grisés — la
messagerie et les notifications, et les états comptables détaillés (grand livre,
balance, bilan simplifié).
:::
