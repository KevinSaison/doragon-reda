# Decisions

| # | Date | Topic | Decision |
|---|---|---|---|
| 1 | 2026-11-29 | Target OS | Linux |
| 2 | 2026-11-29 | First formats | LF7 and LF8 |
| 3 | 2026-11-29 | Budget amounts | Kept out of the repository; values still open |
| 4 | 2026-11-29 | List model | Full lists only at first; format and matches only |
| 5 | 2026-12-06 | Rule files | One YAML file per rule version, in `config/rules/` |
| 6 | 2026-12-06 | Effective date | 2026-07-24, assumed equal to the approval date; to check |
| 7 | 2026-12-06 | Rule value types | Amounts as quoted decimals, shares as whole percentages |
| 8 | 2026-12-06 | Guarantee conditions | Stored as structured data, not evaluated yet |
| 9 | 2026-12-06 | Authorised combinations | Explicit table per format, cross-checked against the maximum stake |
| 10 | 2026-12-06 | LF12 row, 4 doubles | 2 triples; to verify in the regulation |
| 11 | 2026-12-06 | Play stake | The 4,000 euro limit applies to tickets validated together, 15-match format only |

## 1. Target OS: Linux

CI also runs on Linux (`ubuntu-latest`).

- **YJIT**: supported on Linux for x86-64 and arm64. The installed Ruby must have
  been built with YJIT, which requires `rustc` 1.58.0 or newer at build time.
  Check with `ruby --yjit -e 'p RubyVM::YJIT.enabled?'`.
- **numo-narray-alt**: tested upstream on Linux with Ruby 4.0. It is a native
  extension, so it needs a C compiler and the Ruby headers. It will be added to
  the `Gemfile` with the exhaustive search (roadmap commit #056).

## 2. First formats: LF7 and LF8

They are the fastest to compute: 2,187 and 6,561 possible tickets. LF12 and LF15
come later.

## 3. Budget limits

Limits apply per list, per week and per month. An increase takes effect only after
7 days.

The amounts are personal and this repository is public: they go in
`config/budget.local.yml`, which Git ignores. They must be chosen before the
budget feature (roadmap commit #017).

## 4. List model

Roadmap commit #004 accepts only full lists: 7, 8, 12 or 15 matches. Shorter lists,
allowed by the rules, come with cancelled matches (roadmap commit #008).

A list holds its format and its matches, each with a position and two teams. Other
fields, such as the list number and closing time, are added when a feature needs
them.

## 5. Rule files: one per version

Roadmap commit #005 stores the rules in `config/rules/`, one YAML file per rule
version holding the four formats. A new regulation, such as the planned Option
Boost authorised from June 2027, is a new file, never an edit of an old one.

The version in force on a date is the one with the latest `effective_from` that is
not after that date. No version in force on that date is an error, and two files
sharing a version or an effective date are refused. The loader and its strict
checks are in `lib/doragon_reda/rules/`.

Rule values are added by the commit that uses them, with its tests. Commit #005
stored ranks, shares, minimum unit gains and guarantees; commit #006 added the
simple stake, the authorised combinations and the maximum stakes. Still to come:
the cancellation thresholds (#008) and the 70 % payout rate and rounding (#009).

## 6. Effective date

The version `2026-07-24` takes effect on 2026-07-24, the date the regulation was
approved. The regulation text (ANJ decision 2026-PR-087, last modified on
2026-06-08) states no entry-into-force date, so this stays an assumption. If the
real date differs, change `effective_from` in the file.

## 7. Rule value types

- Amounts are quoted strings in YAML (`"1.50"`) and read as `BigDecimal`. An
  unquoted amount would be read as a floating-point number, so it is refused.
- Shares are whole percentages of the prize pool.
- Each rank is identified by the number of correct results it requires.
- Every field is required and unknown fields are refused, so that a typo in a
  rule cannot go unnoticed.

`bigdecimal` is a bundled gem since Ruby 3.4, so it is declared in the `Gemfile`.

## 8. Guarantee conditions

A guarantee holds its start amount, its increment, the competitions, the minimum
number of matches from those competitions and the days. The conditions are stored
but not evaluated: lists do not carry competitions or closing days yet.

The requirements document gives the days as "closing on Sunday" for LF7 and as a
bare list of days for the other lines. They are stored as `days` and assumed to
be closing days; to check against the regulation. European qualifying rounds are
excluded, and other jackpots may be announced by notice.

## 9. Authorised combinations

The requirements document does not list the authorised doubles and triples; they
come from the regulation (articles 5.2.6 to 5.2.13). Each format stores, for 0, 1,
2... doubles, the most triples allowed (`max_triples_by_doubles`). More doubles
than entries are not authorised.

A test checks that a combination is authorised exactly when its cost
(2^doubles x 3^triples simple tickets) is within the maximum stake of the format.
It holds for the table of every format, and it would catch a misread cell.

The simple stake is 1 euro; the maximum stake of a multiple ticket is 27 (LF7),
36 (LF8), 324 (LF12) and 768 euros (LF15).

## 10. LF12 row for 4 doubles

The table was read from the regulation without the bold marks that show allowed
cells. For LF12 with 4 doubles the reading gave 3 triples, which would cost 432
euros, above the 324 euro maximum. The file uses 2 triples. The LF7, LF8 and LF12
rows, and this cell in particular, are to verify against articles 5.2.6 to 5.2.9;
LF15 was also matched with a second source (Pronosoft stake table).

## 11. Play stake

Article 7.5 of the regulation rejects a play above 4,000 euros for the 15-match
format. It is modelled as the total stake of tickets of one format priced
together (`Rules::Pricing#play_stake`): exactly 4,000 euros is accepted, more is
refused. The regulation sets no such limit for the other formats, stored as
`max_play_stake: null`.

Budget limits (roadmap commit #017) are separate and also apply.
