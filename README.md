# gestion-de-paie-afrah-anfa

Application web de gestion de paie pour **Traiteur Afrah Anfa**, conforme à la législation marocaine 2026.

## Fonctions
1. **Saisie du mois** : absences, congés, heures supplémentaires (25 / 50 / 100 %), primes, avances.
2. **Contrôle** : anomalies bloquantes et alertes (SMIG, n° CNSS, RIB, net négatif…).
3. **Bulletins et paiement** : bulletins imprimables, ordre de virement, export CSV.
4. **Déclarations et clôture** : livre de paie, CNSS / AMO (Damancom), IR (SIMPL-IR), CIMR, clôture et archives.

Fiches salariés avec contrôles de saisie, solde de congés, traçabilité des modifications et paramètres légaux modifiables.

## Règles appliquées (2026)
- SMIG : 17,92 DH/h (décret 2.25.983)
- CNSS : 4,48 % salarié / 8,98 % patronal (plafond 6 000 DH), allocations familiales 6,40 %, formation professionnelle 1,60 %
- AMO : 2,26 % salarié / 4,11 % patronal
- IR : barème loi de finances 2025 (exonération 40 000 DH/an, taux maximal 37 %), frais professionnels, 500 DH/an par personne à charge
- Ancienneté (art. 350), heures supplémentaires (art. 201), congés payés (art. 231 et 241)

À faire valider par un comptable avant utilisation ; les taux se modifient dans l'onglet Paramètres.

## Fichiers
- `index.html` : l'application (un seul fichier, logo inclus)
- `logo.jpg` : logo Afrah Anfa
- `Fiche_salaries_Afrah_Anfa.xlsx` : fichier Excel pour recueillir les informations des salariés

## Utilisation
L'application est conçue pour fonctionner comme artefact sur claude.ai, avec base de données en ligne partagée.
Ouverte directement dans un navigateur (`index.html`), elle fonctionne en mode hors ligne : les données restent dans ce navigateur uniquement.
