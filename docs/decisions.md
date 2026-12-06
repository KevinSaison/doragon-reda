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

This commit stores only ranks, shares, minimum unit gains and guarantees. Other
rule values are added by the commit that uses them, with its tests: the 1 € stake
and the maximum stake of multiple tickets (#006), the cancellation thresholds
(#008), the 70 % payout rate and rounding (#009).

## 6. Effective date

The version `2026-07-24` takes effect on 2026-07-24, the date the regulation was
approved. The requirements document gives only that date, so the real
entry-into-force date must still be checked against the regulation. If it differs,
change `effective_from` in the file.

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
