# Decisions

| # | Date | Topic | Decision |
|---|---|---|---|
| 1 | 2026-11-29 | Target OS | Linux |
| 2 | 2026-11-29 | First formats | LF7 and LF8 |
| 3 | 2026-11-29 | Budget amounts | Kept out of the repository; values still open |
| 4 | 2026-11-29 | List model | Full lists only at first; format and matches only |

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
