# Doragon-Rēdā

Assistant personnel qui repère les grilles Loto Foot les plus intéressantes pour
un budget donné. Il éclaire la décision, **sans promettre de gain**.

Le programme ne valide aucun jeu : le joueur valide lui-même au point de vente.
Réservé à un joueur majeur. Joueurs Info Service : 09 74 75 13 13.

## État

Version 0.0.1 en cours : squelette du dépôt. Aucune fonctionnalité pour l'instant.

## Installation

Prérequis : Git et Ruby 4.0 (4.0.10 recommandé).

```sh
bundle install
```

## Vérifications

```sh
bundle exec rake test      # tests (Minitest)
bundle exec rake rubocop   # style (RuboCop)
```

## Organisation

| Dossier | Contenu |
|---|---|
| `bin/` | scripts de lancement |
| `config/` | règles, sources, réglages |
| `db/migrations/` | migrations Sequel |
| `docs/` | décisions, sources, guide utilisateur |
| `lib/doragon_reda/domain/` | listes, matchs, grilles |
| `lib/doragon_reda/rules/` | mises, rangs, rapports |
| `lib/doragon_reda/analysis/` | probabilités, valeur, chances par rang |
| `lib/doragon_reda/collect/` | connecteurs de sources, contrôles |
| `lib/doragon_reda/storage/` | accès à la base |
| `lib/doragon_reda/optimize/` | paniers, réducteurs |
| `lib/doragon_reda/tracking/` | jeu à blanc, bilans |
| `lib/doragon_reda/budget/` | plafonds et protections |
| `lib/doragon_reda/web/` | application Sinatra et vues |
| `sig/` | signatures de types RBS |
| `test/` | tests |
