<img width="2172" height="724" alt="Doragon-Rēdā _ slogan Dragon Radar" src="https://github.com/user-attachments/assets/6964b43f-9252-416e-8eca-31faedbaeeb2" />


A personal assistant that spots the most promising Loto Foot tickets for a given
budget. It informs the decision, **without promising any winnings**.

The program never places a bet: players validate their tickets themselves at a
point of sale. For adults only. Joueurs Info Service (French gambling helpline):
09 74 75 13 13.

## Status

Version 0.0.2: domain models for lists, matches and tickets, versioned rule files,
and ticket pricing. Nothing to use yet.

Only full lists are accepted for now (7, 8, 12 or 15 matches).

See the [scope](docs/scope.md) and the [decisions](docs/decisions.md).

## Installation

Requirements: Git and Ruby 4.0 (4.0.10 recommended).

```sh
bundle install
```

## Checks

```sh
bundle exec rake check     # all checks below (also the default task)
bundle exec rake test      # tests (Minitest)
bundle exec rake rubocop   # style (RuboCop)
bundle exec rake steep     # types (Steep and RBS)
```

GitHub Actions runs `rake check` on every pull request and every push to `main`.

## Layout

| Folder | Contents |
|---|---|
| `bin/` | launch scripts |
| `config/` | rules, sources, settings |
| `db/migrations/` | Sequel migrations |
| `docs/` | decisions, sources, user guide |
| `lib/doragon_reda/domain/` | lists, matches, tickets |
| `lib/doragon_reda/rules/` | stakes, ranks, payouts |
| `lib/doragon_reda/analysis/` | probabilities, value, rank odds |
| `lib/doragon_reda/collect/` | source connectors, quality checks |
| `lib/doragon_reda/storage/` | database access |
| `lib/doragon_reda/optimize/` | portfolios, reducers |
| `lib/doragon_reda/tracking/` | paper trading, reports |
| `lib/doragon_reda/budget/` | limits and safeguards |
| `lib/doragon_reda/web/` | Sinatra app and views |
| `sig/` | RBS type signatures |
| `test/` | tests |
