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

## Fichiers techniques
- `config.js` : adresse et clé publique de la base Supabase
- `supabase.sql` : création de la base, sécurité et historique
- `vendor/supabase-2.120.0.js` : bibliothèque Supabase (licence MIT, `vendor/LICENSE`)
- `vercel.json` : réglages de sécurité pour Vercel

## Mise en ligne avec base de données partagée (Vercel + Supabase)

### 1. Créer la base (une seule fois, gratuit)
1. Créer un compte sur https://supabase.com, puis **New project** (région : Europe).
2. **SQL Editor > New query** : coller tout le contenu de `supabase.sql`, puis **Run**.
3. **Authentication > Sign In / Providers > Email** : désactiver **« Allow new users to sign up »** (personne ne peut créer de compte seul).

### 2. Créer les comptes
1. **Authentication > Users > Add user > Create new user** : e-mail + mot de passe, cocher **Auto Confirm User**. Un compte par personne (responsable, secrétaire…).
2. **SQL Editor** : donner les droits (remplacer les e-mails) :
```sql
insert into public.membres (user_id, app, role)
select id, 'AA', 'owner'  from auth.users where email = 'responsable@exemple.ma';
insert into public.membres (user_id, app, role)
select id, 'AA', 'editor' from auth.users where email = 'secretaire@exemple.ma';
```
- `owner` (responsable) : tout, y compris paramètres légaux et clôture des mois.
- `editor` (secrétaire) : salariés et saisie mensuelle.

### 3. Relier l'application à la base
Dans Supabase, **Project Settings > API** : copier **Project URL** et la clé **anon public**, puis les coller dans `config.js`.
Ne jamais utiliser la clé `service_role` dans ce fichier.

### 4. Déployer sur Vercel
https://vercel.com/new > **Import** ce dépôt > **Deploy** (aucun réglage). Chaque modification poussée sur GitHub est mise en ligne automatiquement.

### Sécurité
- Sans compte autorisé, rien n'est lisible : les règles (RLS) sont appliquées par la base elle-même.
- Chaque modification est enregistrée dans la table `historique` (ancienne valeur, nouvelle valeur, auteur, date), visible par le responsable dans Supabase.
- Sauvegardes : Supabase **Database > Backups**, ou export régulier du livre de paie.

## Autres modes
- Sans `config.js` rempli, l'application fonctionne **hors ligne** : données dans le navigateur uniquement.
- Sur claude.ai (artefact), elle utilise la base de données de claude.ai.
